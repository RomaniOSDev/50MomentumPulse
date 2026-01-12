//
//  HistoryViewModel.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation
import Combine

class HistoryViewModel: ObservableObject {
    @Published var workoutHistory: [WorkoutRecord] = []
    @Published var dailyMetrics: [DailyMetrics] = []
    @Published var statistics: WorkoutStatistics?
    @Published var selectedTimeRange: TimeRange = .week
    @Published var isLoading: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let workoutHistoryKey = "WorkoutHistory"
    private let dailyMetricsKey = "DailyMetrics"
    private var cancellables = Set<AnyCancellable>()
    
    enum TimeRange: String, CaseIterable {
        case week = "Week"
        case month = "Month"
        case threeMonths = "3 Months"
        case year = "Year"
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .threeMonths: return 90
            case .year: return 365
            }
        }
    }
    
    init() {
        loadData()
        calculateStatistics()
    }
    
    func loadData() {
        loadWorkoutHistory()
        loadDailyMetrics()
    }
    
    private func loadWorkoutHistory() {
        if let data = userDefaults.data(forKey: workoutHistoryKey),
           let decoded = try? JSONDecoder().decode([WorkoutRecord].self, from: data) {
            workoutHistory = decoded.sorted { $0.date > $1.date }
        }
    }
    
    private func loadDailyMetrics() {
        if let data = userDefaults.data(forKey: dailyMetricsKey),
           let decoded = try? JSONDecoder().decode([DailyMetrics].self, from: data) {
            dailyMetrics = decoded.sorted { $0.date > $1.date }
        }
    }
    
    func saveWorkout(_ workout: WorkoutRecord) {
        workoutHistory.append(workout)
        saveWorkoutHistory()
        calculateStatistics()
    }
    
    func saveDailyMetrics(_ metrics: DailyMetrics) {
        // Remove existing metrics for the same date
        dailyMetrics.removeAll { Calendar.current.isDate($0.date, inSameDayAs: metrics.date) }
        dailyMetrics.append(metrics)
        saveDailyMetrics()
    }
    
    private func saveWorkoutHistory() {
        if let encoded = try? JSONEncoder().encode(workoutHistory) {
            userDefaults.set(encoded, forKey: workoutHistoryKey)
        }
    }
    
    private func saveDailyMetrics() {
        if let encoded = try? JSONEncoder().encode(dailyMetrics) {
            userDefaults.set(encoded, forKey: dailyMetricsKey)
        }
    }
    
    func calculateStatistics() {
        let filteredWorkouts = filteredWorkouts()
        
        guard !filteredWorkouts.isEmpty else {
            statistics = WorkoutStatistics(
                totalWorkouts: 0,
                averageEnergyScore: 0,
                averageRecoveryScore: 0,
                workoutsByType: [:],
                longestStreak: 0,
                weeklyAverage: 0
            )
            return
        }
        
        let totalWorkouts = filteredWorkouts.count
        let averageEnergyScore = filteredWorkouts.map { $0.energyScore }.reduce(0, +) / Double(totalWorkouts)
        let averageRecoveryScore = filteredWorkouts.map { $0.recoveryScore }.reduce(0, +) / Double(totalWorkouts)
        
        var workoutsByType: [String: Int] = [:]
        for workout in filteredWorkouts {
            workoutsByType[workout.workoutType, default: 0] += 1
        }
        
        let longestStreak = calculateLongestStreak()
        let weeklyAverage = calculateWeeklyAverage()
        
        statistics = WorkoutStatistics(
            totalWorkouts: totalWorkouts,
            averageEnergyScore: averageEnergyScore,
            averageRecoveryScore: averageRecoveryScore,
            workoutsByType: workoutsByType,
            longestStreak: longestStreak,
            weeklyAverage: weeklyAverage
        )
    }
    
    func filteredWorkouts() -> [WorkoutRecord] {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -selectedTimeRange.days, to: Date()) ?? Date()
        return workoutHistory.filter { $0.date >= cutoffDate }
    }
    
    func filteredDailyMetrics() -> [DailyMetrics] {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -selectedTimeRange.days, to: Date()) ?? Date()
        return dailyMetrics.filter { $0.date >= cutoffDate }.sorted { $0.date < $1.date }
    }
    
    private func calculateLongestStreak() -> Int {
        guard !workoutHistory.isEmpty else { return 0 }
        
        let sortedWorkouts = workoutHistory.sorted { $0.date < $1.date }
        var longestStreak = 1
        var currentStreak = 1
        
        for i in 1..<sortedWorkouts.count {
            let daysBetween = Calendar.current.dateComponents([.day], from: sortedWorkouts[i-1].date, to: sortedWorkouts[i].date).day ?? 0
            if daysBetween <= 1 {
                currentStreak += 1
                longestStreak = max(longestStreak, currentStreak)
            } else {
                currentStreak = 1
            }
        }
        
        return longestStreak
    }
    
    private func calculateWeeklyAverage() -> Double {
        let last7Days = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        let recentWorkouts = workoutHistory.filter { $0.date >= last7Days }
        return Double(recentWorkouts.count)
    }
    
    func workoutsByType() -> [(String, Int)] {
        guard let stats = statistics else { return [] }
        return stats.workoutsByType.sorted { $0.value > $1.value }
    }
}
