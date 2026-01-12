//
//  HistoryView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI
#if canImport(Charts)
import Charts
#endif

struct HistoryView: View {
    @StateObject private var viewModel = HistoryViewModel()
    @StateObject private var dashboardViewModel = DashboardViewModel()
    @State private var showingAddWorkoutSheet = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Time Range Picker
                    Picker("Time Range", selection: $viewModel.selectedTimeRange) {
                        ForEach(HistoryViewModel.TimeRange.allCases, id: \.self) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .onChange(of: viewModel.selectedTimeRange) { _ in
                        viewModel.calculateStatistics()
                    }
                    
                    // Statistics Cards
                    if let stats = viewModel.statistics {
                        StatisticsCardsView(statistics: stats)
                            .padding(.horizontal)
                    }
                    
                    // Energy Trend Chart
                    EnergyTrendChart(metrics: viewModel.filteredDailyMetrics())
                        .frame(height: 200)
                        .padding(.horizontal)
                    
                    // Recovery Trend Chart
                    RecoveryTrendChart(metrics: viewModel.filteredDailyMetrics())
                        .frame(height: 200)
                        .padding(.horizontal)
                    
                    // Workouts by Type Chart
                    WorkoutsByTypeChart(workoutsByType: viewModel.workoutsByType())
                        .frame(height: 200)
                        .padding(.horizontal)
                    
                    // Recent Workouts List
                    RecentWorkoutsList(workouts: Array(viewModel.filteredWorkouts().prefix(10)))
                        .padding(.horizontal)
                    
                    // Add Workout Button
                    Button(action: {
                        showingAddWorkoutSheet = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Workout")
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
            .navigationTitle("History & Analytics")
            .onAppear {
                viewModel.loadData()
                viewModel.calculateStatistics()
                dashboardViewModel.calculateEnergyScore()
            }
            .sheet(isPresented: $showingAddWorkoutSheet) {
                AddWorkoutSheet(
                    viewModel: viewModel,
                    dashboardViewModel: dashboardViewModel
                )
            }
        }
    }
}

struct StatisticsCardsView: View {
    let statistics: WorkoutStatistics
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                StatCard(
                    title: "Total Workouts",
                    value: "\(statistics.totalWorkouts)",
                    icon: "figure.run",
                    color: Color.mpEnergy
                )
                
                StatCard(
                    title: "Avg Energy",
                    value: "\(Int(statistics.averageEnergyScore))",
                    icon: "bolt.fill",
                    color: Color.mpEnergy
                )
            }
            
            HStack(spacing: 12) {
                StatCard(
                    title: "Longest Streak",
                    value: "\(statistics.longestStreak) days",
                    icon: "flame.fill",
                    color: Color.mpEnergy
                )
                
                StatCard(
                    title: "Weekly Avg",
                    value: String(format: "%.1f", statistics.weeklyAverage),
                    icon: "calendar",
                    color: Color.mpEnergy
                )
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.mpDeep)
            
            Text(title)
                .font(.caption)
                .foregroundColor(Color.mpDeep.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.mpDeep.opacity(0.2), lineWidth: 1)
        )
    }
}

struct EnergyTrendChart: View {
    let metrics: [DailyMetrics]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Energy Score Trend")
                .font(.headline)
                .foregroundColor(Color.mpDeep)
                .padding(.horizontal)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(metrics) { metric in
                        LineMark(
                            x: .value("Date", metric.date, unit: .day),
                            y: .value("Energy", metric.energyScore)
                        )
                        .foregroundStyle(Color.mpEnergy)
                        .interpolationMethod(.catmullRom)
                        
                        AreaMark(
                            x: .value("Date", metric.date, unit: .day),
                            y: .value("Energy", metric.energyScore)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.mpEnergy.opacity(0.3), Color.mpEnergy.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartYScale(domain: 0...100)
                .frame(height: 150)
                .padding()
            } else {
                // Fallback for iOS 15
                Text("Charts available in iOS 16+")
                    .foregroundColor(Color.mpDeep.opacity(0.5))
                    .frame(maxWidth: .infinity, minHeight: 150)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.mpDeep.opacity(0.2), lineWidth: 1)
        )
    }
}

struct RecoveryTrendChart: View {
    let metrics: [DailyMetrics]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recovery Score Trend")
                .font(.headline)
                .foregroundColor(Color.mpDeep)
                .padding(.horizontal)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(metrics) { metric in
                        LineMark(
                            x: .value("Date", metric.date, unit: .day),
                            y: .value("Recovery", metric.recoveryScore)
                        )
                        .foregroundStyle(Color.mpEnergy)
                        .interpolationMethod(.catmullRom)
                        
                        AreaMark(
                            x: .value("Date", metric.date, unit: .day),
                            y: .value("Recovery", metric.recoveryScore)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.mpEnergy.opacity(0.3), Color.mpEnergy.opacity(0.0)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartYScale(domain: 0...100)
                .frame(height: 150)
                .padding()
            } else {
                Text("Charts available in iOS 16+")
                    .foregroundColor(Color.mpDeep.opacity(0.5))
                    .frame(maxWidth: .infinity, minHeight: 150)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.mpDeep.opacity(0.2), lineWidth: 1)
        )
    }
}

