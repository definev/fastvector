#include <android/native_window_jni.h>
#include <jni.h>
#include <pthread.h>
#include <stdint.h>

#define FL_JNI_EXPORT __attribute__((visibility("default")))

static JavaVM *g_vm = NULL;
static pthread_mutex_t g_plugin_lock = PTHREAD_MUTEX_INITIALIZER;
static jobject g_plugin_ref = NULL;
static jmethodID g_mid_create = NULL;
static jmethodID g_mid_dispose = NULL;
static jmethodID g_mid_trim = NULL;
static jfieldID g_fid_last_window = NULL;

static _Thread_local int64_t g_tls_last_window_ptr = 0;

JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm, void *reserved) {
  (void)reserved;
  g_vm = vm;
  return JNI_VERSION_1_6;
}

static JNIEnv *fl_get_env(int *did_attach) {
  *did_attach = 0;
  if (!g_vm) return NULL;
  JNIEnv *env = NULL;
  jint res = (*g_vm)->GetEnv(g_vm, (void **)&env, JNI_VERSION_1_6);
  if (res == JNI_OK && env) return env;
  if (res == JNI_EDETACHED) {
    if ((*g_vm)->AttachCurrentThread(g_vm, &env, NULL) == JNI_OK && env) {
      *did_attach = 1;
      return env;
    }
  }
  return NULL;
}

static void fl_release_env(int did_attach) {
  if (did_attach && g_vm) {
    (*g_vm)->DetachCurrentThread(g_vm);
  }
}

JNIEXPORT void JNICALL
Java_dev_fastlottie_FastLottiePlugin_nativeAttachPlugin(
    JNIEnv *env, jclass clazz, jobject plugin) {
  (void)clazz;
  if (!plugin) return;
  jclass cls = (*env)->GetObjectClass(env, plugin);
  if (!cls) return;
  jmethodID mid_create =
      (*env)->GetMethodID(env, cls, "createSurfaceSync", "(II)J");
  jmethodID mid_dispose =
      (*env)->GetMethodID(env, cls, "disposeSurfaceSync", "(JZ)V");
  jmethodID mid_trim = (*env)->GetMethodID(env, cls, "trimPoolSync", "()V");
  jfieldID fid_win = (*env)->GetFieldID(env, cls, "lastWindowPtr", "J");
  (*env)->DeleteLocalRef(env, cls);
  if ((*env)->ExceptionCheck(env)) {
    (*env)->ExceptionClear(env);
    return;
  }
  if (!mid_create || !mid_dispose || !mid_trim || !fid_win) return;

  jobject next_ref = (*env)->NewGlobalRef(env, plugin);
  if (!next_ref) return;

  pthread_mutex_lock(&g_plugin_lock);
  jobject prev_ref = g_plugin_ref;
  g_plugin_ref = next_ref;
  g_mid_create = mid_create;
  g_mid_dispose = mid_dispose;
  g_mid_trim = mid_trim;
  g_fid_last_window = fid_win;
  pthread_mutex_unlock(&g_plugin_lock);

  if (prev_ref) {
    (*env)->DeleteGlobalRef(env, prev_ref);
  }
}

JNIEXPORT void JNICALL
Java_dev_fastlottie_FastLottiePlugin_nativeDetachPlugin(
    JNIEnv *env, jclass clazz, jobject plugin) {
  (void)clazz;
  if (!plugin) return;
  jobject to_delete = NULL;
  pthread_mutex_lock(&g_plugin_lock);
  if (g_plugin_ref && (*env)->IsSameObject(env, g_plugin_ref, plugin)) {
    to_delete = g_plugin_ref;
    g_plugin_ref = NULL;
    g_mid_create = NULL;
    g_mid_dispose = NULL;
    g_mid_trim = NULL;
    g_fid_last_window = NULL;
  }
  pthread_mutex_unlock(&g_plugin_lock);
  if (to_delete) {
    (*env)->DeleteGlobalRef(env, to_delete);
  }
}

JNIEXPORT jlong JNICALL
Java_dev_fastlottie_FastLottiePlugin_nativeAcquireWindow(
    JNIEnv *env, jclass clazz, jobject surface, jint width, jint height) {
  (void)clazz;
  if (!surface || width <= 0 || height <= 0) return 0;
  ANativeWindow *win = ANativeWindow_fromSurface(env, surface);
  if (!win) return 0;
  ANativeWindow_setBuffersGeometry(win, width, height, WINDOW_FORMAT_RGBA_8888);
  return (jlong)(uintptr_t)win;
}

