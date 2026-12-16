package com.fastlottie.androidbench

import android.app.Activity
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.view.Gravity
import android.view.WindowManager
import android.widget.TextView
import com.airbnb.lottie.LottieComposition
import com.airbnb.lottie.LottieCompositionFactory
import com.airbnb.lottie.LottieDrawable
import com.airbnb.lottie.RenderMode
import com.dotlottie.dlplayer.DotLottiePlayer
import com.dotlottie.dlplayer.createDefaultConfig
import com.lottiefiles.dotlottie.core.jni.DotLottiePlayer as DotLottieJNI
import org.json.JSONObject
import java.io.File
import java.nio.ByteBuffer
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

class MainActivity : Activity() {
    companion object {
        private const val TAG = "AndroidLottieBench"
        private const val PIN_CPU = 6 // Pixel 7a Cortex-X1 (2.85 GHz)
        private val SIZES = intArrayOf(128, 256, 512)
        private const val WARMUP = 3
        private const val ROUNDS = 15
        private const val LOAD_ROUNDS = 15
        private const val VERIFY_SIZE = 256
    }

    data class FixtureEntry(
        val name: String,
        val category: String,
        val jsonPath: String,
        val totalFrames: Int,
        val frames: IntArray,
        val verifyFrame: Int,
    )

    private lateinit var statusView: TextView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        statusView = TextView(this).apply {
            setBackgroundColor(Color.BLACK)
            setTextColor(Color.WHITE)
            textSize = 16f
            gravity = Gravity.CENTER
            setPadding(48, 48, 48, 48)
            text = "Starting Android native Lottie benchmarks..."
        }
        setContentView(statusView)

