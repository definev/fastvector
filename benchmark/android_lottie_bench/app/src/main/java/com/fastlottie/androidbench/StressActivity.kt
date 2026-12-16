package com.fastlottie.androidbench

import android.app.Activity
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.util.Log
import android.view.Choreographer
import android.view.FrameMetrics
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.view.ViewTreeObserver
import android.view.Window
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.GridLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView
import com.airbnb.lottie.LottieAnimationView
import com.airbnb.lottie.LottieComposition
import com.airbnb.lottie.LottieCompositionFactory
import com.airbnb.lottie.LottieDrawable
import com.airbnb.lottie.RenderMode
import com.dotlottie.dlplayer.Config as DLConfig
import com.dotlottie.dlplayer.Mode
import com.dotlottie.dlplayer.createDefaultLayout
import com.lottiefiles.dotlottie.core.drawable.DotLottieDrawable
import com.lottiefiles.dotlottie.core.jni.DotLottiePlayer as DotLottieJNI
import com.lottiefiles.dotlottie.core.util.DotLottieContent
import org.json.JSONObject
import java.io.File
import java.util.concurrent.Callable
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.Executors
import kotlin.math.max
import kotlin.math.roundToInt

class StressActivity : Activity() {
    companion object {
        private const val TAG = "AndroidStressBench"
        private const val BUDGET_MS = 1000.0 / 90.0 // Pixel 7a 90 Hz = 11.111 ms
    }

    data class FixtureEntry(val name: String, val category: String, val jsonPath: String)

    private lateinit var rootContainer: FrameLayout
    private lateinit var metricsThread: HandlerThread
    private lateinit var metricsHandler: Handler
    private val mainHandler = Handler(Looper.getMainLooper())

    private var scenario = "S1"
    private var engine = "lottie_android" // "lottie_android" | "dotlottie_android"
    private var warmupSec = 3
    private var measureSec = 10

    @Volatile private var measuring = false
    @Volatile private var finished = false
    @Volatile private var waitingFirstFrame = false
    private var onFirstFrameRendered: (() -> Unit)? = null

    private var loadMs = 0.0
    private var ttffMs = 0.0

    private val uiMsList = CopyOnWriteArrayList<Double>()
    private val rasterMsList = CopyOnWriteArrayList<Double>()
    private val totalMsList = CopyOnWriteArrayList<Double>()
    @Volatile private var overBudgetUi = 0
    @Volatile private var overBudgetRaster = 0
    @Volatile private var overBudgetTotal = 0

    private val activeDotDrawables = mutableListOf<DotLottieDrawable>()
    private var scrollCallback: Choreographer.FrameCallback? = null

    private val frameMetricsListener =
        Window.OnFrameMetricsAvailableListener { _, metrics, _ ->
            if (waitingFirstFrame) {
                waitingFirstFrame = false
                onFirstFrameRendered?.invoke()
            }
            if (!measuring || finished) return@OnFrameMetricsAvailableListener
            val uiNs =
                metrics.getMetric(FrameMetrics.INPUT_HANDLING_DURATION) +
                    metrics.getMetric(FrameMetrics.ANIMATION_DURATION) +
                    metrics.getMetric(FrameMetrics.LAYOUT_MEASURE_DURATION) +
                    metrics.getMetric(FrameMetrics.DRAW_DURATION)
            val rasterNs =
                metrics.getMetric(FrameMetrics.SYNC_DURATION) +
                    metrics.getMetric(FrameMetrics.COMMAND_ISSUE_DURATION) +
                    metrics.getMetric(FrameMetrics.SWAP_BUFFERS_DURATION)
            val totalNs = metrics.getMetric(FrameMetrics.TOTAL_DURATION)

            val uiMs = uiNs / 1e6
            val rasterMs = rasterNs / 1e6
            val totalMs = totalNs / 1e6
            uiMsList.add(uiMs)
            rasterMsList.add(rasterMs)
            totalMsList.add(totalMs)
            if (uiMs > BUDGET_MS) overBudgetUi++
            if (rasterMs > BUDGET_MS) overBudgetRaster++
            if (totalMs > BUDGET_MS) overBudgetTotal++
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)

        rootContainer = FrameLayout(this).apply {
            setBackgroundColor(Color.parseColor("#101216"))
        }
        setContentView(rootContainer)