JNIEXPORT void JNICALL
Java_dev_fastlottie_FastLottiePlugin_nativeReleaseWindow(
    JNIEnv *env, jclass clazz, jlong ptr) {
  (void)env;
  (void)clazz;
  if (ptr != 0) {
    ANativeWindow_release((ANativeWindow *)(uintptr_t)ptr);
  }
}

FL_JNI_EXPORT int32_t fastlottie_jni_is_attached(void) {
  pthread_mutex_lock(&g_plugin_lock);
  int32_t attached = (g_plugin_ref != NULL && g_mid_create != NULL) ? 1 : 0;
  pthread_mutex_unlock(&g_plugin_lock);
  return attached;
}

FL_JNI_EXPORT int64_t fastlottie_jni_create_surface(int32_t width,
                                                    int32_t height) {
  g_tls_last_window_ptr = 0;
  if (width <= 0 || height <= 0) return -1;

  int did_attach = 0;
  JNIEnv *env = fl_get_env(&did_attach);
  if (!env) return -1;

  jobject local_plugin = NULL;
  jmethodID mid_create = NULL;
  jfieldID fid_win = NULL;
  pthread_mutex_lock(&g_plugin_lock);
  if (g_plugin_ref && g_mid_create && g_fid_last_window) {
    local_plugin = (*env)->NewLocalRef(env, g_plugin_ref);
    mid_create = g_mid_create;
    fid_win = g_fid_last_window;
  }
  pthread_mutex_unlock(&g_plugin_lock);

  int64_t texture_id = -1;
  if (local_plugin) {
    jlong tid =
        (*env)->CallLongMethod(env, local_plugin, mid_create, width, height);
    if ((*env)->ExceptionCheck(env)) {
      (*env)->ExceptionClear(env);
    } else if (tid >= 0) {
      jlong win_ptr = (*env)->GetLongField(env, local_plugin, fid_win);
      if ((*env)->ExceptionCheck(env)) {
        (*env)->ExceptionClear(env);
      } else if (win_ptr != 0) {
        g_tls_last_window_ptr = (int64_t)win_ptr;
        texture_id = (int64_t)tid;
      }
    }
    (*env)->DeleteLocalRef(env, local_plugin);
  }

  fl_release_env(did_attach);
  return texture_id;
}

FL_JNI_EXPORT int64_t fastlottie_jni_last_window_ptr(void) {
  return g_tls_last_window_ptr;
}

FL_JNI_EXPORT void fastlottie_jni_dispose_surface(int64_t texture_id,
                                                  int32_t immediate) {
  if (texture_id < 0) return;

  int did_attach = 0;
  JNIEnv *env = fl_get_env(&did_attach);
  if (!env) return;

  jobject local_plugin = NULL;
  jmethodID mid_dispose = NULL;
  pthread_mutex_lock(&g_plugin_lock);
  if (g_plugin_ref && g_mid_dispose) {
    local_plugin = (*env)->NewLocalRef(env, g_plugin_ref);
    mid_dispose = g_mid_dispose;
  }
  pthread_mutex_unlock(&g_plugin_lock);

  if (local_plugin) {
    (*env)->CallVoidMethod(env, local_plugin, mid_dispose, (jlong)texture_id,
                           (jboolean)(immediate != 0 ? JNI_TRUE : JNI_FALSE));
    if ((*env)->ExceptionCheck(env)) {
      (*env)->ExceptionClear(env);
    }
    (*env)->DeleteLocalRef(env, local_plugin);
  }

  fl_release_env(did_attach);
}

FL_JNI_EXPORT void fastlottie_jni_trim_pool(void) {
  int did_attach = 0;
  JNIEnv *env = fl_get_env(&did_attach);
  if (!env) return;

  jobject local_plugin = NULL;
  jmethodID mid_trim = NULL;
  pthread_mutex_lock(&g_plugin_lock);
  if (g_plugin_ref && g_mid_trim) {
    local_plugin = (*env)->NewLocalRef(env, g_plugin_ref);
    mid_trim = g_mid_trim;
  }
  pthread_mutex_unlock(&g_plugin_lock);

  if (local_plugin) {
    (*env)->CallVoidMethod(env, local_plugin, mid_trim);
    if ((*env)->ExceptionCheck(env)) {
      (*env)->ExceptionClear(env);
    }
    (*env)->DeleteLocalRef(env, local_plugin);
  }

  fl_release_env(did_attach);
}
