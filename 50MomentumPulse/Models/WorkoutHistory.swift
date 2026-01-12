//
//  WorkoutHistory.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation

enum WorkoutType: String, CaseIterable, Codable {
    case run = "Run"
    case yoga = "Yoga"
    case strength = "Strength"
    
    var icon: String {
        switch self {
        case .run: return "figure.run"
        case .yoga: return "figure.yoga"
        case .strength: return "dumbbell.fill"
        }
    }
}

struct WorkoutRecord: Identifiable, Codable {
    let id: UUID
    let date: Date
    let workoutType: String
    let energyScore: Double
    let recoveryScore: Double
    let duration: TimeInterval? // in minutes
    
    init(id: UUID = UUID(), date: Date, workoutType: String, energyScore: Double, recoveryScore: Double, duration: TimeInterval? = nil) {
        self.id = id
        self.date = date
        self.workoutType = workoutType
        self.energyScore = energyScore
        self.recoveryScore = recoveryScore
        self.duration = duration
    }
}

struct DailyMetrics: Identifiable, Codable {
    let id: UUID
    let date: Date
    let energyScore: Double
    let recoveryScore: Double
    let sleepHours: Double
    let hrvValue: Double
    
    init(id: UUID = UUID(), date: Date, energyScore: Double, recoveryScore: Double, sleepHours: Double, hrvValue: Double) {
        self.id = id
        self.date = date
        self.energyScore = energyScore
        self.recoveryScore = recoveryScore
        self.sleepHours = sleepHours
        self.hrvValue = hrvValue
    }
}

struct WorkoutStatistics {
    let totalWorkouts: Int
    let averageEnergyScore: Double
    let averageRecoveryScore: Double
    let workoutsByType: [String: Int]
    let longestStreak: Int
    let weeklyAverage: Double
}
