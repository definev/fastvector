#import "FastLottiePlugin.h"

#import <CoreFoundation/CoreFoundation.h>
#import <CoreVideo/CoreVideo.h>
#import <UIKit/UIKit.h>
#import <dlfcn.h>
#import <os/lock.h>
#import <pthread.h>
#import <stdatomic.h>
#import <stdint.h>

// 3-slot ring: 1 active front buffer sampled/retained by Impeller Metal +
// 1 previous buffer potentially still in-flight on the GPU command buffer +
// 1 free back buffer written directly by a native worker thread.
static const int32_t kFLRingSlots = 3;
static const NSUInteger kFLMaxPooledSurfaces = 16;
static const int64_t kFLMaxPooledBytes = 12LL * 1024LL * 1024LL;
static const int64_t kFLPoolIdleTrimMs = 1500LL;

// Must match FlSurfaceHostOps in packages/fastlottie_core/native/fl_shared_cache.c.
typedef void (*fl_surface_retain_fn)(void *obj);
typedef void (*fl_surface_release_fn)(void *obj);
typedef int32_t (*fl_surface_lock_fn)(
    void *obj, uint32_t **out_bits,
    int32_t *out_w, int32_t *out_h, int32_t *out_stride_px);
typedef void (*fl_surface_unlock_present_fn)(void *obj);
typedef int32_t (*fl_surface_host_is_attached_fn)(void);
typedef int64_t (*fl_surface_host_create_fn)(
    int32_t width, int32_t height, int64_t *out_obj_ptr);
typedef void (*fl_surface_host_dispose_fn)(int64_t texture_id, int32_t immediate);
typedef void (*fl_surface_host_trim_pool_fn)(void);

typedef struct FlSurfaceHostOps {
  int32_t is_bgra;
  int32_t ring_slots;
  fl_surface_retain_fn retain;
  fl_surface_release_fn release;
  fl_surface_lock_fn lock;
  fl_surface_unlock_present_fn unlock_present;
  fl_surface_host_is_attached_fn is_attached;
  fl_surface_host_create_fn create_surface;
  fl_surface_host_dispose_fn dispose_surface;
  fl_surface_host_trim_pool_fn trim_pool;
} FlSurfaceHostOps;

typedef void (*fl_set_host_ops_fn)(const FlSurfaceHostOps *ops);

static CFDictionaryRef fl_pixel_buffer_attrs(void) {
  static CFDictionaryRef attrs = NULL;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    NSDictionary *dict = @{
      (id)kCVPixelBufferIOSurfacePropertiesKey : @{},
      (id)kCVPixelBufferMetalCompatibilityKey : @YES,
      (id)kCVPixelBufferBytesPerRowAlignmentKey : @(64),
    };
    attrs = CFBridgingRetain(dict);
  });
  return attrs;
}

static inline uint64_t fl_dim_key(int32_t width, int32_t height) {
  return (((uint64_t)(uint32_t)width) << 32) | (uint64_t)(uint32_t)height;
}

@interface FLSurfaceTexture : NSObject <FlutterTexture> {
 @public
  os_unfair_lock _lock;
  CVPixelBufferRef _slots[3];
  int32_t _width;
  int32_t _height;
  int64_t _ringBytes;
  uint64_t _dimKey;
  int64_t _textureId;
  int32_t _frontIndex;
  int32_t _writeIndex;
  int32_t _lockedSlot;
  _Atomic bool _parked;
  _Atomic bool _released;
  _Atomic bool _notifyPending;
  __weak NSObject<FlutterTextureRegistry> *_registry;
}
- (instancetype)initWithWidth:(int32_t)width
                       height:(int32_t)height
                     registry:(NSObject<FlutterTextureRegistry> *)registry;
- (int32_t)lockBackBuffer:(uint32_t **)outBits
                    width:(int32_t *)outW
                   height:(int32_t *)outH
                 stridePx:(int32_t *)outStridePx;
- (void)unlockAndPresent;
- (void)park;
- (void)unpark;
- (void)destroy;
@end

@implementation FLSurfaceTexture

- (instancetype)initWithWidth:(int32_t)width
                       height:(int32_t)height
                     registry:(NSObject<FlutterTextureRegistry> *)registry {
  self = [super init];
  if (self) {
    _lock = OS_UNFAIR_LOCK_INIT;
    _slots[0] = NULL;
    _slots[1] = NULL;
    _slots[2] = NULL;
    _width = width;
    _height = height;
    _ringBytes = (int64_t)width * (int64_t)height * 4LL * (int64_t)kFLRingSlots;
    _dimKey = fl_dim_key(width, height);
    _textureId = -1;
    _frontIndex = -1;
    _writeIndex = 0;
    _lockedSlot = -1;
    atomic_init(&_parked, false);
    atomic_init(&_released, false);
    atomic_init(&_notifyPending, false);
    _registry = registry;
  }
  return self;
}