        val engineFilter = intent.getStringExtra("engine") ?: "all"
        Thread { runBenchmarks(engineFilter) }.start()
    }

    private fun updateStatus(msg: String) {
        Log.i(TAG, msg)
        runOnUiThread { statusView.text = msg }
    }

    private fun parseManifest(file: File): List<FixtureEntry> {
        val out = ArrayList<FixtureEntry>()
        for (raw in file.readLines()) {
            val line = raw.trim()
            if (line.isEmpty() || line.startsWith("#")) continue
            val cols = line.split('\t')
            if (cols.size < 6) continue
            val frames = cols[4].split(',').filter { it.isNotBlank() }.map { it.trim().toInt() }.toIntArray()
            out.add(
                FixtureEntry(
                    name = cols[0],
                    category = cols[1],
                    jsonPath = cols[2],
                    totalFrames = cols[3].toInt(),
                    frames = frames,
                    verifyFrame = cols[5].toInt(),
                )
            )
        }
        return out
    }

    private fun rgbaBytesToBgraInPlace(bytes: ByteArray) {
        var i = 0
        while (i + 3 < bytes.size) {
            val r = bytes[i]
            bytes[i] = bytes[i + 2]
            bytes[i + 2] = r
            i += 4
        }
    }

    private fun fnv1a32Bytes(bytes: ByteArray): Long {
        var h = 0x811c9dc5L
        for (b in bytes) {
            h = (h xor (b.toLong() and 0xffL))
            h = (h * 0x01000193L) and 0xffffffffL
        }
        return h
    }

    private fun countNonZeroPixels(bytes: ByteArray): Int {
        var nz = 0
        var i = 0
        while (i + 3 < bytes.size) {
            if ((bytes[i].toInt() or bytes[i + 1].toInt() or bytes[i + 2].toInt() or bytes[i + 3].toInt()) != 0) {
                nz++
            }
            i += 4
        }
        return nz
    }

    private fun percentileSorted(v: DoubleArray, p: Double): Double {
        if (v.isEmpty()) return 0.0
        val idx = ((v.size - 1) * p).roundToInt().coerceIn(0, v.size - 1)
        return v[idx]
    }

    private fun round3(v: Double): Double = (v * 1000.0).roundToInt() / 1000.0

    private fun runLottieAndroid(fixtures: List<FixtureEntry>, dumpDir: File): JSONObject {
        val affRc = BenchAffinity.pinToCpu(PIN_CPU)
        val actualCpu = BenchAffinity.getCurrentCpu()
        dumpDir.mkdirs()

        val fixturesObj = JSONObject()
        for (fx in fixtures) {
            val jsonStr = File(fx.jsonPath).readText(Charsets.UTF_8)

            // Phase A: Load + parse (uncached: cacheKey = null)
            val loadUs = DoubleArray(LOAD_ROUNDS)
            var comp: LottieComposition? = null
            for (r in 0 until LOAD_ROUNDS) {
                val t0 = System.nanoTime()
                val res = LottieCompositionFactory.fromJsonStringSync(jsonStr, null)
                val t1 = System.nanoTime()
                comp = res.value ?: throw RuntimeException("lottie-android failed to parse ${fx.name}: ${res.exception}")
                loadUs[r] = (t1 - t0) / 1000.0
            }
            loadUs.sort()
            val loadMedian = loadUs[loadUs.size / 2]
            val loadMean = loadUs.average()

            val activeComp = comp!!
            val startF = activeComp.startFrame.roundToInt()
            val endF = activeComp.endFrame.roundToInt()
            val totalFrames = max(1, (activeComp.endFrame - activeComp.startFrame).roundToInt())
            val maxOffset = max(0, totalFrames - 1)
            val compW = max(1, activeComp.bounds.width())
            val compH = max(1, activeComp.bounds.height())

            fun makeDrawable(): LottieDrawable {
                return LottieDrawable().apply {
                    @Suppress("DEPRECATION")
                    enableMergePathsForKitKatAndAbove(true)
                    isApplyingOpacityToLayersEnabled = true
                    renderMode = RenderMode.HARDWARE
                    composition = activeComp
                    setBounds(0, 0, compW, compH)
                }
            }

            // Verification dump @ VERIFY_SIZE
            run {
                val bmp = Bitmap.createBitmap(VERIFY_SIZE, VERIFY_SIZE, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bmp)
                val drawable = makeDrawable()
                val scale = min(VERIFY_SIZE.toFloat() / compW, VERIFY_SIZE.toFloat() / compH)
                val dx = (VERIFY_SIZE - compW * scale) * 0.5f
                val dy = (VERIFY_SIZE - compH * scale) * 0.5f
                val vf = (startF + fx.verifyFrame.coerceIn(0, maxOffset)).coerceIn(startF, endF)
                bmp.eraseColor(0)
                drawable.frame = vf
                canvas.save()
                canvas.translate(dx, dy)
                canvas.scale(scale, scale)
                drawable.draw(canvas)
                canvas.restore()

                val bytes = ByteArray(VERIFY_SIZE * VERIFY_SIZE * 4)
                bmp.copyPixelsToBuffer(ByteBuffer.wrap(bytes))
                rgbaBytesToBgraInPlace(bytes)
                File(dumpDir, "${fx.name}.argb").writeBytes(bytes)
                bmp.recycle()
            }

            val sizesObj = JSONObject()
            for (size in SIZES) {
                val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bmp)
                val drawable = makeDrawable()
                val scale = min(size.toFloat() / compW, size.toFloat() / compH)
                val dx = (size - compW * scale) * 0.5f
                val dy = (size - compH * scale) * 0.5f
                val frameVals = IntArray(fx.frames.size) { i ->
                    (startF + fx.frames[i].coerceIn(0, maxOffset)).coerceIn(startF, endF)
                }

                // Warmup
                for (w in 0 until WARMUP) {
                    for (f in frameVals) {
                        bmp.eraseColor(0)
                        drawable.frame = f
                        canvas.save()
                        canvas.translate(dx, dy)
                        canvas.scale(scale, scale)
                        drawable.draw(canvas)
                        canvas.restore()
                    }
                }

                // Verification pass (outside timed loop)
                var checksum = 0x811c9dc5L
                var totalNz = 0L
                val tmpBytes = ByteArray(size * size * 4)
                for (f in frameVals) {
                    bmp.eraseColor(0)
                    drawable.frame = f
                    canvas.save()
                    canvas.translate(dx, dy)
                    canvas.scale(scale, scale)
                    drawable.draw(canvas)
                    canvas.restore()
                    bmp.copyPixelsToBuffer(ByteBuffer.wrap(tmpBytes))
                    checksum = checksum xor fnv1a32Bytes(tmpBytes)
                    totalNz += countNonZeroPixels(tmpBytes)
                }

                // Timed rounds
                val perRoundUs = DoubleArray(ROUNDS)
                for (r in 0 until ROUNDS) {
                    val t0 = System.nanoTime()
                    for (f in frameVals) {
                        bmp.eraseColor(0)
                        drawable.frame = f
                        canvas.save()
                        canvas.translate(dx, dy)
                        canvas.scale(scale, scale)
                        drawable.draw(canvas)
                        canvas.restore()
                    }
                    val t1 = System.nanoTime()
                    perRoundUs[r] = (t1 - t0) / (1000.0 * frameVals.size)
                }

                perRoundUs.sort()
                val medianUs = perRoundUs[perRoundUs.size / 2]
                val meanUs = perRoundUs.average()
                val p95Us = percentileSorted(perRoundUs, 0.95)
                val minUs = perRoundUs.first()
                val maxUs = perRoundUs.last()
                val fps = if (medianUs > 0.0) 1e6 / medianUs else 0.0

                sizesObj.put(
                    "${size}x$size",
                    JSONObject().apply {
                        put("median_us", round3(medianUs))
                        put("mean_us", round3(meanUs))
                        put("p95_us", round3(p95Us))
                        put("min_us", round3(minUs))
                        put("max_us", round3(maxUs))
                        put("fps_median", round3(fps))
                        put("checksum", checksum.toString(16).padStart(8, '0'))
                        put("avg_non_zero_pixels", round3(totalNz.toDouble() / frameVals.size))
                    }
                )
                bmp.recycle()
            }

            fixturesObj.put(
                fx.name,
                JSONObject().apply {
                    put("category", fx.category)
                    put("total_frames_reported", totalFrames)
                    put("sample_frames", fx.frames.size)
                    put("load_median_us", round3(loadMedian))
                    put("load_mean_us", round3(loadMean))
                    put("sizes", sizesObj)
                }
            )
        }

        return JSONObject().apply {
            put("engine", "lottie-android")
            put("version", "6.7.1")
            put("config", JSONObject().apply {
                put("threads", 1)
                put("canvas", "Skia CPU Bitmap ARGB_8888")
                put("warmup", WARMUP)
                put("rounds", ROUNDS)
                put("load_rounds", LOAD_ROUNDS)
                put("pin_cpu", PIN_CPU)
                put("affinity_rc", affRc)
                put("actual_cpu", actualCpu)
            })
            put("fixtures", fixturesObj)
            put("peak_rss_bytes", BenchAffinity.getPeakRssBytes())
        }
    }

    private fun runDotLottieAndroid(
        fixtures: List<FixtureEntry>,
        threads: UInt?,
        dumpDir: File?,
    ): JSONObject {
        val affRc = if (threads == 0u) BenchAffinity.pinToCpu(PIN_CPU) else -2
        val actualCpu = BenchAffinity.getCurrentCpu()
        DotLottieJNI.ensureAndroidInitialized(applicationContext)
        dumpDir?.mkdirs()

        val fixturesObj = JSONObject()
        for (fx in fixtures) {
            val jsonStr = File(fx.jsonPath).readText(Charsets.UTF_8)

            // Phase A: Load + parse (dotlottie-android 0.18.1 requires setSwTarget before loadAnimationData)
            val loadUs = DoubleArray(LOAD_ROUNDS)
            var totalFramesReported = 1
            val loadBmp = Bitmap.createBitmap(VERIFY_SIZE, VERIFY_SIZE, Bitmap.Config.ARGB_8888)
            for (r in 0 until LOAD_ROUNDS) {
                val cfg = createDefaultConfig()
                val p = if (threads != null) {
                    DotLottiePlayer.withThreads(cfg, threads)
                } else {
                    DotLottiePlayer(cfg)
                }
                val ptr = DotLottieJNI.nativeLockBitmapPixels(loadBmp)
                p.setSwTarget(ptr, VERIFY_SIZE.toUInt(), VERIFY_SIZE.toUInt())
                val t0 = System.nanoTime()
                val ok = p.loadAnimationData(jsonStr)
                val t1 = System.nanoTime()
                if (!ok) {
                    DotLottieJNI.nativeUnlockBitmapPixels(loadBmp)
                    p.destroy()
                    loadBmp.recycle()
                    throw RuntimeException("dotlottie-android failed to load ${fx.name}")
                }
                if (r == 0) {
                    totalFramesReported = max(1, p.totalFrames().roundToInt())
                }
                DotLottieJNI.nativeUnlockBitmapPixels(loadBmp)
                p.destroy()
                loadUs[r] = (t1 - t0) / 1000.0
            }
            loadBmp.recycle()
            loadUs.sort()
            val loadMedian = loadUs[loadUs.size / 2]
            val loadMean = loadUs.average()
            val maxFrame = max(0f, totalFramesReported - 1f)

            // Verification dump @ VERIFY_SIZE
            if (dumpDir != null) {
                val bmp = Bitmap.createBitmap(VERIFY_SIZE, VERIFY_SIZE, Bitmap.Config.ARGB_8888)
                val cfg = createDefaultConfig()
                val p = if (threads != null) {
                    DotLottiePlayer.withThreads(cfg, threads)
                } else {
                    DotLottiePlayer(cfg)
                }
                val ptr = DotLottieJNI.nativeLockBitmapPixels(bmp)
                p.setSwTarget(ptr, VERIFY_SIZE.toUInt(), VERIFY_SIZE.toUInt())
                p.loadAnimationData(jsonStr)
                val vf = min(fx.verifyFrame.toFloat(), maxFrame)
                p.setFrame(vf)
                p.render()
                DotLottieJNI.nativeUnlockBitmapPixels(bmp)
                p.destroy()

                val bytes = ByteArray(VERIFY_SIZE * VERIFY_SIZE * 4)
                bmp.copyPixelsToBuffer(ByteBuffer.wrap(bytes))
                rgbaBytesToBgraInPlace(bytes)
                File(dumpDir, "${fx.name}.argb").writeBytes(bytes)
                bmp.recycle()
            }

            val sizesObj = JSONObject()
            for (size in SIZES) {
                val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
                val cfg = createDefaultConfig()
                val p = if (threads != null) {
                    DotLottiePlayer.withThreads(cfg, threads)
                } else {
                    DotLottiePlayer(cfg)
                }
                val ptr = DotLottieJNI.nativeLockBitmapPixels(bmp)
                p.setSwTarget(ptr, size.toUInt(), size.toUInt())
                p.loadAnimationData(jsonStr)

                val frameVals = FloatArray(fx.frames.size) { i ->
                    min(fx.frames[i].toFloat(), maxFrame)
                }

                // Warmup
                for (w in 0 until WARMUP) {
                    for (f in frameVals) {
                        p.setFrame(f)
                        p.render()
                    }
                }

                // Verification pass (outside timed loop)
                var checksum = 0x811c9dc5L
                var totalNz = 0L
                val tmpBytes = ByteArray(size * size * 4)
                for (f in frameVals) {
                    p.setFrame(f)
                    p.render()
                    DotLottieJNI.nativeUnlockBitmapPixels(bmp)
                    bmp.copyPixelsToBuffer(ByteBuffer.wrap(tmpBytes))
                    checksum = checksum xor fnv1a32Bytes(tmpBytes)
                    totalNz += countNonZeroPixels(tmpBytes)
                    val ptr2 = DotLottieJNI.nativeLockBitmapPixels(bmp)
                    if (ptr2 != ptr) {
                        p.setSwTarget(ptr2, size.toUInt(), size.toUInt())
                    }
                }

                // Timed rounds (zero-copy locked bitmap pixels, exact production path)
                val perRoundUs = DoubleArray(ROUNDS)
                for (r in 0 until ROUNDS) {
                    val t0 = System.nanoTime()
                    for (f in frameVals) {
                        p.setFrame(f)
                        p.render()
                    }
                    val t1 = System.nanoTime()
                    perRoundUs[r] = (t1 - t0) / (1000.0 * frameVals.size)
                }

                DotLottieJNI.nativeUnlockBitmapPixels(bmp)
                p.destroy()
                bmp.recycle()

                perRoundUs.sort()
                val medianUs = perRoundUs[perRoundUs.size / 2]
                val meanUs = perRoundUs.average()
                val p95Us = percentileSorted(perRoundUs, 0.95)
                val minUs = perRoundUs.first()
                val maxUs = perRoundUs.last()
                val fps = if (medianUs > 0.0) 1e6 / medianUs else 0.0

                sizesObj.put(
                    "${size}x$size",
                    JSONObject().apply {
                        put("median_us", round3(medianUs))
                        put("mean_us", round3(meanUs))
                        put("p95_us", round3(p95Us))
                        put("min_us", round3(minUs))
                        put("max_us", round3(maxUs))
                        put("fps_median", round3(fps))
                        put("checksum", checksum.toString(16).padStart(8, '0'))
                        put("avg_non_zero_pixels", round3(totalNz.toDouble() / frameVals.size))
                    }
                )
            }

            fixturesObj.put(
                fx.name,
                JSONObject().apply {
                    put("category", fx.category)
                    put("total_frames_reported", totalFramesReported)
                    put("sample_frames", fx.frames.size)
                    put("load_median_us", round3(loadMedian))
                    put("load_mean_us", round3(loadMean))
                    put("sizes", sizesObj)
                }
            )
        }

        return JSONObject().apply {
            put("engine", "dotlottie-android")
            put("version", "0.18.1")
            put("config", JSONObject().apply {
                put("threads", threads?.toInt() ?: -1)
                put("warmup", WARMUP)
                put("rounds", ROUNDS)
                put("load_rounds", LOAD_ROUNDS)
                put("pin_cpu", if (threads == 0u) PIN_CPU else -1)
                put("affinity_rc", affRc)
                put("actual_cpu", actualCpu)
            })
            put("fixtures", fixturesObj)
            put("peak_rss_bytes", BenchAffinity.getPeakRssBytes())
        }
    }

    private fun runBenchmarks(engineFilter: String) {
        val baseDir = getExternalFilesDir(null)!!
        val doneFile = File(baseDir, "DONE_$engineFilter")
        val errFile = File(baseDir, "ERROR_$engineFilter")
        if (doneFile.exists()) doneFile.delete()
        if (errFile.exists()) errFile.delete()

        try {
            val manifest = File(baseDir, "corpus/manifest.tsv")
            val fixtures = parseManifest(manifest)
            val results = JSONObject()
            results.put("device", "${Build.MANUFACTURER} ${Build.MODEL} (Android ${Build.VERSION.RELEASE}, ${Build.SUPPORTED_ABIS.firstOrNull()})")

            if (engineFilter == "all" || engineFilter == "lottie_android") {
                updateStatus("Running lottie-android 6.7.1 (${fixtures.size} fixtures)...")
                results.put(
                    "lottie_android_1t",
                    runLottieAndroid(fixtures, File(baseDir, "dumps/lottie_android"))
                )
                Thread.sleep(3000)
            }
            if (engineFilter == "all" || engineFilter == "dotlottie_1t") {
                updateStatus("Running dotlottie-android 0.18.1 (1T, ${fixtures.size} fixtures)...")
                results.put(
                    "dotlottie_android_1t",
                    runDotLottieAndroid(fixtures, 0u, File(baseDir, "dumps/dotlottie_android"))
                )
                Thread.sleep(3000)
            }
            if (engineFilter == "all" || engineFilter == "dotlottie_default") {
                updateStatus("Running dotlottie-android 0.18.1 (default threads, ${fixtures.size} fixtures)...")
                results.put(
                    "dotlottie_android_default",
                    runDotLottieAndroid(fixtures, null, null)
                )
            }

            val outFile = File(baseDir, "results_$engineFilter.json")
            outFile.writeText(results.toString(2), Charsets.UTF_8)
            doneFile.writeText("OK\n", Charsets.UTF_8)
            updateStatus("DONE ($engineFilter)! Saved ${outFile.name}")
            Log.i(TAG, "ANDROID_LIBS_BENCH_DONE:$engineFilter")
        } catch (t: Throwable) {
            val msg = Log.getStackTraceString(t)
            errFile.writeText(msg, Charsets.UTF_8)
            updateStatus("ERROR ($engineFilter): ${t.message}")
            Log.e(TAG, "ANDROID_LIBS_BENCH_ERROR:$engineFilter\n$msg")
        }
    }
}
