#define _GNU_SOURCE
#include <jni.h>
#include <sched.h>
#include <stdint.h>
#include <sys/resource.h>

JNIEXPORT jint JNICALL
Java_com_fastlottie_androidbench_BenchAffinity_pinToCpu(JNIEnv* env, jclass cls, jint cpu) {
    cpu_set_t set;
    CPU_ZERO(&set);
    CPU_SET((int)cpu, &set);
    return (jint)sched_setaffinity(0, sizeof(set), &set);
}

JNIEXPORT jint JNICALL
Java_com_fastlottie_androidbench_BenchAffinity_getCurrentCpu(JNIEnv* env, jclass cls) {
    return (jint)sched_getcpu();
}

JNIEXPORT jlong JNICALL
Java_com_fastlottie_androidbench_BenchAffinity_getPeakRssBytes(JNIEnv* env, jclass cls) {
    struct rusage ru;
    if (getrusage(RUSAGE_SELF, &ru) != 0) return 0;
    return (jlong)((uint64_t)ru.ru_maxrss * 1024ULL);
}