- (void)dealloc {
  os_unfair_lock_lock(&_lock);
  for (int i = 0; i < kFLRingSlots; ++i) {
    if (_slots[i] != NULL) {
      CVPixelBufferRelease(_slots[i]);
      _slots[i] = NULL;
    }
  }
  os_unfair_lock_unlock(&_lock);
}

- (CVPixelBufferRef)copyPixelBuffer {
  if (atomic_load_explicit(&_parked, memory_order_acquire) ||
      atomic_load_explicit(&_released, memory_order_acquire)) {
    return NULL;
  }
  os_unfair_lock_lock(&_lock);
  CVPixelBufferRef result = NULL;
  if (_frontIndex >= 0 && _frontIndex < kFLRingSlots) {
    CVPixelBufferRef buf = _slots[_frontIndex];
    if (buf != NULL) {
      result = CVPixelBufferRetain(buf);
    }
  }
  os_unfair_lock_unlock(&_lock);
  return result;
}

- (int32_t)lockBackBuffer:(uint32_t **)outBits
                    width:(int32_t *)outW
                   height:(int32_t *)outH
                 stridePx:(int32_t *)outStridePx {
  if (atomic_load_explicit(&_parked, memory_order_acquire) ||
      atomic_load_explicit(&_released, memory_order_acquire)) {
    return 0;
  }

  os_unfair_lock_lock(&_lock);
  int32_t chosen = -1;
  for (int32_t i = 0; i < kFLRingSlots; ++i) {
    int32_t cand = (_writeIndex + i) % kFLRingSlots;
    if (cand == _frontIndex) continue;
    CVPixelBufferRef b = _slots[cand];
    if (b == NULL || CFGetRetainCount(b) == 1) {
      chosen = cand;
      break;
    }
  }
  if (chosen < 0) {
    chosen = (_frontIndex == 0) ? 1 : 0;
  }
  CVPixelBufferRef buf = _slots[chosen];
  if (buf == NULL) {
    CVReturn rc = CVPixelBufferCreate(
        kCFAllocatorDefault,
        (size_t)_width,
        (size_t)_height,
        kCVPixelFormatType_32BGRA,
        fl_pixel_buffer_attrs(),
        &buf);
    if (rc != kCVReturnSuccess || buf == NULL) {
      os_unfair_lock_unlock(&_lock);
      return 0;
    }
    _slots[chosen] = buf;
  }
  os_unfair_lock_unlock(&_lock);

  CVReturn lockRc = CVPixelBufferLockBaseAddress(buf, 0);
  if (lockRc != kCVReturnSuccess) {
    return 0;
  }
  void *base = CVPixelBufferGetBaseAddress(buf);
  size_t bpr = CVPixelBufferGetBytesPerRow(buf);
  if (base == NULL || (bpr & 3u) != 0) {
    CVPixelBufferUnlockBaseAddress(buf, 0);
    return 0;
  }
  _lockedSlot = chosen;
  *outBits = (uint32_t *)base;
  *outW = _width;
  *outH = _height;
  *outStridePx = (int32_t)(bpr >> 2);
  return 1;
}

- (void)unlockAndPresent {
  int32_t slot = _lockedSlot;
  if (slot < 0 || slot >= kFLRingSlots) return;
  _lockedSlot = -1;

  os_unfair_lock_lock(&_lock);
  CVPixelBufferRef buf = _slots[slot];
  if (buf != NULL) {
    CVPixelBufferUnlockBaseAddress(buf, 0);
  }
  bool shouldNotify = false;
  if (!atomic_load_explicit(&_parked, memory_order_acquire) &&
      !atomic_load_explicit(&_released, memory_order_acquire) &&
      buf != NULL) {
    _frontIndex = slot;
    _writeIndex = (slot + 1) % kFLRingSlots;
    shouldNotify = true;
  }
  os_unfair_lock_unlock(&_lock);

  if (shouldNotify &&
      !atomic_exchange_explicit(&_notifyPending, true, memory_order_acq_rel)) {
    __weak FLSurfaceTexture *weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
      FLSurfaceTexture *strongSelf = weakSelf;
      if (!strongSelf) return;
      atomic_store_explicit(&strongSelf->_notifyPending, false, memory_order_release);
      if (atomic_load_explicit(&strongSelf->_parked, memory_order_acquire) ||
          atomic_load_explicit(&strongSelf->_released, memory_order_acquire)) {
        return;
      }
      NSObject<FlutterTextureRegistry> *reg = strongSelf->_registry;
      if (reg && strongSelf->_textureId >= 0) {
        [reg textureFrameAvailable:strongSelf->_textureId];
      }
    });
  }
}

