//
//  ChartView.swift
//  RunLoopDemoApp
//
//  Created by Наталья Мазур on 4.08.25.
//

import SwiftUI
import Charts

struct ChartView: View {
    
    @ObservedObject var chartViewModel: ChartViewModel
    
    var body: some View {
        Chart(chartViewModel.data, id: \.time) {
            LineMark(
                x: .value("Time", $0.time),
                y: .value("Memory usage", $0.memoryMB)
            )
            .foregroundStyle(by: .value("Memory type", $0.memoryType))
        }
    }
}
