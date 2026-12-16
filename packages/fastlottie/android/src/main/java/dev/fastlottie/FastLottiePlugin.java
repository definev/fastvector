package dev.fastlottie;

import android.graphics.PixelFormat;
import android.hardware.HardwareBuffer;
import android.media.Image;
import android.media.ImageReader;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.view.Surface;
import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.view.TextureRegistry;
import java.util.ArrayDeque;
import java.util.HashMap;
import java.util.Map;

/**
 * Zero-copy Android HardwareBuffer texture bridge for FastLottie.
 *
 * <p>Allocates an {@link ImageReader} with {@code PixelFormat.RGBA_8888} and
 * {@code USAGE_GPU_SAMPLED_IMAGE | USAGE_CPU_WRITE_OFTEN} bound to a Flutter
 * {@link TextureRegistry.ImageTextureEntry}. Native C/NEON worker threads write
 * directly into the {@code ANativeWindow} buffer without intermediate
 * {@code decodeImageFromPixels}, {@code ImmutableBuffer}, or Vulkan VMA churn.
 *
 * <p>Lifecycle calls ({@link #createSurfaceSync}, {@link #disposeSurfaceSync},
 * {@link #trimPoolSync}) are invoked synchronously from Dart via direct C FFI →
 * JNI on Flutter's merged Android Platform/UI thread — zero {@code MethodChannel},
 * zero codec serialization, and zero async Future hops.
 */
public final class FastLottiePlugin implements FlutterPlugin {
  // 4-slot ring: 2 in-flight on Impeller Vulkan swapchain + 1 queued/spare +
  // 1 being written by the native worker thread.
  private static final int MAX_RING_IMAGES = 4;
  private static final int MAX_IN_FLIGHT_IMAGES = 2;

  private static final int MAX_POOLED_SURFACES = 16;
  private static final long MAX_POOLED_BYTES = 8L * 1024L * 1024L;
  private static final long POOL_IDLE_TRIM_MS = 1500L;

  private static volatile boolean nativeLoaded = false;

  static {
    try {
      System.loadLibrary("fastlottie_surface_jni");
      nativeLoaded = true;
    } catch (Throwable ignored) {
      nativeLoaded = false;
    }
  }

  private static native void nativeAttachPlugin(FastLottiePlugin plugin);

  private static native void nativeDetachPlugin(FastLottiePlugin plugin);

  private static native long nativeAcquireWindow(
      Surface surface, int width, int height);

  private static native void nativeReleaseWindow(long ptr);

  private static long dimKey(int width, int height) {
    return (((long) width) << 32) | (height & 0xFFFFFFFFL);
  }

  private static final class SurfaceHolder {
    final long textureId;
    final long windowPtr;
    final int width;
    final int height;
    final long ringBytes;
    final long dimKey;
    final TextureRegistry.ImageTextureEntry entry;
    final ImageReader reader;
    final ArrayDeque<Image> inFlightImages =
        new ArrayDeque<>(MAX_IN_FLIGHT_IMAGES + 1);
    volatile boolean released = false;
    volatile boolean parked = false;

    SurfaceHolder(
        long textureId,
        long windowPtr,
        int width,
        int height,
        TextureRegistry.ImageTextureEntry entry,
        ImageReader reader) {
      this.textureId = textureId;
      this.windowPtr = windowPtr;
      this.width = width;
      this.height = height;
      this.ringBytes = (long) width * (long) height * 4L * MAX_RING_IMAGES;
      this.dimKey = dimKey(width, height);
      this.entry = entry;
      this.reader = reader;
    }

    void drainPendingReaderImages() {
      try {
        Image stale = reader.acquireLatestImage();
        if (stale != null) {
          stale.close();
        }
      } catch (Throwable ignored) {
      }
    }

    void closeAllInFlight() {
      while (!inFlightImages.isEmpty()) {
        Image img = inFlightImages.removeFirst();
        try {
          img.close();
        } catch (Throwable ignored) {
        }
      }
    }
  }

