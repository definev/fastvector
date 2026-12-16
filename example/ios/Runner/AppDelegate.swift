import Darwin
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "fastlottie/ios_metrics",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "documentsDir":
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        result(url.path)
      case "keepAwake":
        let enabled = (call.arguments as? Bool) ?? false
        UIApplication.shared.isIdleTimerDisabled = enabled
        result(nil)
      case "sampleMetrics":
        result(Self.sampleMachMetrics())
      case "notifyDone":
        if let msg = call.arguments as? String {
          fputs("\(msg)\n", stderr)
          fflush(stderr)
          NSLog("%@", msg)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func sampleMachMetrics() -> [String: Any] {
    var vmInfo = task_vm_info_data_t()
    var vmCount = mach_msg_type_number_t(
      MemoryLayout<task_vm_info_data_t>.stride / MemoryLayout<integer_t>.stride
    )
    let vmKr = withUnsafeMutablePointer(to: &vmInfo) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(vmCount)) {
        task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &vmCount)
      }
    }

    var basicInfo = mach_task_basic_info()
    var basicCount = mach_msg_type_number_t(
      MemoryLayout<mach_task_basic_info>.stride / MemoryLayout<natural_t>.stride
    )
    let basicKr = withUnsafeMutablePointer(to: &basicInfo) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(basicCount)) {
        task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &basicCount)
      }
    }

    var threadTimes = task_thread_times_info()
    var ttCount = mach_msg_type_number_t(
      MemoryLayout<task_thread_times_info>.stride / MemoryLayout<natural_t>.stride
    )
    let ttKr = withUnsafeMutablePointer(to: &threadTimes) {
      $0.withMemoryRebound(to: integer_t.self, capacity: Int(ttCount)) {
        task_info(mach_task_self_, task_flavor_t(TASK_THREAD_TIMES_INFO), $0, &ttCount)
      }
    }

    var userUs: UInt64 = 0
    var sysUs: UInt64 = 0
    if basicKr == KERN_SUCCESS {
      userUs &+= UInt64(basicInfo.user_time.seconds) * 1_000_000 &+ UInt64(basicInfo.user_time.microseconds)
      sysUs &+= UInt64(basicInfo.system_time.seconds) * 1_000_000 &+ UInt64(basicInfo.system_time.microseconds)
    }
    if ttKr == KERN_SUCCESS {
      userUs &+= UInt64(threadTimes.user_time.seconds) * 1_000_000 &+ UInt64(threadTimes.user_time.microseconds)
      sysUs &+= UInt64(threadTimes.system_time.seconds) * 1_000_000 &+ UInt64(threadTimes.system_time.microseconds)
    }

    let screen = UIScreen.main
    let pi = ProcessInfo.processInfo
    return [
      "phys_footprint_bytes": vmKr == KERN_SUCCESS ? vmInfo.phys_footprint : 0,
      "internal_bytes": vmKr == KERN_SUCCESS ? vmInfo.internal : 0,
      "compressed_bytes": vmKr == KERN_SUCCESS ? vmInfo.compressed : 0,
      "resident_bytes": vmKr == KERN_SUCCESS ? vmInfo.resident_size : 0,
      "reusable_bytes": vmKr == KERN_SUCCESS ? vmInfo.reusable : 0,
      "cpu_user_us": userUs,
      "cpu_system_us": sysUs,
      "thermal_state": pi.thermalState.rawValue,
      "low_power_mode": pi.isLowPowerModeEnabled,
      "app_active": UIApplication.shared.applicationState == .active,
      "refresh_hz": screen.maximumFramesPerSecond,
      "scale": screen.scale,
    ]
  }
}
