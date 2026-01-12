//
//  DashboardViewModel.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation
import Combine

enum EnergyZone {
    case goTime
    case steady
    case recover
    
    var color: String {
        switch self {
        case .goTime: return "#4A91D6"
        case .steady: return "#7A9BC6"
        case .recover: return "#B0C4DE"
        }
    }
    
    var recommendation: String {
        switch self {
        case .goTime: return "Perfect for strength training"
        case .steady: return "Good for moderate activity"
        case .recover: return "Rest recommended"
        }
    }
}

class DashboardViewModel: ObservableObject {
    @Published var energyScore: Double = 0.0 // 0-100
    @Published var recoveryScore: Double = 0.0 // 0-100
    @Published var nextBestWindow: String = "Today 18:30"
    @Published var momentumStreak: Int = 5
    @Published var recommendation: String = "Perfect for strength training"
    @Published var energyZone: EnergyZone = .steady
    
    // Input data
    @Published var sleepHours: Double = 7.5
    @Published var hrvValue: Double = 50.0
    @Published var activityLevel: Double = 50.0
    @Published var generalCondition: String = "Good"
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupBindings()
        calculateEnergyScore()
    }
    
    private func setupBindings() {
        Publishers.CombineLatest3($sleepHours, $hrvValue, $activityLevel)
            .sink { [weak self] _, _, _ in
                self?.calculateEnergyScore()
            }
            .store(in: &cancellables)
    }
    
    func calculateEnergyScore() {
        // Algorithm: sleep × 0.4 + HRV × 0.3 + activity × 0.3
        let normalizedSleep = min(sleepHours / 8.0, 1.0) * 100
        let normalizedHRV = min(hrvValue / 60.0, 1.0) * 100
        let normalizedActivity = activityLevel
        
        energyScore = (normalizedSleep * 0.4) + (normalizedHRV * 0.3) + (normalizedActivity * 0.3)
        
        // Determine energy zone
        if energyScore >= 70 {
            energyZone = .goTime
        } else if energyScore >= 40 {
            energyZone = .steady
        } else {
            energyZone = .recover
        }
        
        recommendation = energyZone.recommendation
        
        // Calculate recovery score (similar logic)
        recoveryScore = energyScore
        
        // Calculate next best window (simplified)
        let calendar = Calendar.current
        let now = Date()
        if let eveningTime = calendar.date(bySettingHour: 18, minute: 30, second: 0, of: now) {
            if eveningTime > now {
                let formatter = DateFormatter()
                formatter.timeStyle = .short
                nextBestWindow = "Today \(formatter.string(from: eveningTime))"
            } else {
                nextBestWindow = "Tomorrow 18:30"
            }
        }
    }
    
    func updateSleepHours(_ hours: Double) {
        sleepHours = hours
    }
    
    func updateHRV(_ value: Double) {
        hrvValue = value
    }
    
    func updateActivityLevel(_ level: Double) {
        activityLevel = level
    }
    
    func updateGeneralCondition(_ condition: String) {
        generalCondition = condition
        // Adjust activity level based on condition
        switch condition.lowercased() {
        case "excellent":
            activityLevel = 80
        case "good":
            activityLevel = 60
        case "fair":
            activityLevel = 40
        case "poor":
            activityLevel = 20
        default:
            activityLevel = 50
        }
        
        // Save daily metrics
        saveDailyMetrics()
    }
    
    func saveDailyMetrics() {
        let historyViewModel = HistoryViewModel()
        let metrics = DailyMetrics(
            date: Date(),
            energyScore: energyScore,
            recoveryScore: recoveryScore,
            sleepHours: sleepHours,
            hrvValue: hrvValue
        )
        historyViewModel.saveDailyMetrics(metrics)
        
        // Save widget data
        let widgetData = WidgetData(
            energyScore: energyScore,
            recoveryScore: recoveryScore,
            nextBestWindow: nextBestWindow,
            momentumStreak: momentumStreak,
            recommendation: recommendation,
            lastUpdated: Date()
        )
        WidgetData.save(widgetData)
    }
}
