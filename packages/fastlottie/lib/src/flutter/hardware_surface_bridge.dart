part of 'player.dart';

/// Direct synchronous FFI bridge to the platform's zero-copy hardware surface
/// plugin (`FastLottiePlugin` on Android API 29+ via FFI → JNI, and on iOS via
/// `CVPixelBuffer`/`IOSurface` `FlutterTexture` registered directly with
/// `fastlottie_cache`).
///
/// Allocates or pops a recycled hardware texture synchronously without
/// `MethodChannel`, codec serialization, or async hops, then registers its
/// native object/window in the C surface table so worker isolates present
/// frames directly without `ui.decodeImageFromPixels` or `ImmutableBuffer`.
final class _HardwareSurfaceBridge {
  static bool get _isIos =>
      !kIsWeb &&
      !isFlutterTestEnvironment &&
      defaultTargetPlatform == TargetPlatform.iOS &&
      isSharedNativeCacheSupported &&
      nativeSurfaceHostIsAttached();

  static bool get _isAndroid =>
      !kIsWeb &&
      !isFlutterTestEnvironment &&
      defaultTargetPlatform == TargetPlatform.android &&
      isSharedNativeCacheSupported &&
      androidSurfaceFfiIsAttached();

  /// Whether zero-copy hardware surfaces are attached and ready on this host.
  static bool get isSupported => _isIos || _isAndroid;

  /// Number of backing ring buffers owned per hardware surface texture.
  static int get ringSlots => _isIos ? nativeSurfaceHostRingSlots() : 4;

  static ({int textureId, int surfaceHandle})? createSurface(
    int width,
    int height,
  ) {
    if (width <= 0 || height <= 0) return null;
    if (_isIos) {
      final created = nativeSurfaceHostCreate(width, height);
      if (created == null) return null;
      final handle = nativeSurfaceRegister(created.nativeObjPtr, width, height);
      if (handle == 0) {
        nativeSurfaceHostDispose(created.textureId, immediate: true);
        return null;
      }
      return (textureId: created.textureId, surfaceHandle: handle);
    }
    if (!_isAndroid) return null;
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
    // Close the C surface handle synchronously FIRST so any in-flight worker
    // blit/decode finishes and releases its ref before the plugin parks or
    // destroys the backing buffers.
    if (surfaceHandle != 0) {
      nativeSurfaceClose(surfaceHandle);
    }
    if (textureId < 0) return;
    if (_isIos) {
      nativeSurfaceHostDispose(textureId, immediate: immediate);
    } else if (_isAndroid) {
      androidSurfaceFfiDispose(textureId, immediate: immediate);
    }
  }

  static void trimPool() {
    if (_isIos) {
      nativeSurfaceHostTrimPool();
    } else if (_isAndroid) {
      androidSurfaceFfiTrimPool();
    }
  }
}
