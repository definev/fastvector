import 'dart:ffi' as ffi;
import 'dart:io' show Platform;

typedef _IsAttachedNative = ffi.Int32 Function();
typedef _IsAttachedDart = int Function();

typedef _CreateSurfaceNative = ffi.Int64 Function(ffi.Int32, ffi.Int32);
typedef _CreateSurfaceDart = int Function(int, int);

typedef _LastWindowPtrNative = ffi.Int64 Function();
typedef _LastWindowPtrDart = int Function();

typedef _DisposeSurfaceNative = ffi.Void Function(ffi.Int64, ffi.Int32);
typedef _DisposeSurfaceDart = void Function(int, int);

typedef _TrimPoolNative = ffi.Void Function();
typedef _TrimPoolDart = void Function();

final class _AndroidSurfaceJniFfi {
  _AndroidSurfaceJniFfi._(
    this.isAttached,
    this.createSurface,
    this.lastWindowPtr,
    this.disposeSurface,
    this.trimPool,
  );

  final _IsAttachedDart isAttached;
  final _CreateSurfaceDart createSurface;
  final _LastWindowPtrDart lastWindowPtr;
  final _DisposeSurfaceDart disposeSurface;
  final _TrimPoolDart trimPool;

  static _AndroidSurfaceJniFfi? _instance;
  static bool _attempted = false;

  static _AndroidSurfaceJniFfi? get instance {
    if (_attempted) return _instance;
    _attempted = true;
    if (!Platform.isAndroid) return null;
    try {
      final lib = ffi.DynamicLibrary.open('libfastlottie_surface_jni.so');
      _instance = _AndroidSurfaceJniFfi._(
        lib.lookupFunction<_IsAttachedNative, _IsAttachedDart>(
          'fastlottie_jni_is_attached',
        ),
        lib.lookupFunction<_CreateSurfaceNative, _CreateSurfaceDart>(
          'fastlottie_jni_create_surface',
        ),
        lib.lookupFunction<_LastWindowPtrNative, _LastWindowPtrDart>(
          'fastlottie_jni_last_window_ptr',
        ),
        lib.lookupFunction<_DisposeSurfaceNative, _DisposeSurfaceDart>(
          'fastlottie_jni_dispose_surface',
        ),
        lib.lookupFunction<_TrimPoolNative, _TrimPoolDart>(
          'fastlottie_jni_trim_pool',
        ),
      );
    } catch (_) {
      _instance = null;
    }
    return _instance;
  }
}

bool androidSurfaceFfiIsAttached() {
  final api = _AndroidSurfaceJniFfi.instance;
  return api != null && api.isAttached() != 0;
}

int androidSurfaceFfiCreate(int width, int height) {
  final api = _AndroidSurfaceJniFfi.instance;
  if (api == null) return -1;
  return api.createSurface(width, height);
}

int androidSurfaceFfiLastWindowPtr() {
  final api = _AndroidSurfaceJniFfi.instance;
  if (api == null) return 0;
  return api.lastWindowPtr();
}

void androidSurfaceFfiDispose(int textureId, {required bool immediate}) {
  final api = _AndroidSurfaceJniFfi.instance;
  if (api == null) return;
  api.disposeSurface(textureId, immediate ? 1 : 0);
}

void androidSurfaceFfiTrimPool() {
  final api = _AndroidSurfaceJniFfi.instance;
  if (api == null) return;
  api.trimPool();
}
