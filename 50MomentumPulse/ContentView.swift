//
//  ContentView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI

struct ContentView: View {
    @State private var showOnboarding = !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    
    var body: some View {
        ZStack {
            if showOnboarding {
                OnboardingView(isPresented: $showOnboarding)
            } else {
                TabView {
                    DashboardView()
                        .tabItem {
                            Label("Dashboard", systemImage: "gauge")
                        }
                    
                    PlannerView()
                        .tabItem {
                            Label("Planner", systemImage: "calendar")
                        }
                    
                    RecoveryView()
                        .tabItem {
                            Label("Recovery", systemImage: "waveform.path.ecg")
                        }
                    
                    HistoryView()
                        .tabItem {
                            Label("History", systemImage: "chart.line.uptrend.xyaxis")
                        }
                    
                    SettingsView()
                        .tabItem {
                            Label("Settings", systemImage: "gearshape")
                        }
                }
                .accentColor(Color.mpEnergy)
            }
        }
        .onChange(of: showOnboarding) { newValue in
            if !newValue {
                UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
            }
        }
    }
}

#Preview {
    ContentView()
}