  private TextureRegistry textureRegistry;
  private final Handler mainHandler = new Handler(Looper.getMainLooper());
  private final Map<Long, SurfaceHolder> surfaces = new HashMap<>();
  private final Map<Long, ArrayDeque<SurfaceHolder>> poolByDim = new HashMap<>();
  private final ArrayDeque<SurfaceHolder> poolOrder = new ArrayDeque<>();
  private long pooledBytes = 0L;
  private final Runnable idleTrimRunnable = this::trimPoolInternal;

  // Read directly from C JNI immediately after createSurfaceSync returns >= 0.
  @SuppressWarnings("unused")
  private long lastWindowPtr = 0L;

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    textureRegistry = binding.getTextureRegistry();
    if (nativeLoaded) {
      nativeAttachPlugin(this);
    }
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    if (nativeLoaded) {
      nativeDetachPlugin(this);
    }
    mainHandler.removeCallbacks(idleTrimRunnable);
    disposeAllInternal();
    textureRegistry = null;
  }

  private boolean isSupported() {
    return nativeLoaded
        && textureRegistry != null
        && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q;
  }

  private ImageReader buildImageReader(int width, int height) {
    final long usage =
        HardwareBuffer.USAGE_GPU_SAMPLED_IMAGE
            | HardwareBuffer.USAGE_CPU_WRITE_OFTEN;
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      return new ImageReader.Builder(width, height)
          .setMaxImages(MAX_RING_IMAGES)
          .setImageFormat(PixelFormat.RGBA_8888)
          .setUsage(usage)
          .build();
    }
    return ImageReader.newInstance(
        width, height, PixelFormat.RGBA_8888, MAX_RING_IMAGES, usage);
  }

  private SurfaceHolder popPooled(int width, int height) {
    final long key = dimKey(width, height);
    final ArrayDeque<SurfaceHolder> bucket = poolByDim.get(key);
    if (bucket == null || bucket.isEmpty()) return null;
    final SurfaceHolder holder = bucket.removeLast();
    if (bucket.isEmpty()) {
      poolByDim.remove(key);
    }
    poolOrder.remove(holder);
    pooledBytes -= holder.ringBytes;
    if (poolOrder.isEmpty()) {
      pooledBytes = 0L;
      mainHandler.removeCallbacks(idleTrimRunnable);
    }
    holder.drainPendingReaderImages();
    holder.parked = false;
    return holder;
  }

  private void parkOrDestroy(SurfaceHolder holder) {
    if (holder.ringBytes > MAX_POOLED_BYTES || MAX_POOLED_SURFACES <= 0) {
      destroyHolder(holder);
      return;
    }
    holder.parked = true;
    holder.drainPendingReaderImages();
    while (!poolOrder.isEmpty()
        && (poolOrder.size() >= MAX_POOLED_SURFACES
            || pooledBytes + holder.ringBytes > MAX_POOLED_BYTES)) {
      final SurfaceHolder oldest = poolOrder.removeFirst();
      final ArrayDeque<SurfaceHolder> bucket = poolByDim.get(oldest.dimKey);
      if (bucket != null) {
        bucket.remove(oldest);
        if (bucket.isEmpty()) {
          poolByDim.remove(oldest.dimKey);
        }
      }
      pooledBytes -= oldest.ringBytes;
      destroyHolder(oldest);
    }
    ArrayDeque<SurfaceHolder> bucket = poolByDim.get(holder.dimKey);
    if (bucket == null) {
      bucket = new ArrayDeque<>();
      poolByDim.put(holder.dimKey, bucket);
    }
    bucket.addLast(holder);
    poolOrder.addLast(holder);
    pooledBytes += holder.ringBytes;
    mainHandler.removeCallbacks(idleTrimRunnable);
    mainHandler.postDelayed(idleTrimRunnable, POOL_IDLE_TRIM_MS);
  }

  private void trimPoolInternal() {
    mainHandler.removeCallbacks(idleTrimRunnable);
    while (!poolOrder.isEmpty()) {
      destroyHolder(poolOrder.removeFirst());
    }
    poolByDim.clear();
    pooledBytes = 0L;
  }

  private void destroyHolder(SurfaceHolder holder) {
    holder.released = true;
    holder.parked = true;
    holder.closeAllInFlight();
    try {
      holder.reader.setOnImageAvailableListener(null, null);
      holder.reader.close();
    } catch (Throwable ignored) {
    }
    try {
      holder.entry.release();
    } catch (Throwable ignored) {
    }
    if (holder.windowPtr != 0L) {
      try {
        nativeReleaseWindow(holder.windowPtr);
      } catch (Throwable ignored) {
      }
    }
  }

  /** Called synchronously from C JNI on the merged Android UI/Platform thread. */
  public long createSurfaceSync(int width, int height) {
    lastWindowPtr = 0L;
    if (!isSupported() || width <= 0 || height <= 0) {
      return -1L;
    }
    final SurfaceHolder recycled = popPooled(width, height);
    if (recycled != null) {
      surfaces.put(recycled.textureId, recycled);
      lastWindowPtr = recycled.windowPtr;
      return recycled.textureId;
    }
    TextureRegistry.ImageTextureEntry entry = null;
    ImageReader reader = null;
    long winPtr = 0L;
    try {
      entry = textureRegistry.createImageTexture();
      reader = buildImageReader(width, height);
      winPtr = nativeAcquireWindow(reader.getSurface(), width, height);
      if (winPtr == 0L) {
        reader.close();
        entry.release();
        return -1L;
      }
      final long textureId = entry.id();
      final SurfaceHolder holder =
          new SurfaceHolder(textureId, winPtr, width, height, entry, reader);
      reader.setOnImageAvailableListener(
          r -> {
            if (holder.released) return;
            if (holder.parked) {
              holder.drainPendingReaderImages();
              return;
            }
            while (holder.inFlightImages.size() >= MAX_IN_FLIGHT_IMAGES) {
              Image old = holder.inFlightImages.removeFirst();
              try {
                old.close();
              } catch (Throwable ignored) {
              }
            }
            Image img = null;
            try {
              img = r.acquireLatestImage();
            } catch (Throwable ignored) {
              return;
            }
            if (img == null) return;
            if (holder.released || holder.parked) {
              try {
                img.close();
              } catch (Throwable ignored) {
              }
              return;
            }
            holder.inFlightImages.addLast(img);
            holder.entry.pushImage(img);
          },
          mainHandler);
      surfaces.put(textureId, holder);
      lastWindowPtr = winPtr;
      return textureId;
    } catch (Throwable t) {
      if (winPtr != 0L) {
        try {
          nativeReleaseWindow(winPtr);
        } catch (Throwable ignored) {
        }
      }
      if (reader != null) {
        try {
          reader.setOnImageAvailableListener(null, null);
          reader.close();
        } catch (Throwable ignored) {
        }
      }
      if (entry != null) {
        try {
          entry.release();
        } catch (Throwable ignored) {
        }
      }
      return -1L;
    }
  }

  /** Called synchronously from C JNI on the merged Android UI/Platform thread. */
  public void disposeSurfaceSync(long textureId, boolean immediate) {
    final SurfaceHolder holder = surfaces.remove(textureId);
    if (holder == null) return;
    if (immediate) {
      destroyHolder(holder);
    } else {
      parkOrDestroy(holder);
    }
  }

  /** Called synchronously from C JNI on the merged Android UI/Platform thread. */
  public void trimPoolSync() {
    trimPoolInternal();
  }

  private void disposeAllInternal() {
    trimPoolInternal();
    for (SurfaceHolder holder : surfaces.values()) {
      destroyHolder(holder);
    }
    surfaces.clear();
  }
}