        metricsThread = HandlerThread("FrameMetricsThread").apply { start() }
        metricsHandler = Handler(metricsThread.looper)
        window.addOnFrameMetricsAvailableListener(frameMetricsListener, metricsHandler)

        scenario = intent.getStringExtra("scenario") ?: "S1"
        engine = intent.getStringExtra("engine") ?: "lottie_android"
        warmupSec = intent.getIntExtra("warmup_sec", 3)
        measureSec = intent.getIntExtra("measure_sec", 10)

        val baseDir = getExternalFilesDir(null)!!
        for (f in listOf("WARMUP_DONE", "STRESS_DONE", "STRESS_ERROR")) {
            File(baseDir, f).delete()
        }

        val coldStartNs = System.nanoTime()
        Thread { loadAndMount(baseDir, coldStartNs) }.start()
    }

    override fun onDestroy() {
        scrollCallback?.let { Choreographer.getInstance().removeFrameCallback(it) }
        try {
            window.removeOnFrameMetricsAvailableListener(frameMetricsListener)
        } catch (_: Throwable) {}
        metricsThread.quitSafely()
        for (d in activeDotDrawables) {
            try { d.release() } catch (_: Throwable) {}
        }
        activeDotDrawables.clear()
        super.onDestroy()
    }

    private fun dp(v: Int): Int = (v * resources.displayMetrics.density).roundToInt()

    private fun parseManifest(file: File): List<FixtureEntry> {
        val out = ArrayList<FixtureEntry>()
        for (raw in file.readLines()) {
            val line = raw.trim()
            if (line.isEmpty() || line.startsWith("#")) continue
            val cols = line.split('\t')
            if (cols.size < 3) continue
            out.add(FixtureEntry(cols[0], cols[1], cols[2]))
        }
        return out
    }

    private fun makeDotLottieConfig(): DLConfig = DLConfig(
        autoplay = true,
        loopAnimation = true,
        mode = Mode.FORWARD,
        speed = 1f,
        useFrameInterpolation = false,
        backgroundColor = Color.TRANSPARENT.toUInt(),
        segment = emptyList(),
        marker = "",
        layout = createDefaultLayout(),
        themeId = "",
        stateMachineId = "",
        animationId = "",
        loopCount = 0u,
    )

    private fun makeDotLottieDrawable(jsonStr: String, sizePx: Int): DotLottieDrawable {
        val d = DotLottieDrawable(
            animationData = DotLottieContent.Json(jsonStr),
            width = sizePx,
            height = sizePx,
            dotLottieEventListener = mutableListOf(),
            config = makeDotLottieConfig(),
            threads = null,
            assetResolver = null,
        )
        d.setBounds(0, 0, sizePx, sizePx)
        d.start()
        return d
    }

    private fun makeLottieView(comp: LottieComposition, sizePx: Int): LottieAnimationView {
        return LottieAnimationView(this).apply {
            @Suppress("DEPRECATION")
            enableMergePathsForKitKatAndAbove(true)
            setApplyingOpacityToLayersEnabled(true)
            renderMode = RenderMode.HARDWARE
            repeatCount = LottieDrawable.INFINITE
            setComposition(comp)
            layoutParams = ViewGroup.LayoutParams(sizePx, sizePx)
            playAnimation()
        }
    }

    private fun loadAndMount(baseDir: File, coldStartNs: Long) {
        try {
            val fixtures = parseManifest(File(baseDir, "corpus/manifest.tsv"))
            val selected = if (scenario == "S2" || scenario == "S3") {
                listOf(fixtures.firstOrNull { it.name == "tg_vicat_1" } ?: fixtures.first())
            } else {
                fixtures
            }

            if (engine == "dotlottie_android") {
                DotLottieJNI.ensureAndroidInitialized(applicationContext)
            }

            // Load from disk & parse in parallel (matching Flutter's compile pool)
            val pool = Executors.newFixedThreadPool(4)
            val jsonList: List<String>
            val lottieComps: List<LottieComposition>

            if (engine == "lottie_android") {
                val futures = selected.map { fx ->
                    pool.submit(Callable {
                        val s = File(fx.jsonPath).readText(Charsets.UTF_8)
                        val comp = LottieCompositionFactory.fromJsonStringSync(s, null).value
                            ?: throw RuntimeException("Failed to parse ${fx.name}")
                        Pair(s, comp)
                    })
                }
                val pairs = futures.map { it.get() }
                jsonList = pairs.map { it.first }
                lottieComps = pairs.map { it.second }
            } else {
                val futures = selected.map { fx ->
                    pool.submit(Callable { File(fx.jsonPath).readText(Charsets.UTF_8) })
                }
                jsonList = futures.map { it.get() }
                lottieComps = emptyList()
            }
            pool.shutdown()

            loadMs = (System.nanoTime() - coldStartNs) / 1e6

            mainHandler.post {
                mountScenario(baseDir, coldStartNs, jsonList, lottieComps)
            }
        } catch (t: Throwable) {
            val msg = Log.getStackTraceString(t)
            File(baseDir, "STRESS_ERROR").writeText(msg)
            Log.e(TAG, "Error in StressActivity:\n$msg")
        }
    }

    private fun mountScenario(
        baseDir: File,
        coldStartNs: Long,
        jsonList: List<String>,
        lottieComps: List<LottieComposition>,
    ) {
        try {
            rootContainer.removeAllViews()
            var recyclerView: RecyclerView? = null

            when (scenario) {
                "S1", "S5" -> {
                    val cellPx = dp(88)
                    val gapPx = dp(4)
                    val grid = GridLayout(this).apply {
                        columnCount = 4
                        rowCount = 4
                    }
                    for (i in jsonList.indices) {
                        val v: View = if (engine == "lottie_android") {
                            makeLottieView(lottieComps[i], cellPx)
                        } else {
                            val d = makeDotLottieDrawable(jsonList[i], cellPx)
                            activeDotDrawables.add(d)
                            ImageView(this).apply { setImageDrawable(d) }
                        }
                        val lp = GridLayout.LayoutParams().apply {
                            width = cellPx
                            height = cellPx
                            setMargins(gapPx / 2, gapPx / 2, gapPx / 2, gapPx / 2)
                        }
                        grid.addView(v, lp)
                    }
                    rootContainer.addView(
                        grid,
                        FrameLayout.LayoutParams(
                            FrameLayout.LayoutParams.WRAP_CONTENT,
                            FrameLayout.LayoutParams.WRAP_CONTENT,
                            Gravity.CENTER,
                        )
                    )
                }
                "S2" -> {
                    val cellPx = dp(80)
                    val gapPx = dp(4)
                    val grid = GridLayout(this).apply {
                        columnCount = 4
                        rowCount = 6
                    }
                    for (i in 0 until 24) {
                        val v: View = if (engine == "lottie_android") {
                            makeLottieView(lottieComps[0], cellPx)
                        } else {
                            val d = makeDotLottieDrawable(jsonList[0], cellPx)
                            activeDotDrawables.add(d)
                            ImageView(this).apply { setImageDrawable(d) }
                        }
                        val lp = GridLayout.LayoutParams().apply {
                            width = cellPx
                            height = cellPx
                            setMargins(gapPx / 2, gapPx / 2, gapPx / 2, gapPx / 2)
                        }
                        grid.addView(v, lp)
                    }
                    rootContainer.addView(
                        grid,
                        FrameLayout.LayoutParams(
                            FrameLayout.LayoutParams.WRAP_CONTENT,
                            FrameLayout.LayoutParams.WRAP_CONTENT,
                            Gravity.CENTER,
                        )
                    )
                }
                "S3" -> {
                    val sizePx = dp(380)
                    val v: View = if (engine == "lottie_android") {
                        makeLottieView(lottieComps[0], sizePx)
                    } else {
                        val d = makeDotLottieDrawable(jsonList[0], sizePx)
                        activeDotDrawables.add(d)
                        ImageView(this).apply { setImageDrawable(d) }
                    }
                    rootContainer.addView(
                        v,
                        FrameLayout.LayoutParams(sizePx, sizePx, Gravity.CENTER)
                    )
                }
                "S4" -> {
                    val cellPx = dp(88)
                    val rowH = dp(96)
                    val rv = RecyclerView(this).apply {
                        layoutManager = LinearLayoutManager(this@StressActivity)
                        adapter = StickerRowAdapter(
                            rowCount = 60,
                            cellPx = cellPx,
                            rowHeightPx = rowH,
                            engine = engine,
                            jsonList = jsonList,
                            lottieComps = lottieComps,
                        )
                    }
                    recyclerView = rv
                    rootContainer.addView(
                        rv,
                        FrameLayout.LayoutParams(
                            FrameLayout.LayoutParams.MATCH_PARENT,
                            FrameLayout.LayoutParams.MATCH_PARENT,
                        )
                    )
                }
            }

            // Wait for first actual rendered frame after views are mounted
            val onDrawDone = object : ViewTreeObserver.OnDrawListener {
                var triggered = false
                override fun onDraw() {
                    if (triggered) return
                    triggered = true
                    mainHandler.post {
                        rootContainer.viewTreeObserver.removeOnDrawListener(this)
                    }
                    onFirstFrameRendered = {
                        ttffMs = (System.nanoTime() - coldStartNs) / 1e6
                        mainHandler.post { afterFirstFrame(baseDir, recyclerView) }
                    }
                    waitingFirstFrame = true
                }
            }
            rootContainer.viewTreeObserver.addOnDrawListener(onDrawDone)
        } catch (t: Throwable) {
            val msg = Log.getStackTraceString(t)
            File(baseDir, "STRESS_ERROR").writeText(msg)
            Log.e(TAG, "Mount error:\n$msg")
        }
    }

    private fun startAutoScroll(rv: RecyclerView) {
        val speedPxPerSec = 600f * resources.displayMetrics.density
        var dir = 1f
        var lastNs = 0L
        var accum = 0f
        val cb = object : Choreographer.FrameCallback {
            override fun doFrame(frameTimeNanos: Long) {
                if (finished) return
                if (lastNs != 0L) {
                    val dt = (frameTimeNanos - lastNs) / 1e9f
                    if (dt > 0f && dt < 0.2f) {
                        accum += dir * speedPxPerSec * dt
                        val step = accum.toInt()
                        if (step != 0) {
                            accum -= step
                            if (step > 0 && !rv.canScrollVertically(1)) {
                                dir = -1f
                            } else if (step < 0 && !rv.canScrollVertically(-1)) {
                                dir = 1f
                            } else {
                                rv.scrollBy(0, step)
                            }
                        }
                    }
                }
                lastNs = frameTimeNanos
                Choreographer.getInstance().postFrameCallback(this)
            }
        }
        scrollCallback = cb
        Choreographer.getInstance().postFrameCallback(cb)
    }

    private fun afterFirstFrame(baseDir: File, rv: RecyclerView?) {
        if (scenario == "S5") {
            File(baseDir, "WARMUP_DONE").writeText("OK\n")
            mainHandler.postDelayed({ finishStress(baseDir) }, 800L)
            return
        }

        if (scenario == "S4" && rv != null) {
            startAutoScroll(rv)
        }

        // Warmup phase
        mainHandler.postDelayed({
            uiMsList.clear()
            rasterMsList.clear()
            totalMsList.clear()
            overBudgetUi = 0
            overBudgetRaster = 0
            overBudgetTotal = 0
            measuring = true
            File(baseDir, "WARMUP_DONE").writeText("OK\n")

            mainHandler.postDelayed({
                measuring = false
                finishStress(baseDir)
            }, measureSec * 1000L)
        }, warmupSec * 1000L)
    }

    private fun pctSorted(sorted: DoubleArray, p: Double): Double {
        if (sorted.isEmpty()) return 0.0
        val idx = ((sorted.size - 1) * p).roundToInt().coerceIn(0, sorted.size - 1)
        return sorted[idx]
    }

    private fun r3(v: Double): Double = (v * 1000.0).roundToInt() / 1000.0

    private fun finishStress(baseDir: File) {
        if (finished) return
        finished = true
        val u = uiMsList.toDoubleArray().also { it.sort() }
        val r = rasterMsList.toDoubleArray().also { it.sort() }
        val t = totalMsList.toDoubleArray().also { it.sort() }
        val n = t.size

        val report = JSONObject().apply {
            put("engine", engine)
            put("scenario", scenario)
            put("version", if (engine == "lottie_android") "6.7.1" else "0.18.1")
            put("load_ms", r3(loadMs))
            put("ttff_ms", r3(ttffMs))
            put("frames", n)
            put("ui_p50_ms", r3(pctSorted(u, 0.50)))
            put("ui_p95_ms", r3(pctSorted(u, 0.95)))
            put("ui_max_ms", r3(if (u.isEmpty()) 0.0 else u.last()))
            put("raster_p50_ms", r3(pctSorted(r, 0.50)))
            put("raster_p95_ms", r3(pctSorted(r, 0.95)))
            put("raster_max_ms", r3(if (r.isEmpty()) 0.0 else r.last()))
            put("total_p50_ms", r3(pctSorted(t, 0.50)))
            put("total_p95_ms", r3(pctSorted(t, 0.95)))
            put("total_max_ms", r3(if (t.isEmpty()) 0.0 else t.last()))
            put("over_budget_ui", overBudgetUi)
            put("over_budget_raster", overBudgetRaster)
            put("over_budget_total", overBudgetTotal)
            put(
                "jank_pct_ui_or_raster",
                if (n > 0) r3(100.0 * max(overBudgetUi, overBudgetRaster) / n) else 0.0,
            )
            put(
                "jank_pct_total",
                if (n > 0) r3(100.0 * overBudgetTotal / n) else 0.0,
            )
            put("peak_rss_bytes", BenchAffinity.getPeakRssBytes())
        }

        File(baseDir, "stress_result.json").writeText(report.toString(2), Charsets.UTF_8)
        File(baseDir, "STRESS_DONE").writeText("OK\n", Charsets.UTF_8)
        Log.i(TAG, "ANDROID_STRESS_DONE: $engine $scenario frames=$n ttff=${r3(ttffMs)}ms")
    }

    inner class StickerRowAdapter(
        private val rowCount: Int,
        private val cellPx: Int,
        private val rowHeightPx: Int,
        private val engine: String,
        private val jsonList: List<String>,
        private val lottieComps: List<LottieComposition>,
    ) : RecyclerView.Adapter<StickerRowAdapter.RowVH>() {

        inner class RowVH(val row: LinearLayout, val cells: List<View>) : RecyclerView.ViewHolder(row) {
            val drawables = arrayOfNulls<DotLottieDrawable>(4)
        }

        override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): RowVH {
            val row = LinearLayout(parent.context).apply {
                orientation = LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER
                layoutParams = RecyclerView.LayoutParams(
                    RecyclerView.LayoutParams.MATCH_PARENT,
                    rowHeightPx,
                )
            }
            val cells = ArrayList<View>(4)
            for (c in 0 until 4) {
                val v: View = if (engine == "lottie_android") {
                    LottieAnimationView(parent.context).apply {
                        @Suppress("DEPRECATION")
                        enableMergePathsForKitKatAndAbove(true)
                        setApplyingOpacityToLayersEnabled(true)
                        renderMode = RenderMode.HARDWARE
                        repeatCount = LottieDrawable.INFINITE
                    }
                } else {
                    ImageView(parent.context)
                }
                val lp = LinearLayout.LayoutParams(cellPx, cellPx).apply {
                    weight = 1f
                    gravity = Gravity.CENTER
                }
                row.addView(v, lp)
                cells.add(v)
            }
            return RowVH(row, cells)
        }

        override fun getItemCount(): Int = rowCount

        override fun onBindViewHolder(holder: RowVH, position: Int) {
            for (c in 0 until 4) {
                val idx = (position * 4 + c) % jsonList.size
                if (engine == "lottie_android") {
                    val lv = holder.cells[c] as LottieAnimationView
                    lv.setComposition(lottieComps[idx])
                    lv.playAnimation()
                } else {
                    holder.drawables[c]?.release()
                    val d = makeDotLottieDrawable(jsonList[idx], cellPx)
                    holder.drawables[c] = d
                    (holder.cells[c] as ImageView).setImageDrawable(d)
                }
            }
        }

        override fun onViewRecycled(holder: RowVH) {
            for (c in 0 until 4) {
                if (engine == "lottie_android") {
                    (holder.cells[c] as LottieAnimationView).cancelAnimation()
                } else {
                    holder.drawables[c]?.release()
                    holder.drawables[c] = null
                    (holder.cells[c] as ImageView).setImageDrawable(null)
                }
            }
            super.onViewRecycled(holder)
        }
    }
}