- (void)park {
  atomic_store_explicit(&_parked, true, memory_order_release);
  os_unfair_lock_lock(&_lock);
  _frontIndex = -1;
  _writeIndex = 0;
  os_unfair_lock_unlock(&_lock);
}

- (void)unpark {
  os_unfair_lock_lock(&_lock);
  _frontIndex = -1;
  _writeIndex = 0;
  os_unfair_lock_unlock(&_lock);
  atomic_store_explicit(&_notifyPending, false, memory_order_release);
  atomic_store_explicit(&_parked, false, memory_order_release);
}

- (void)destroy {
  atomic_store_explicit(&_released, true, memory_order_release);
  atomic_store_explicit(&_parked, true, memory_order_release);
  int64_t tid = _textureId;
  NSObject<FlutterTextureRegistry> *reg = _registry;
  _textureId = -1;
  os_unfair_lock_lock(&_lock);
  _frontIndex = -1;
  for (int i = 0; i < kFLRingSlots; ++i) {
    if (_slots[i] != NULL) {
      CVPixelBufferRelease(_slots[i]);
      _slots[i] = NULL;
    }
  }
  os_unfair_lock_unlock(&_lock);
  if (reg && tid >= 0) {
    [reg unregisterTexture:tid];
  }
}

@end

// Main-thread state (guarded by pthread_main_np dispatch).
static __weak NSObject<FlutterTextureRegistry> *gRegistry = nil;
static NSMutableDictionary<NSNumber *, FLSurfaceTexture *> *gSurfaces = nil;
static NSMutableDictionary<NSNumber *, NSMutableArray<FLSurfaceTexture *> *> *gPoolByDim = nil;
static NSMutableArray<FLSurfaceTexture *> *gPoolOrder = nil;
static int64_t gPooledBytes = 0;
static uint64_t gTrimGen = 0;
static _Atomic bool gAttached = false;

static void fl_ios_run_main(dispatch_block_t block) {
  if (pthread_main_np() != 0) {
    block();
  } else {
    dispatch_sync(dispatch_get_main_queue(), block);
  }
}

static void fl_ios_trim_pool_main(void) {
  gTrimGen++;
  for (FLSurfaceTexture *tex in gPoolOrder) {
    [tex destroy];
  }
  [gPoolOrder removeAllObjects];
  [gPoolByDim removeAllObjects];
  gPooledBytes = 0;
}

static void fl_ios_schedule_idle_trim_main(void) {
  uint64_t gen = ++gTrimGen;
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, kFLPoolIdleTrimMs * NSEC_PER_MSEC),
      dispatch_get_main_queue(),
      ^{
        if (gTrimGen == gen) {
          fl_ios_trim_pool_main();
        }
      });
}

static FLSurfaceTexture *fl_ios_pop_pooled_main(int32_t width, int32_t height) {
  NSNumber *key = @(fl_dim_key(width, height));
  NSMutableArray<FLSurfaceTexture *> *bucket = gPoolByDim[key];
  if (bucket.count == 0) return nil;
  FLSurfaceTexture *tex = bucket.lastObject;
  [bucket removeLastObject];
  if (bucket.count == 0) {
    [gPoolByDim removeObjectForKey:key];
  }
  [gPoolOrder removeObjectIdenticalTo:tex];
  gPooledBytes -= tex->_ringBytes;
  if (gPoolOrder.count == 0) {
    gPooledBytes = 0;
    gTrimGen++;
  }
  [tex unpark];
  return tex;
}

static void fl_ios_park_or_destroy_main(FLSurfaceTexture *tex) {
  if (tex->_ringBytes > kFLMaxPooledBytes || kFLMaxPooledSurfaces == 0) {
    [tex destroy];
    return;
  }
  [tex park];
  while (gPoolOrder.count > 0 &&
         (gPoolOrder.count >= kFLMaxPooledSurfaces ||
          gPooledBytes + tex->_ringBytes > kFLMaxPooledBytes)) {
    FLSurfaceTexture *oldest = gPoolOrder.firstObject;
    [gPoolOrder removeObjectAtIndex:0];
    NSNumber *okey = @(oldest->_dimKey);
    NSMutableArray<FLSurfaceTexture *> *obucket = gPoolByDim[okey];
    if (obucket) {
      [obucket removeObjectIdenticalTo:oldest];
      if (obucket.count == 0) {
        [gPoolByDim removeObjectForKey:okey];
      }
    }
    gPooledBytes -= oldest->_ringBytes;
    [oldest destroy];
  }
  NSNumber *key = @(tex->_dimKey);
  NSMutableArray<FLSurfaceTexture *> *bucket = gPoolByDim[key];
  if (!bucket) {
    bucket = [NSMutableArray array];
    gPoolByDim[key] = bucket;
  }
  [bucket addObject:tex];
  [gPoolOrder addObject:tex];
  gPooledBytes += tex->_ringBytes;
  fl_ios_schedule_idle_trim_main();
}

