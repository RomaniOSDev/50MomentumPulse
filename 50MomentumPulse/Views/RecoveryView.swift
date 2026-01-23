//
//  RecoveryView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI

struct RecoveryView: View {
    @StateObject private var viewModel = RecoveryViewModel()
    @State private var showingInputSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Radar Chart
                    RecoveryRadarChart(metrics: viewModel.metrics)
                        .frame(height: 350)
                        .padding()
                    
                    // Metrics List
                    VStack(spacing: 12) {
                        ForEach(viewModel.metrics.indices, id: \.self) { index in
                            RecoveryMetricRow(metric: viewModel.metrics[index])
                        }
                    }
                    .padding(.horizontal)
                    
                    // Input Button
                    Button(action: {
                        showingInputSheet = true
                    }) {
                        HStack {
                            Image(systemName: "pencil.circle.fill")
                            Text("Update Metrics")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.mpEnergy)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .padding(.top)
            }
            .background(Color.mpBackground)
            .navigationTitle("Recovery Radar")
            .sheet(isPresented: $showingInputSheet) {
                FatigueStressInputSheet(viewModel: viewModel)
            }
        }
    }
}

struct RecoveryRadarChart: View {
    let metrics: [RecoveryMetric]
    
    private let centerX: CGFloat = 175
    private let centerY: CGFloat = 175
    private let radius: CGFloat = 120
    
    var body: some View {
        ZStack {
            backgroundCircles
            idealZone
            userDataShape
            metricPointsAndLabels
        }
    }
    
    private var backgroundCircles: some View {
        ForEach(1...5, id: \.self) { level in
            backgroundCircle(level: level)
        }
    }
    
    private func backgroundCircle(level: Int) -> some View {
        let levelRadius = radius * CGFloat(level) / 5
        return Path { path in
            path.addEllipse(in: CGRect(
                x: centerX - levelRadius,
                y: centerY - levelRadius,
                width: levelRadius * 2,
                height: levelRadius * 2
            ))
        }
        .stroke(Color.mpDeep.opacity(0.1), lineWidth: 1)
    }
    
    private var idealZone: some View {
        ZStack {
            IdealZoneShape()
                .fill(Color.mpEnergy.opacity(0.2))
            IdealZoneShape()
                .stroke(Color.mpEnergy.opacity(0.4), lineWidth: 2)
        }
    }
    
    private var userDataShape: some View {
        ZStack {
            UserDataShape(metrics: metrics)
                .fill(Color.mpDeep.opacity(0.1))
            UserDataShape(metrics: metrics)
                .stroke(Color.mpDeep, lineWidth: 2)
        }
    }
    
    private var metricPointsAndLabels: some View {
        ForEach(metrics.indices, id: \.self) { index in
            MetricPointLabel(
                metric: metrics[index],
                index: index,
                totalCount: metrics.count,
                centerX: centerX,
                centerY: centerY,
                radius: radius
            )
        }
    }
}

struct MetricPointLabel: View {
    let metric: RecoveryMetric
    let index: Int
    let totalCount: Int
    let centerX: CGFloat
    let centerY: CGFloat
    let radius: CGFloat
    
    private var angle: Double {
        Double(index) * 2 * .pi / Double(totalCount) - .pi / 2
    }
    
    private var metricRadius: CGFloat {
        radius * metric.value
    }
    
    private var pointX: CGFloat {
        centerX + CGFloat(cos(angle)) * metricRadius
    }
    
    private var pointY: CGFloat {
        centerY + CGFloat(sin(angle)) * metricRadius
    }
    
    private var labelRadius: CGFloat {
        radius + 30
    }
    
    private var labelX: CGFloat {
        centerX + CGFloat(cos(angle)) * labelRadius
    }
    
    private var labelY: CGFloat {
        centerY + CGFloat(sin(angle)) * labelRadius
    }
    
