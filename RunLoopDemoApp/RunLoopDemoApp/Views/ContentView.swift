//
//  ContentView.swift
//  RunLoopDemoApp
//
//  Created by Наталья Мазур on 4.08.25.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject var contentViewModel = ContentViewModel()
    @StateObject var chartViewModel = ChartViewModel()
    @State var isAutorelease: Bool = false
    
    @State var base: Double = 0.0
    @State var delta: Double = 0.0
    @State var phys: Double = 0.0
    
    var body: some View {
        VStack {
            
            ChartView(chartViewModel: chartViewModel)
                .frame(height: 400)
                .padding(.bottom, 50)
            
            Text("Memory usage: \(base) MB")
                .foregroundStyle(.blue)
            Text("Delta usage: \(delta) MB")
                .foregroundStyle(.green)
            Text("Physical usage: \(phys) MB")
                .foregroundStyle(.orange)
            
            HStack {
                Button {
                    chartViewModel.startMonitoring() { base, delta, phys in
                        self.base = base
                        self.delta = delta
                        self.phys = phys
                    }
                } label: {
                    Text("Start")
                }
                .padding()
                .foregroundStyle(.white)
                .background(.blue)
                .cornerRadius(10)
                
                Button {
                    chartViewModel.stopMonitoring()
                } label: {
                    Text("Stop")
                }
                .padding()
                .foregroundStyle(.white)
                .background(.blue)
                .cornerRadius(10)
                
                Button {
                    chartViewModel.reset()
                } label: {
                    Text("Reset")
                }
                .padding()
                .foregroundStyle(.white)
                .background(.blue)
                .cornerRadius(10)
            }
            
            Toggle(isOn: $isAutorelease) {
                Text("Autoreleasepool:")
            }
            .padding(.horizontal, 90)
            
            Button {
                contentViewModel.generateContent(useAutoreleasepool: isAutorelease)
            } label: {
                Text("Generate Images")
            }
            .padding()
            .foregroundStyle(.white)
            .background(.blue)
            .cornerRadius(10)
            
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
