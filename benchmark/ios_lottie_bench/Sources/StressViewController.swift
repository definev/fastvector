import DotLottie
import Foundation
import Lottie
import UIKit

private struct FixtureEntry {
  let name: String
  let category: String
  let jsonPath: String
}

private struct StressConfig: Decodable {
  let engine: String?
  let scenario: String?
  let warmup_sec: Int?
  let measure_sec: Int?
  let rendering_engine: String? // "automatic" | "coreAnimation" | "mainThread"
}

private final class StickerRowCell: UITableViewCell {
  static let reuseId = "StickerRowCell"
  private let stack = UIStackView()
  private var lottieViews: [LottieAnimationView] = []
  private var dotPlayers: [DotLottieAnimation] = []
  private var dotHostViews: [UIView] = []

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    backgroundColor = .clear
    contentView.backgroundColor = .clear
    selectionStyle = .none
    stack.axis = .horizontal
    stack.alignment = .center
    stack.distribution = .equalSpacing
    stack.translatesAutoresizingMaskIntoConstraints = false
    contentView.addSubview(stack)
    NSLayoutConstraint.activate([
      stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
      stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
      stack.topAnchor.constraint(equalTo: contentView.topAnchor),
      stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
    ])
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    clearViews()
  }

  private func clearViews() {
    for v in lottieViews {
      v.stop()
      v.removeFromSuperview()
    }
    lottieViews.removeAll(keepingCapacity: true)
    for p in dotPlayers {
      _ = p.pause()
      _ = p.stop()
    }
    dotPlayers.removeAll(keepingCapacity: true)
    for v in dotHostViews {
      v.removeFromSuperview()
    }
    dotHostViews.removeAll(keepingCapacity: true)
  }

  func configure(
    row: Int,
    engine: String,
    jsonList: [String],
    lottieComps: [LottieAnimation],
    lottieConfig: LottieConfiguration
  ) {
    clearViews()
    let count = engine == "lottie_ios" ? lottieComps.count : jsonList.count
    guard count > 0 else { return }
    for col in 0..<4 {
      let idx = (row * 4 + col) % count
      if engine == "lottie_ios" {
        let av = LottieAnimationView(animation: lottieComps[idx], configuration: lottieConfig)
        av.loopMode = .loop
        av.contentMode = .scaleAspectFit
        av.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
          av.widthAnchor.constraint(equalToConstant: 88),
          av.heightAnchor.constraint(equalToConstant: 88),
        ])
        stack.addArrangedSubview(av)
        lottieViews.append(av)
        av.play()
      } else {
        let cfg = AnimationConfig(autoplay: true, loop: true)
        let player = DotLottieAnimation(animationData: jsonList[idx], config: cfg)
        let v: DotLottieAnimationView = player.view()
        v.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
          v.widthAnchor.constraint(equalToConstant: 88),
          v.heightAnchor.constraint(equalToConstant: 88),
        ])
        stack.addArrangedSubview(v)
        dotPlayers.append(player)
        dotHostViews.append(v)
      }
    }
  }
}

