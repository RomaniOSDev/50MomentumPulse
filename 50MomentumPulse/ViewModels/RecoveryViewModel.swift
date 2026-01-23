//
//  RecoveryViewModel.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation
import Combine

struct RecoveryMetric {
    let name: String
    var value: Double // 0.0 to 1.0
    let icon: String
}

class RecoveryViewModel: ObservableObject {
    @Published var metrics: [RecoveryMetric] = []
    @Published var isLoading: Bool = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupMetrics()
        loadSavedMetrics()
    }
    
    private func setupMetrics() {
        metrics = [
            RecoveryMetric(name: "Sleep", value: 0.7, icon: "bed.double.fill"),
            RecoveryMetric(name: "HRV", value: 0.6, icon: "heart.fill"),
            RecoveryMetric(name: "Fatigue", value: 0.4, icon: "battery.25"),
            RecoveryMetric(name: "Stress", value: 0.3, icon: "waveform.path.ecg"),
            RecoveryMetric(name: "Readiness", value: 0.65, icon: "checkmark.circle.fill")
        ]
    }
    
    private func loadSavedMetrics() {
        // Load saved metrics from UserDefaults if available
        if let sleepValue = UserDefaults.standard.object(forKey: "recovery_sleep") as? Double,
           let index = metrics.firstIndex(where: { $0.name == "Sleep" }) {
            metrics[index].value = sleepValue
        }
        
        if let hrvValue = UserDefaults.standard.object(forKey: "recovery_hrv") as? Double,
           let index = metrics.firstIndex(where: { $0.name == "HRV" }) {
            metrics[index].value = hrvValue
        }
        
        updateReadiness()
    }
    
    func saveMetrics() {
        // Save metrics to UserDefaults
        if let sleepIndex = metrics.firstIndex(where: { $0.name == "Sleep" }) {
            UserDefaults.standard.set(metrics[sleepIndex].value, forKey: "recovery_sleep")
        }
        
        if let hrvIndex = metrics.firstIndex(where: { $0.name == "HRV" }) {
            UserDefaults.standard.set(metrics[hrvIndex].value, forKey: "recovery_hrv")
        }
    }
    
    func updateSleep(_ value: Double) {
        if let index = metrics.firstIndex(where: { $0.name == "Sleep" }) {
            metrics[index].value = value
            saveMetrics()
            updateReadiness()
        }
    }
    
    func updateHRV(_ value: Double) {
        if let index = metrics.firstIndex(where: { $0.name == "HRV" }) {
            metrics[index].value = value
            saveMetrics()
            updateReadiness()
        }
    }
    
    func updateFatigue(_ value: Double) {
        if let index = metrics.firstIndex(where: { $0.name == "Fatigue" }) {
            metrics[index].value = value
            updateReadiness()
        }
    }
    
    func updateStress(_ value: Double) {
        if let index = metrics.firstIndex(where: { $0.name == "Stress" }) {
            metrics[index].value = value
            updateReadiness()
        }
    }
    
    func updateReadiness() {
        // Calculate readiness as average of other metrics
        let sleep = metrics.first(where: { $0.name == "Sleep" })?.value ?? 0.5
        let hrv = metrics.first(where: { $0.name == "HRV" })?.value ?? 0.5
        let fatigue = metrics.first(where: { $0.name == "Fatigue" })?.value ?? 0.5
        let stress = metrics.first(where: { $0.name == "Stress" })?.value ?? 0.5
        
        // Invert fatigue and stress (lower is better)
        let adjustedFatigue = 1.0 - fatigue
        let adjustedStress = 1.0 - stress
        
        let readiness = (sleep + hrv + adjustedFatigue + adjustedStress) / 4.0
        
        if let index = metrics.firstIndex(where: { $0.name == "Readiness" }) {
            metrics[index].value = readiness
        }
    }
}