struct WorkoutsByTypeChart: View {
    let workoutsByType: [(String, Int)]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Workouts by Type")
                .font(.headline)
                .foregroundColor(Color.mpDeep)
                .padding(.horizontal)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(workoutsByType, id: \.0) { type, count in
                        BarMark(
                            x: .value("Type", type),
                            y: .value("Count", count)
                        )
                        .foregroundStyle(Color.mpEnergy)
                    }
                }
                .frame(height: 150)
                .padding()
            } else {
                VStack(spacing: 8) {
                    ForEach(workoutsByType, id: \.0) { type, count in
                        HStack {
                            Text(type)
                                .foregroundColor(Color.mpDeep)
                            Spacer()
                            Text("\(count)")
                                .fontWeight(.semibold)
                                .foregroundColor(Color.mpEnergy)
                        }
                        .padding(.horizontal)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 150)
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.mpDeep.opacity(0.2), lineWidth: 1)
        )
    }
}

struct RecentWorkoutsList: View {
    let workouts: [WorkoutRecord]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Workouts")
                .font(.headline)
                .foregroundColor(Color.mpDeep)
            
            if workouts.isEmpty {
                Text("No workouts recorded yet")
                    .foregroundColor(Color.mpDeep.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(workouts) { workout in
                    WorkoutRow(workout: workout)
                }
            }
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

struct WorkoutRow: View {
    let workout: WorkoutRecord
    
    private var workoutIcon: String {
        switch workout.workoutType {
        case "Run": return "figure.run"
        case "Yoga": return "figure.yoga"
        case "Strength": return "dumbbell.fill"
        default: return "figure.run"
        }
    }
    
    var body: some View {
        HStack {
            Image(systemName: workoutIcon)
                .font(.title3)
                .foregroundColor(Color.mpEnergy)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(workout.workoutType)
                    .font(.headline)
                    .foregroundColor(Color.mpDeep)
                
                Text(workout.date, style: .date)
                    .font(.caption)
                    .foregroundColor(Color.mpDeep.opacity(0.7))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(workout.energyScore))")
                    .font(.headline)
                    .foregroundColor(Color.mpEnergy)
                Text("Energy")
                    .font(.caption2)
                    .foregroundColor(Color.mpDeep.opacity(0.7))
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddWorkoutSheet: View {
    @ObservedObject var viewModel: HistoryViewModel
    @ObservedObject var dashboardViewModel: DashboardViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedWorkoutType: WorkoutType = .run
    @State private var workoutDate: Date = Date()
    @State private var duration: Double = 30.0
    @State private var useCurrentScores: Bool = true
    @State private var customEnergyScore: Double = 70.0
    @State private var customRecoveryScore: Double = 70.0
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Workout Details")) {
                    Picker("Workout Type", selection: $selectedWorkoutType) {
                        ForEach(WorkoutType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                    
                    DatePicker("Date & Time", selection: $workoutDate, displayedComponents: [.date, .hourAndMinute])
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Duration: \(Int(duration)) minutes")
                            .font(.headline)
                        Slider(value: $duration, in: 5...180, step: 5)
                    }
                    .padding(.vertical, 8)
                }
                
                Section(header: Text("Scores")) {
                    Toggle("Use Current Scores", isOn: $useCurrentScores)
                    
                    if !useCurrentScores {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Energy Score: \(Int(customEnergyScore))")
                                .font(.headline)
                            Slider(value: $customEnergyScore, in: 0...100, step: 1)
                        }
                        .padding(.vertical, 8)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recovery Score: \(Int(customRecoveryScore))")
                                .font(.headline)
                            Slider(value: $customRecoveryScore, in: 0...100, step: 1)
                        }
                        .padding(.vertical, 8)
                    } else {
                        HStack {
                            Text("Energy Score")
                            Spacer()
                            Text("\(Int(dashboardViewModel.energyScore))")
                                .foregroundColor(Color.mpEnergy)
                                .fontWeight(.semibold)
                        }
                        
                        HStack {
                            Text("Recovery Score")
                            Spacer()
                            Text("\(Int(dashboardViewModel.recoveryScore))")
                                .foregroundColor(Color.mpEnergy)
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .navigationTitle("Add Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveWorkout()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveWorkout() {
        let energyScore = useCurrentScores ? dashboardViewModel.energyScore : customEnergyScore
        let recoveryScore = useCurrentScores ? dashboardViewModel.recoveryScore : customRecoveryScore
        
        let workout = WorkoutRecord(
            date: workoutDate,
            workoutType: selectedWorkoutType.rawValue,
            energyScore: energyScore,
            recoveryScore: recoveryScore,
            duration: duration * 60 // Convert minutes to seconds
        )
        
        viewModel.saveWorkout(workout)
    }
}

#Preview {
    HistoryView()
}
