part of 'player.dart';

/// Direct synchronous FFI → JNI bridge to `dev.fastlottie.FastLottiePlugin` on
/// Android API 29+ (Flutter's merged Platform/UI thread).
///
/// Allocates or pops a recycled Flutter `ImageTextureEntry` backed by an
/// `ImageReader` (`RGBA_8888`, `USAGE_GPU_SAMPLED_IMAGE | USAGE_CPU_WRITE_OFTEN`)
/// synchronously without `MethodChannel`, codec serialization, or async hops,
/// then registers its `ANativeWindow*` in the native C surface table so worker
/// isolates blit RGBA pixels straight into the `HardwareBuffer`.
final class _AndroidSurfaceBridge {
  /// Whether Android zero-copy hardware surfaces are attached and ready.
  static bool get isSupported =>
      !kIsWeb &&
      !isFlutterTestEnvironment &&
      defaultTargetPlatform == TargetPlatform.android &&
      isSharedNativeCacheSupported &&
      androidSurfaceFfiIsAttached();

  static ({int textureId, int surfaceHandle})? createSurface(
    int width,
    int height,
  ) {
    if (!isSupported || width <= 0 || height <= 0) return null;
    final textureId = androidSurfaceFfiCreate(width, height);
    if (textureId < 0) return null;
    final winPtr = androidSurfaceFfiLastWindowPtr();
    if (winPtr == 0) {
      androidSurfaceFfiDispose(textureId, immediate: true);
      return null;
    }
    final handle = nativeSurfaceRegister(winPtr, width, height);
    if (handle == 0) {
      androidSurfaceFfiDispose(textureId, immediate: true);
      return null;
    }
    return (textureId: textureId, surfaceHandle: handle);
  }

  static void disposeSurface(
    int textureId,
    int surfaceHandle, {
    bool immediate = false,
  }) {
    // Close the C ANativeWindow handle synchronously FIRST so any in-flight
    // worker blit finishes and releases the C slot's window ref before the
    // plugin parks or destroys the backing ImageReader.
    if (surfaceHandle != 0) {
      nativeSurfaceClose(surfaceHandle);
    }
    if (textureId >= 0) {
      androidSurfaceFfiDispose(textureId, immediate: immediate);
    }
  }

  static void trimPool() {
    if (!isSupported) return;
    androidSurfaceFfiTrimPool();
  }
}
