//
//  WidgetData.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation

struct WidgetData: Codable {
    let energyScore: Double
    let recoveryScore: Double
    let nextBestWindow: String
    let momentumStreak: Int
    let recommendation: String
    let lastUpdated: Date
    
    static func save(_ data: WidgetData) {
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults(suiteName: "group.com.momentumpulse.shared")?.set(encoded, forKey: "WidgetData")
        }
    }
    
    static func load() -> WidgetData? {
        guard let data = UserDefaults(suiteName: "group.com.momentumpulse.shared")?.data(forKey: "WidgetData"),
              let decoded = try? JSONDecoder().decode(WidgetData.self, from: data) else {
            return nil
        }
        return decoded
    }
}
