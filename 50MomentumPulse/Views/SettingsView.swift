//
//  SettingsView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Health Connect")) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(Color.mpEnergy)
                        Text("HealthKit")
                        Spacer()
                        if viewModel.healthKitAuthorized {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Text("Not Connected")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if !viewModel.healthKitAuthorized {
                        Button(action: {
                            viewModel.requestHealthKitAccess()
                        }) {
                            Text("Connect HealthKit")
                                .foregroundColor(Color.mpEnergy)
                        }
                    }
                    
                    HStack {
                        Image(systemName: "calendar")
                            .foregroundColor(Color.mpEnergy)
                        Text("Calendar")
                        Spacer()
                        if viewModel.calendarAuthorized {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        } else {
                            Text("Not Connected")
                                .foregroundColor(.gray)
                        }
                    }
                    
                    if !viewModel.calendarAuthorized {
                        Button(action: {
                            viewModel.requestCalendarAccess()
                        }) {
                            Text("Connect Calendar")
                                .foregroundColor(Color.mpEnergy)
                        }
                    }
                }
                
                Section(header: Text("Goals")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Weekly Workout Goal: \(viewModel.weeklyGoal)")
                            .font(.headline)
                        Stepper("", value: $viewModel.weeklyGoal, in: 1...7)
                            .onChange(of: viewModel.weeklyGoal) { newValue in
                                viewModel.updateWeeklyGoal(newValue)
                            }
                    }
                    .padding(.vertical, 8)
                    
                    Picker("Preferred Workout Time", selection: $viewModel.preferredWorkoutTime) {
                        Text("Morning").tag("Morning")
                        Text("Afternoon").tag("Afternoon")
                        Text("Evening").tag("Evening")
                    }
                    .onChange(of: viewModel.preferredWorkoutTime) { newValue in
                        viewModel.updatePreferredWorkoutTime(newValue)
                    }
                }
                
                Section(header: Text("Notifications")) {
                    Toggle(isOn: $viewModel.notificationsEnabled) {
                        HStack {
                            Image(systemName: "bell.fill")
                                .foregroundColor(Color.mpEnergy)
                            Text("Enable Notifications")
                        }
                    }
                    .onChange(of: viewModel.notificationsEnabled) { _ in
                        viewModel.toggleNotifications()
                    }
                }
                
                Section(header: Text("Support")) {
                    Button(action: {
                        viewModel.rateApp()
                    }) {
                        HStack {
                            Image(systemName: "star.fill")
                                .foregroundColor(Color.mpEnergy)
                            Text("Rate Us")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .foregroundColor(Color.mpDeep)
                }
                
                Section(header: Text("Legal")) {
                    Button(action: {
                        viewModel.openPrivacyPolicy()
                    }) {
                        HStack {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(Color.mpEnergy)
                            Text("Privacy Policy")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .foregroundColor(Color.mpDeep)
                    
                    Button(action: {
                        viewModel.openTermsOfService()
                    }) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundColor(Color.mpEnergy)
                            Text("Terms of Service")
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .foregroundColor(Color.mpDeep)
                }
                
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
