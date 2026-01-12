//
//  RecoveryViewModel.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation
import Combine
import HealthKit

struct RecoveryMetric {
    let name: String
    var value: Double // 0.0 to 1.0
    let icon: String
}

class RecoveryViewModel: ObservableObject {
    @Published var metrics: [RecoveryMetric] = []
    @Published var isLoading: Bool = false
    
    private let healthStore = HKHealthStore()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupMetrics()
        requestHealthKitAccess()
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
    
    func requestHealthKitAccess() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
            HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { [weak self] success, error in
            if success {
                DispatchQueue.main.async {
                    self?.loadHealthData()
                }
            }
        }
    }
    
    private func loadHealthData() {
        isLoading = true
        
        // Load sleep data
        loadSleepData()
        
        // Load HRV data
        loadHRVData()
        
        // Simulate loading delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
        }
    }
    
    private func loadSleepData() {
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(
            sampleType: sleepType,
            predicate: nil,
            limit: 1,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] query, samples, error in
            guard let samples = samples as? [HKCategorySample],
                  let lastSample = samples.first else {
                return
            }
            
            let duration = lastSample.endDate.timeIntervalSince(lastSample.startDate)
            let hours = duration / 3600.0
            let normalizedValue = min(hours / 8.0, 1.0)
            
            DispatchQueue.main.async {
                if let index = self?.metrics.firstIndex(where: { $0.name == "Sleep" }) {
                    self?.metrics[index].value = normalizedValue
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    private func loadHRVData() {
        guard let hrvType = HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN) else {
            return
        }
        
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let query = HKSampleQuery(
            sampleType: hrvType,
            predicate: nil,
            limit: 1,
            sortDescriptors: [sortDescriptor]
        ) { [weak self] query, samples, error in
            guard let samples = samples as? [HKQuantitySample],
                  let lastSample = samples.first else {
                return
            }
            
            let hrvValue = lastSample.quantity.doubleValue(for: HKUnit.secondUnit(with: .milli))
            let normalizedValue = min(hrvValue / 60.0, 1.0)
            
            DispatchQueue.main.async {
                if let index = self?.metrics.firstIndex(where: { $0.name == "HRV" }) {
                    self?.metrics[index].value = normalizedValue
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    func updateFatigue(_ value: Double) {
        if let index = metrics.firstIndex(where: { $0.name == "Fatigue" }) {
            metrics[index].value = value
        }
    }
    
    func updateStress(_ value: Double) {
        if let index = metrics.firstIndex(where: { $0.name == "Stress" }) {
            metrics[index].value = value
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