    var body: some View {
        Group {
            // Point
            Circle()
                .fill(Color.mpDeep)
                .frame(width: 8, height: 8)
                .position(x: pointX, y: pointY)
            
            // Label
            VStack(spacing: 2) {
                Image(systemName: metric.icon)
                    .font(.caption)
                Text(metric.name)
                    .font(.caption2)
            }
            .foregroundColor(Color.mpDeep)
            .position(x: labelX, y: labelY)
        }
    }
}

struct IdealZoneShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius: CGFloat = 80
        let sides = 5
        
        var path = Path()
        
        for i in 0..<sides {
            let angle = Double(i) * 2 * .pi / Double(sides) - .pi / 2
            let x = center.x + CGFloat(cos(angle)) * radius
            let y = center.y + CGFloat(sin(angle)) * radius
            
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        
        return path
    }
}

struct UserDataShape: Shape {
    let metrics: [RecoveryMetric]
    
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let maxRadius: CGFloat = 120
        
        var path = Path()
        
        for (index, metric) in metrics.enumerated() {
            let angle = Double(index) * 2 * .pi / Double(metrics.count) - .pi / 2
            let radius = maxRadius * CGFloat(metric.value)
            let x = center.x + CGFloat(cos(angle)) * radius
            let y = center.y + CGFloat(sin(angle)) * radius
            
            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        
        return path
    }
}

struct RecoveryMetricRow: View {
    let metric: RecoveryMetric
    
    var body: some View {
        HStack {
            Image(systemName: metric.icon)
                .font(.title3)
                .foregroundColor(Color.mpEnergy)
                .frame(width: 30)
            
            Text(metric.name)
                .font(.subheadline)
                .foregroundColor(Color.mpDeep)
            
            Spacer()
            
            ProgressView(value: metric.value)
                .tint(Color.mpEnergy)
                .frame(width: 100)
            
            Text("\(Int(metric.value * 100))%")
                .font(.caption)
                .foregroundColor(Color.mpDeep.opacity(0.7))
                .frame(width: 40, alignment: .trailing)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.mpDeep.opacity(0.2), lineWidth: 1)
        )
    }
}

struct FatigueStressInputSheet: View {
    @ObservedObject var viewModel: RecoveryViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var sleepValue: Double = 0.7
    @State private var hrvValue: Double = 0.6
    @State private var fatigueValue: Double = 0.4
    @State private var stressValue: Double = 0.3
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Sleep Quality")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sleep: \(Int(sleepValue * 100))%")
                            .font(.headline)
                        Slider(value: $sleepValue, in: 0...1, step: 0.01)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("HRV (Heart Rate Variability)")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("HRV: \(Int(hrvValue * 100))%")
                            .font(.headline)
                        Slider(value: $hrvValue, in: 0...1, step: 0.01)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Fatigue Level")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fatigue: \(Int(fatigueValue * 100))%")
                            .font(.headline)
                        Slider(value: $fatigueValue, in: 0...1, step: 0.01)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Stress Level")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Stress: \(Int(stressValue * 100))%")
                            .font(.headline)
                        Slider(value: $stressValue, in: 0...1, step: 0.01)
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Update Metrics")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                // Load current values
                if let sleepIndex = viewModel.metrics.firstIndex(where: { $0.name == "Sleep" }) {
                    sleepValue = viewModel.metrics[sleepIndex].value
                }
                if let hrvIndex = viewModel.metrics.firstIndex(where: { $0.name == "HRV" }) {
                    hrvValue = viewModel.metrics[hrvIndex].value
                }
                if let fatigueIndex = viewModel.metrics.firstIndex(where: { $0.name == "Fatigue" }) {
                    fatigueValue = viewModel.metrics[fatigueIndex].value
                }
                if let stressIndex = viewModel.metrics.firstIndex(where: { $0.name == "Stress" }) {
                    stressValue = viewModel.metrics[stressIndex].value
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        viewModel.updateSleep(sleepValue)
                        viewModel.updateHRV(hrvValue)
                        viewModel.updateFatigue(fatigueValue)
                        viewModel.updateStress(stressValue)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    RecoveryView()
}
