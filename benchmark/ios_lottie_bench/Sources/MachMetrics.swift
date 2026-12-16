import Darwin
import Foundation
import UIKit

struct MachSnapshot {
  let physFootprintBytes: UInt64
  let internalBytes: UInt64
  let compressedBytes: UInt64
  let residentBytes: UInt64
  let reusableBytes: UInt64
  let cpuUserUs: UInt64
  let cpuSystemUs: UInt64
  let thermalState: Int
  let lowPowerMode: Bool
  let appActive: Bool
  let refreshHz: Int
  let scale: Double

  static func capture() -> MachSnapshot {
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
    return MachSnapshot(
      physFootprintBytes: vmKr == KERN_SUCCESS ? vmInfo.phys_footprint : 0,
      internalBytes: vmKr == KERN_SUCCESS ? vmInfo.internal : 0,
      compressedBytes: vmKr == KERN_SUCCESS ? vmInfo.compressed : 0,
      residentBytes: vmKr == KERN_SUCCESS ? vmInfo.resident_size : 0,
      reusableBytes: vmKr == KERN_SUCCESS ? vmInfo.reusable : 0,
      cpuUserUs: userUs,
      cpuSystemUs: sysUs,
      thermalState: pi.thermalState.rawValue,
      lowPowerMode: pi.isLowPowerModeEnabled,
      appActive: UIApplication.shared.applicationState == .active,
      refreshHz: screen.maximumFramesPerSecond,
      scale: Double(screen.scale)
    )
  }
}
