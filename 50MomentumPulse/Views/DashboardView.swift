//
//  DashboardView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @State private var showingInputSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Energy Compass
                    EnergyCompassView(
                        energyScore: viewModel.energyScore,
                        zone: viewModel.energyZone,
                        recommendation: viewModel.recommendation
                    )
                    .padding(.top, 20)
                    
                    // Metric Cards
                    VStack(spacing: 16) {
                        MetricCard(
                            title: "Recovery Score",
                            value: "\(Int(viewModel.recoveryScore))%",
                            icon: "heart.fill"
                        )
                        
                        MetricCard(
                            title: "Next Best Window",
                            value: viewModel.nextBestWindow,
                            icon: "clock.fill"
                        )
                        
                        MetricCard(
                            title: "Momentum Streak",
                            value: "\(viewModel.momentumStreak) days",
                            icon: "flame.fill"
                        )
                    }
                    .padding(.horizontal)
                    
                    // Input Section
                    Button(action: {
                        showingInputSheet = true
                    }) {
                        HStack {
                            Image(systemName: "pencil.circle.fill")
                            Text("Update Sleep & Condition")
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
            }
            .background(Color.mpBackground)
            .navigationTitle("Pulse Dashboard")
            .sheet(isPresented: $showingInputSheet) {
                InputDataSheet(viewModel: viewModel)
            }
        }
    }
}

struct EnergyCompassView: View {
    let energyScore: Double
    let zone: EnergyZone
    let recommendation: String
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.mpDeep.opacity(0.2), lineWidth: 20)
                    .frame(width: 200, height: 200)
                
                // Zone indicator
                Circle()
                    .trim(from: 0, to: CGFloat(energyScore / 100))
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: zone.color),
                                Color(hex: zone.color).opacity(0.6)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: energyScore)
                
                // Center content
                VStack(spacing: 4) {
                    Text("\(Int(energyScore))")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(Color.mpDeep)
                    Text("Energy")
                        .font(.caption)
                        .foregroundColor(Color.mpDeep.opacity(0.7))
                }
            }
            
            Text(recommendation)
                .font(.headline)
                .foregroundColor(Color.mpDeep)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color.mpEnergy)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(Color.mpDeep.opacity(0.7))
                Text(value)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color.mpDeep)
            }
            
            Spacer()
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

struct InputDataSheet: View {
    @ObservedObject var viewModel: DashboardViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var sleepHours: Double = 7.5
    @State private var hrvValue: Double = 50.0
    @State private var selectedCondition: String = "Good"
    
    let conditions = ["Excellent", "Good", "Fair", "Poor"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Sleep Data")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sleep Hours: \(sleepHours, specifier: "%.1f")")
                            .font(.headline)
                        Slider(value: $sleepHours, in: 4...12, step: 0.5)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("HRV Value")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("HRV: \(Int(hrvValue))")
                            .font(.headline)
                        Slider(value: $hrvValue, in: 20...100, step: 1)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("General Condition")) {
                    Picker("Condition", selection: $selectedCondition) {
                        ForEach(conditions, id: \.self) { condition in
                            Text(condition).tag(condition)
                        }
                    }
                }
            }
            .navigationTitle("Update Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        viewModel.updateSleepHours(sleepHours)
                        viewModel.updateHRV(hrvValue)
                        viewModel.updateGeneralCondition(selectedCondition)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    DashboardView()
}
