import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  private var benchActivity: NSObjectProtocol?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Prevent macOS App Nap / window occlusion VSync throttling during benchmarks.
    benchActivity = ProcessInfo.processInfo.beginActivity(
      options: [.userInitiated, .latencyCritical, .idleDisplaySleepDisabled],
      reason: "FastSVG On-Screen Flutter Benchmark"
    )

    // Deterministic viewport size for reproducible macOS GPU benchmarks.
    let targetSize = NSSize(width: 1024, height: 768)
    let origin = NSPoint(x: 80, y: 80)
    self.setContentSize(targetSize)
    self.setFrameOrigin(origin)
    self.title = "FastSVG On-Screen Benchmark"

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()

    // Ensure window is foregrounded so macOS App Nap does not throttle VSync.
    NSApp.activate(ignoringOtherApps: true)
    self.makeKeyAndOrderFront(nil)
  }
}