final class StressViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
  private var engine = "lottie_ios"
  private var scenario = "S1"
  private var warmupSec = 3
  private var measureSec = 10
  private var lottieEngineName = "automatic"

  private var jsonList: [String] = []
  private var lottieComps: [LottieAnimation] = []
  private var lottieConfig = LottieConfiguration(renderingEngine: .automatic)
  private var activeDotPlayers: [DotLottieAnimation] = []
  private var activeLottieViews: [LottieAnimationView] = []
  private var tableView: UITableView?

  private var displayLink: CADisplayLink?
  private var runLoopObserver: CFRunLoopObserver?
  private var busyStart: CFTimeInterval = 0
  private var tickSeenInCycle = false

  private var measuring = false
  private var finished = false
  private var waitingFirstFrame = false
  private var coldStartNs: UInt64 = 0
  private var loadMs: Double = 0
  private var ttffMs: Double = 0

  private var refreshHz: Double = 60.0
  private var budgetMs: Double = 1000.0 / 60.0

  private var prevLinkTs: CFTimeInterval = 0
  private var intervalMsList: [Double] = []
  private var uiBusyMsList: [Double] = []
  private var overBudgetUi = 0
  private var overBudgetInterval = 0

  private var scrollDir: CGFloat = 1.0
  private var lastScrollTs: CFTimeInterval = 0

  private var sampleStart: MachSnapshot?
  private var samples: [MachSnapshot] = []
  private var sampleTimer: Timer?
  private var measureStartTime: CFTimeInterval = 0
  private var measureEndTime: CFTimeInterval = 0

  private let statusLabel = UILabel()

  private var docsDir: URL {
    FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = UIColor(red: 16.0 / 255.0, green: 18.0 / 255.0, blue: 22.0 / 255.0, alpha: 1.0)
    statusLabel.textColor = .white
    statusLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
    statusLabel.textAlignment = .center
    statusLabel.numberOfLines = 0
    statusLabel.text = "Loading..."
    statusLabel.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(statusLabel)
    NSLayoutConstraint.activate([
      statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      statusLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
      statusLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
      statusLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),
    ])

    let maxFps = UIScreen.main.maximumFramesPerSecond
    refreshHz = maxFps > 0 ? Double(maxFps) : 60.0
    budgetMs = 1000.0 / refreshHz

    installRunLoopObserver()
    installDisplayLink()
    boot()
  }

  deinit {
    cleanup()
  }

  private func cleanup() {
    sampleTimer?.invalidate()
    sampleTimer = nil
    displayLink?.invalidate()
    displayLink = nil
    if let obs = runLoopObserver {
      CFRunLoopRemoveObserver(CFRunLoopGetMain(), obs, .commonModes)
      runLoopObserver = nil
    }
    for v in activeLottieViews { v.stop() }
    activeLottieViews.removeAll()
    for p in activeDotPlayers {
      _ = p.pause()
      _ = p.stop()
    }
    activeDotPlayers.removeAll()
  }

  private func installRunLoopObserver() {
    let activities: CFRunLoopActivity = [.entry, .afterWaiting, .beforeWaiting]
    let observer = CFRunLoopObserverCreateWithHandler(kCFAllocatorDefault, activities.rawValue, true, 0) { [weak self] _, activity in
      guard let self else { return }
      let now = CACurrentMediaTime()
      if activity.contains(.entry) || activity.contains(.afterWaiting) {
        self.busyStart = now
      } else if activity.contains(.beforeWaiting) {
        if self.measuring && !self.finished && self.tickSeenInCycle && self.busyStart > 0 {
          let busyMs = (now - self.busyStart) * 1000.0
          self.uiBusyMsList.append(busyMs)
          if busyMs > self.budgetMs {
            self.overBudgetUi += 1
          }
        }
        self.tickSeenInCycle = false
      }
    }
    if let observer {
      CFRunLoopAddObserver(CFRunLoopGetMain(), observer, .commonModes)
      runLoopObserver = observer
    }
  }

  private func installDisplayLink() {
    let link = CADisplayLink(target: self, selector: #selector(onDisplayLink(_:)))
    let fps = Float(refreshHz)
    link.preferredFrameRateRange = CAFrameRateRange(minimum: fps, maximum: fps, preferred: fps)
    link.add(to: .main, forMode: .common)
    displayLink = link
  }

  @objc private func onDisplayLink(_ link: CADisplayLink) {
    tickSeenInCycle = true
    if waitingFirstFrame {
      waitingFirstFrame = false
      ttffMs = Double(DispatchTime.now().uptimeNanoseconds - coldStartNs) / 1e6
      afterFirstFrame()
    }
    if scenario == "S4", let tv = tableView, !finished, lastScrollTs > 0 || tv.window != nil {
      let now = link.timestamp
      if lastScrollTs > 0 {
        let dt = now - lastScrollTs
        if dt > 0 && dt < 0.2 {
          let maxY = max(0, tv.contentSize.height - tv.bounds.height + tv.adjustedContentInset.bottom)
          if maxY > 0 {
            var next = tv.contentOffset.y + scrollDir * 600.0 * CGFloat(dt)
            if next >= maxY {
              next = maxY
              scrollDir = -1.0
            } else if next <= 0 {
              next = 0
              scrollDir = 1.0
            }
            tv.contentOffset = CGPoint(x: 0, y: next)
          }
        }
      }
      lastScrollTs = now
    }
    if measuring && !finished {
      let ts = link.timestamp
      if prevLinkTs > 0 {
        let dtMs = (ts - prevLinkTs) * 1000.0
        intervalMsList.append(dtMs)
        if dtMs > budgetMs * 1.5 {
          overBudgetInterval += 1
        }
      }
      prevLinkTs = ts
    }
  }

  private func logLine(_ msg: String) {
    fputs("\(msg)\n", stderr)
    fflush(stderr)
    NSLog("%@", msg)
  }

  private func writeError(_ msg: String) {
    let url = docsDir.appendingPathComponent("STRESS_ERROR")
    try? msg.write(to: url, atomically: true, encoding: .utf8)
    statusLabel.text = "ERROR: \(msg)"
    statusLabel.isHidden = false
    logLine("FASTLOTTIE_STRESS_ERROR: \(msg)")
  }

  private func parseManifest(at url: URL) throws -> [FixtureEntry] {
    let text = try String(contentsOf: url, encoding: .utf8)
    var out: [FixtureEntry] = []
    for raw in text.split(whereSeparator: \.isNewline) {
      let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
      if line.isEmpty || line.hasPrefix("#") { continue }
      let cols = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
      if cols.count < 3 { continue }
      let p = cols[2]
      let resolved = p.hasPrefix("/") ? p : docsDir.appendingPathComponent(p).path
      out.append(FixtureEntry(name: cols[0], category: cols[1], jsonPath: resolved))
    }
    return out
  }

  private func boot() {
    let fm = FileManager.default
    let cfgUrl = docsDir.appendingPathComponent("stress_config.json")
    guard let cfgData = try? Data(contentsOf: cfgUrl) else {
      statusLabel.text = "Waiting for stress_config.json"
      return
    }
    guard let cfg = try? JSONDecoder().decode(StressConfig.self, from: cfgData) else {
      writeError("Invalid stress_config.json")
      return
    }
    engine = cfg.engine ?? "lottie_ios"
    scenario = cfg.scenario ?? "S1"
    warmupSec = cfg.warmup_sec ?? 3
    measureSec = cfg.measure_sec ?? 10
    lottieEngineName = cfg.rendering_engine ?? "automatic"
    switch lottieEngineName {
    case "coreAnimation":
      lottieConfig = LottieConfiguration(renderingEngine: .coreAnimation)
    case "mainThread":
      lottieConfig = LottieConfiguration(renderingEngine: .mainThread)
    default:
      lottieConfig = LottieConfiguration(renderingEngine: .automatic)
    }

    for name in ["WARMUP_DONE", "STRESS_DONE", "STRESS_ERROR"] {
      try? fm.removeItem(at: docsDir.appendingPathComponent(name))
    }

    coldStartNs = DispatchTime.now().uptimeNanoseconds
    let manifestUrl = docsDir.appendingPathComponent("corpus/manifest.tsv")
    DispatchQueue.global(qos: .userInitiated).async { [weak self] in
      guard let self else { return }
      do {
        let fixtures = try self.parseManifest(at: manifestUrl)
        let selected: [FixtureEntry]
        if self.scenario == "S2" || self.scenario == "S3" {
          let target = fixtures.first(where: { $0.name == "tg_vicat_1" }) ?? fixtures[0]
          selected = [target]
        } else {
          selected = fixtures
        }

        let n = selected.count
        var jsons = Array(repeating: "", count: n)
        var comps = Array<LottieAnimation?>(repeating: nil, count: n)
        let lock = NSLock()
        var firstErr: Error?

        DispatchQueue.concurrentPerform(iterations: n) { i in
          do {
            let data = try Data(contentsOf: URL(fileURLWithPath: selected[i].jsonPath))
            let str = String(decoding: data, as: UTF8.self)
            var comp: LottieAnimation?
            if self.engine == "lottie_ios" {
              comp = try LottieAnimation.from(data: data)
            }
            lock.lock()
            jsons[i] = str
            comps[i] = comp
            lock.unlock()
          } catch {
            lock.lock()
            if firstErr == nil { firstErr = error }
            lock.unlock()
          }
        }
        if let err = firstErr {
          throw err
        }
        let elapsedMs = Double(DispatchTime.now().uptimeNanoseconds - self.coldStartNs) / 1e6
        let finalComps = comps.compactMap { $0 }
        DispatchQueue.main.async {
          self.loadMs = elapsedMs
          self.jsonList = jsons
          self.lottieComps = finalComps
          self.mountScenario()
        }
      } catch {
        DispatchQueue.main.async {
          self.writeError("\(error)")
        }
      }
    }
  }

  private func makeItemView(index: Int, size: CGFloat) -> UIView {
    if engine == "lottie_ios" {
      let av = LottieAnimationView(animation: lottieComps[index], configuration: lottieConfig)
      av.loopMode = .loop
      av.contentMode = .scaleAspectFit
      av.translatesAutoresizingMaskIntoConstraints = false
      NSLayoutConstraint.activate([
        av.widthAnchor.constraint(equalToConstant: size),
        av.heightAnchor.constraint(equalToConstant: size),
      ])
      activeLottieViews.append(av)
      av.play()
      return av
    } else {
      let cfg = AnimationConfig(autoplay: true, loop: true)
      let player = DotLottieAnimation(animationData: jsonList[index], config: cfg)
      let v: DotLottieAnimationView = player.view()
      v.translatesAutoresizingMaskIntoConstraints = false
      NSLayoutConstraint.activate([
        v.widthAnchor.constraint(equalToConstant: size),
        v.heightAnchor.constraint(equalToConstant: size),
      ])
      activeDotPlayers.append(player)
      return v
    }
  }

  private func mountScenario() {
    statusLabel.isHidden = true
    switch scenario {
    case "S1", "S5":
      let grid = buildGrid(rows: 4, cols: 4, cellSize: 88, gap: 4) { i in
        i < (engine == "lottie_ios" ? lottieComps.count : jsonList.count) ? i : nil
      }
      centerInView(grid)
    case "S2":
      let grid = buildGrid(rows: 6, cols: 4, cellSize: 80, gap: 4) { _ in 0 }
      centerInView(grid)
    case "S3":
      let v = makeItemView(index: 0, size: 380)
      centerInView(v)
    case "S4":
      let tv = UITableView(frame: .zero, style: .plain)
      tv.backgroundColor = .clear
      tv.separatorStyle = .none
      tv.rowHeight = 96
      tv.estimatedRowHeight = 96
      tv.showsVerticalScrollIndicator = false
      tv.dataSource = self
      tv.delegate = self
      tv.register(StickerRowCell.self, forCellReuseIdentifier: StickerRowCell.reuseId)
      tv.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview(tv)
      NSLayoutConstraint.activate([
        tv.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
        tv.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
        tv.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
        tv.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
      ])
      tableView = tv
    default:
      writeError("Unknown scenario \(scenario)")
      return
    }
    view.layoutIfNeeded()
    waitingFirstFrame = true
  }

  private func buildGrid(rows: Int, cols: Int, cellSize: CGFloat, gap: CGFloat, indexFor: (Int) -> Int?) -> UIStackView {
    let vStack = UIStackView()
    vStack.axis = .vertical
    vStack.spacing = gap
    vStack.alignment = .center
    vStack.translatesAutoresizingMaskIntoConstraints = false
    for r in 0..<rows {
      let hStack = UIStackView()
      hStack.axis = .horizontal
      hStack.spacing = gap
      hStack.alignment = .center
      for c in 0..<cols {
        if let idx = indexFor(r * cols + c) {
          hStack.addArrangedSubview(makeItemView(index: idx, size: cellSize))
        }
      }
      vStack.addArrangedSubview(hStack)
    }
    return vStack
  }

  private func centerInView(_ sub: UIView) {
    view.addSubview(sub)
    NSLayoutConstraint.activate([
      sub.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor),
      sub.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
    ])
  }

  private func afterFirstFrame() {
    if scenario == "S5" {
      sampleStart = MachSnapshot.capture()
      measureStartTime = CACurrentMediaTime()
      try? "OK\n".write(to: docsDir.appendingPathComponent("WARMUP_DONE"), atomically: true, encoding: .utf8)
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
        guard let self else { return }
        self.measureEndTime = CACurrentMediaTime()
        self.samples = [MachSnapshot.capture()]
        self.finish()
      }
      return
    }

    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(warmupSec)) { [weak self] in
      guard let self, !self.finished else { return }
      self.intervalMsList.removeAll(keepingCapacity: true)
      self.uiBusyMsList.removeAll(keepingCapacity: true)
      self.overBudgetUi = 0
      self.overBudgetInterval = 0
      self.prevLinkTs = 0
      self.samples.removeAll(keepingCapacity: true)

      let startSnap = MachSnapshot.capture()
      self.sampleStart = startSnap
      self.samples.append(startSnap)
      self.measureStartTime = CACurrentMediaTime()
      self.measuring = true
      try? "OK\n".write(to: self.docsDir.appendingPathComponent("WARMUP_DONE"), atomically: true, encoding: .utf8)

      let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in
        guard let self, self.measuring else { return }
        self.samples.append(MachSnapshot.capture())
      }
      RunLoop.main.add(timer, forMode: .common)
      self.sampleTimer = timer

      DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(self.measureSec)) { [weak self] in
        guard let self, !self.finished else { return }
        self.measuring = false
        self.measureEndTime = CACurrentMediaTime()
        self.sampleTimer?.invalidate()
        self.sampleTimer = nil
        self.samples.append(MachSnapshot.capture())
        self.finish()
      }
    }
  }

  private func pct(_ sorted: [Double], _ p: Double) -> Double {
    guard !sorted.isEmpty else { return 0 }
    let idx = min(sorted.count - 1, max(0, Int((Double(sorted.count - 1) * p).rounded())))
    return sorted[idx]
  }

  private func r3(_ v: Double) -> Double { (v * 1000.0).rounded() / 1000.0 }
  private func r1(_ v: Double) -> Double { (v * 10.0).rounded() / 10.0 }

  private func finish() {
    finished = true
    UIApplication.shared.isIdleTimerDisabled = false

    let uiSorted = uiBusyMsList.sorted()
    let ivSorted = intervalMsList.sorted()
    let nUi = uiSorted.count
    let nIv = ivSorted.count

    let start = sampleStart ?? MachSnapshot.capture()
    let end = samples.last ?? MachSnapshot.capture()
    let wallS = max(0.001, measureEndTime - measureStartTime)
    let dUser = end.cpuUserUs >= start.cpuUserUs ? Double(end.cpuUserUs - start.cpuUserUs) : 0
    let dSys = end.cpuSystemUs >= start.cpuSystemUs ? Double(end.cpuSystemUs - start.cpuSystemUs) : 0
    let cpuPct = 100.0 * ((dUser + dSys) / 1e6) / wallS

    let mib = 1024.0 * 1024.0
    let fpsList = samples.map { Double($0.physFootprintBytes) }.sorted()
    let peakFp = fpsList.last ?? Double(end.physFootprintBytes)
    let medFp = pct(fpsList, 0.50)

    let totalSpanS = intervalMsList.reduce(0.0, +) / 1000.0
    let deliveredFps = (totalSpanS > 0 && nIv > 0) ? Double(nIv) / totalSpanS : 0.0
    let maxGapMs = ivSorted.last ?? 0.0
    let gapPct = nIv > 0 ? 100.0 * Double(overBudgetInterval) / Double(nIv) : 0.0
    let jankUiPct = nUi > 0 ? 100.0 * Double(overBudgetUi) / Double(nUi) : 0.0

    var caCount = 0
    var mtCount = 0
    for av in activeLottieViews {
      if av.currentRenderingEngine == .coreAnimation {
        caCount += 1
      } else if av.currentRenderingEngine == .mainThread {
        mtCount += 1
      }
    }

    let report: [String: Any] = [
      "engine": engine,
      "scenario": scenario,
      "mode": engine == "lottie_ios" ? lottieEngineName : "default",
      "load_ms": r3(loadMs),
      "ttff_ms": r3(ttffMs),
      "refresh_hz": r3(refreshHz),
      "budget_ms": r3(budgetMs),
      "frames": nIv,
      "ui_p50_ms": r3(pct(uiSorted, 0.50)),
      "ui_p95_ms": r3(pct(uiSorted, 0.95)),
      "ui_max_ms": r3(uiSorted.last ?? 0),
      "raster_p50_ms": 0.0,
      "raster_p95_ms": 0.0,
      "raster_max_ms": 0.0,
      "interval_p50_ms": r3(pct(ivSorted, 0.50)),
      "interval_p95_ms": r3(pct(ivSorted, 0.95)),
      "interval_max_ms": r3(maxGapMs),
      "total_p50_ms": r3(pct(uiSorted, 0.50)),
      "total_p95_ms": r3(pct(uiSorted, 0.95)),
      "total_max_ms": r3(uiSorted.last ?? 0),
      "over_budget_ui": overBudgetUi,
      "over_budget_total": overBudgetInterval,
      "jank_pct_ui": r3(jankUiPct),
      "jank_pct_total": r3(gapPct),
      "lottie_core_animation_views": caCount,
      "lottie_main_thread_views": mtCount,
      "os_metrics": [
        "cpu_pct_all_threads": r1(cpuPct),
        "wall_sec": (wallS * 100.0).rounded() / 100.0,
        "phys_footprint_mib": r1(Double(end.physFootprintBytes) / mib),
        "phys_footprint_median_mib": r1(medFp / mib),
        "phys_footprint_peak_mib": r1(peakFp / mib),
        "internal_mib": r1(Double(end.internalBytes) / mib),
        "compressed_mib": r1(Double(end.compressedBytes) / mib),
        "resident_mib": r1(Double(end.residentBytes) / mib),
        "reusable_mib": r1(Double(end.reusableBytes) / mib),
        "refresh_hz": r1(refreshHz),
        "delivered_fps": r1(deliveredFps),
        "present_gaps_gt_1_5x": overBudgetInterval,
        "present_gap_pct": (gapPct * 100.0).rounded() / 100.0,
        "max_gap_ms": (maxGapMs * 100.0).rounded() / 100.0,
        "thermal_state": end.thermalState,
        "low_power_mode": end.lowPowerMode,
        "app_active": end.appActive,
        "scale": end.scale,
      ],
    ]

    if let data = try? JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys]) {
      try? data.write(to: docsDir.appendingPathComponent("stress_result.json"), options: .atomic)
    }
    try? "OK\n".write(to: docsDir.appendingPathComponent("STRESS_DONE"), atomically: true, encoding: .utf8)
    logLine("FASTLOTTIE_STRESS_DONE: \(scenario) (\(engine))")
  }

  // MARK: - UITableViewDataSource

  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    60
  }

  func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: StickerRowCell.reuseId, for: indexPath) as! StickerRowCell
    cell.configure(
      row: indexPath.row,
      engine: engine,
      jsonList: jsonList,
      lottieComps: lottieComps,
      lottieConfig: lottieConfig
    )
    return cell
  }
}