static void fl_ios_retain(void *obj) {
  if (obj) CFRetain(obj);
}

static void fl_ios_release(void *obj) {
  if (obj) CFRelease(obj);
}

static int32_t fl_ios_lock(void *obj, uint32_t **out_bits,
                           int32_t *out_w, int32_t *out_h,
                           int32_t *out_stride_px) {
  if (!obj) return 0;
  FLSurfaceTexture *tex = (__bridge FLSurfaceTexture *)obj;
  return [tex lockBackBuffer:out_bits width:out_w height:out_h stridePx:out_stride_px];
}

static void fl_ios_unlock_present(void *obj) {
  if (!obj) return;
  FLSurfaceTexture *tex = (__bridge FLSurfaceTexture *)obj;
  [tex unlockAndPresent];
}

static int32_t fl_ios_is_attached(void) {
  return atomic_load_explicit(&gAttached, memory_order_acquire) ? 1 : 0;
}

static int64_t fl_ios_create_surface(int32_t width, int32_t height, int64_t *out_obj_ptr) {
  if (width <= 0 || height <= 0) return -1;
  __block int64_t resultId = -1;
  __block int64_t objPtr = 0;
  fl_ios_run_main(^{
    NSObject<FlutterTextureRegistry> *reg = gRegistry;
    if (!reg) return;
    FLSurfaceTexture *tex = fl_ios_pop_pooled_main(width, height);
    if (!tex) {
      tex = [[FLSurfaceTexture alloc] initWithWidth:width height:height registry:reg];
      if (!tex) return;
      int64_t tid = [reg registerTexture:tex];
      if (tid < 0) return;
      tex->_textureId = tid;
    }
    gSurfaces[@(tex->_textureId)] = tex;
    resultId = tex->_textureId;
    objPtr = (int64_t)(uintptr_t)(__bridge void *)tex;
  });
  if (out_obj_ptr) *out_obj_ptr = objPtr;
  return resultId;
}

static void fl_ios_dispose_surface(int64_t texture_id, int32_t immediate) {
  fl_ios_run_main(^{
    NSNumber *key = @(texture_id);
    FLSurfaceTexture *tex = gSurfaces[key];
    if (!tex) return;
    [gSurfaces removeObjectForKey:key];
    if (immediate) {
      [tex destroy];
    } else {
      fl_ios_park_or_destroy_main(tex);
    }
  });
}

static void fl_ios_trim_pool(void) {
  fl_ios_run_main(^{
    fl_ios_trim_pool_main();
  });
}

static fl_set_host_ops_fn fl_resolve_set_host_ops(void) {
  void *sym = dlsym(RTLD_DEFAULT, "fastlottie_surface_set_host_ops");
  if (sym) return (fl_set_host_ops_fn)sym;
  const char *candidates[] = {
    "@rpath/fastlottie_cache.framework/fastlottie_cache",
    "@executable_path/Frameworks/fastlottie_cache.framework/fastlottie_cache",
  };
  for (size_t i = 0; i < sizeof(candidates) / sizeof(candidates[0]); ++i) {
    void *handle = dlopen(candidates[i], RTLD_NOW | RTLD_LOCAL);
    if (handle) {
      sym = dlsym(handle, "fastlottie_surface_set_host_ops");
      if (sym) return (fl_set_host_ops_fn)sym;
    }
  }
  return NULL;
}

@implementation FastLottiePlugin

+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar> *)registrar {
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    gSurfaces = [NSMutableDictionary dictionary];
    gPoolByDim = [NSMutableDictionary dictionary];
    gPoolOrder = [NSMutableArray array];
    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidReceiveMemoryWarningNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(__unused NSNotification *note) {
                  fl_ios_trim_pool_main();
                }];
  });
  gRegistry = registrar.textures;

  fl_set_host_ops_fn setOps = fl_resolve_set_host_ops();
  if (setOps) {
    static const FlSurfaceHostOps kIosOps = {
      .is_bgra = 1,
      .ring_slots = kFLRingSlots,
      .retain = fl_ios_retain,
      .release = fl_ios_release,
      .lock = fl_ios_lock,
      .unlock_present = fl_ios_unlock_present,
      .is_attached = fl_ios_is_attached,
      .create_surface = fl_ios_create_surface,
      .dispose_surface = fl_ios_dispose_surface,
      .trim_pool = fl_ios_trim_pool,
    };
    setOps(&kIosOps);
    atomic_store_explicit(&gAttached, true, memory_order_release);
  }
}

@end
