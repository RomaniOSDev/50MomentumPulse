//
//  SettingsViewModel.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation
import Combine
import HealthKit
import EventKit
import StoreKit
import UIKit

class SettingsViewModel: ObservableObject {
    @Published var healthKitAuthorized: Bool = false
    @Published var calendarAuthorized: Bool = false
    @Published var notificationsEnabled: Bool = true
    @Published var weeklyGoal: Int = 3
    @Published var preferredWorkoutTime: String = "Evening"
    
    private let healthStore = HKHealthStore()
    private let eventStore = EKEventStore()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        checkAuthorizations()
    }
    
    func checkAuthorizations() {
        // Check HealthKit authorization
        if HKHealthStore.isHealthDataAvailable() {
            let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
            let status = healthStore.authorizationStatus(for: sleepType)
            healthKitAuthorized = status == .sharingAuthorized
        }
        
        // Check Calendar authorization
        let status = EKEventStore.authorizationStatus(for: .event)
        calendarAuthorized = status == .authorized
    }
    
    func requestHealthKitAccess() {
        guard HKHealthStore.isHealthDataAvailable() else {
            return
        }
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
            HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!,
            HKObjectType.quantityType(forIdentifier: .heartRate)!
        ]
        
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { [weak self] success, error in
            DispatchQueue.main.async {
                self?.healthKitAuthorized = success
                if let error = error {
                    print("HealthKit authorization error: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func requestCalendarAccess() {
        eventStore.requestAccess(to: .event) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.calendarAuthorized = granted
                if let error = error {
                    print("Calendar authorization error: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func updateWeeklyGoal(_ goal: Int) {
        weeklyGoal = goal
        // Save to UserDefaults
        UserDefaults.standard.set(goal, forKey: "weeklyGoal")
    }
    
    func updatePreferredWorkoutTime(_ time: String) {
        preferredWorkoutTime = time
        // Save to UserDefaults
        UserDefaults.standard.set(time, forKey: "preferredWorkoutTime")
    }
    
    func toggleNotifications() {
        notificationsEnabled.toggle()
        // Save to UserDefaults
        UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled")
    }
    
    func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/a0365cd3-01e3-4fdf-80af-f5a8bb0c4f49") {
            UIApplication.shared.open(url)
        }
    }
    
    func openTermsOfService() {
        if let url = URL(string: "https://www.termsfeed.com/live/973843c0-3ebd-4465-afd0-77e58099a54e") {
            UIApplication.shared.open(url)
        }
    }
}
