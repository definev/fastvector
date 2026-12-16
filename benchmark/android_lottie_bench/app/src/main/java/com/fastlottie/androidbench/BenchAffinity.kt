package com.fastlottie.androidbench

object BenchAffinity {
    init {
        System.loadLibrary("benchaffinity")
    }

    @JvmStatic
    external fun pinToCpu(cpu: Int): Int

    @JvmStatic
    external fun getCurrentCpu(): Int

    @JvmStatic
    external fun getPeakRssBytes(): Long
}
