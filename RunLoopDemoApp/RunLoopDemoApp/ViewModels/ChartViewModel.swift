//
//  ChartViewModel.swift
//  RunLoopDemoApp
//
//  Created by Наталья Мазур on 4.08.25.
//

import Foundation
import MachO
import Darwin

struct MemoryData: Identifiable {
    var id = UUID()
    var time: TimeInterval
    var memoryMB: Double
    var memoryType: String

}

class ChartViewModel: ObservableObject {
    
    @Published var data: [MemoryData] = []
    typealias os_proc_mem_usage_func = @convention(c) () -> UInt64
    
    private var timer: Timer?
    private var startTime: TimeInterval = Date().timeIntervalSince1970
    private var baselineMemory: Double = 0.0

    
    func startMonitoring(interval: TimeInterval = 0.3, memoryHandler: @escaping (Double, Double, Double) -> ()) {
        stopMonitoring()
        startTime = Date().timeIntervalSince1970
        baselineMemory = Double(self.memoryFootprint()) / 1_048_576
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { _ in
            let currentTime = Date().timeIntervalSince1970 - self.startTime
            let currentMemory = Double(self.memoryFootprint()) / 1_048_576
            let deltaMemory = currentMemory - self.baselineMemory
            let physMemory = Double(self.physicalFootprint()) / 1_048_576
            
            
            memoryHandler(currentMemory, deltaMemory, physMemory)
            
            DispatchQueue.main.async {
                self.data.append(MemoryData(time: currentTime, memoryMB: currentMemory, memoryType: "Base memory"))
                self.data.append(MemoryData(time: currentTime, memoryMB: deltaMemory, memoryType: "Delta memory"))
                self.data.append(MemoryData(time: currentTime, memoryMB: physMemory, memoryType: "Physical memory"))
            }
        }
    }
    
    func memoryFootprint() -> UInt64 {
        var info = mach_task_basic_info()
        var size = mach_msg_type_number_t(MemoryLayout.size(ofValue: info)) / 4

        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(size)) {
                task_info(mach_task_self_,
                          task_flavor_t(MACH_TASK_BASIC_INFO),
                          $0,
                          &size)
            }
        }

        return (kerr == KERN_SUCCESS) ? info.resident_size : 0
    }
    
    func physicalFootprint() -> UInt64 {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.stride) / 4

        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }

        if result == KERN_SUCCESS {
            return info.phys_footprint
        } else {
            return 0
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    func reset() {
        data.removeAll()
        stopMonitoring()
    }

}
