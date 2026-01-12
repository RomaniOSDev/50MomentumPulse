//
//  OnboardingView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color.mpBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page Content
                TabView(selection: $currentPage) {
                    OnboardingPage(
                        image: "gauge.high",
                        title: "Track Your Energy",
                        description: "Monitor your energy levels and find the perfect time for workouts based on your body's natural rhythms.",
                        color: Color.mpEnergy
                    )
                    .tag(0)
                    
                    OnboardingPage(
                        image: "calendar.badge.clock",
                        title: "Smart Planning",
                        description: "Plan your workouts at optimal times. Our algorithm analyzes your schedule and energy patterns to suggest the best windows.",
                        color: Color.mpEnergy
                    )
                    .tag(1)
                    
                    OnboardingPage(
                        image: "waveform.path.ecg",
                        title: "Recovery Insights",
                        description: "Understand your recovery status with detailed analytics. Train smarter, not harder, and prevent burnout.",
                        color: Color.mpEnergy
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Bottom Section
                VStack(spacing: 20) {
                    // Page Indicator
                    HStack(spacing: 8) {
                        ForEach(0..<3) { index in
                            Circle()
                                .fill(index == currentPage ? Color.mpEnergy : Color.mpDeep.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .animation(.easeInOut, value: currentPage)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Buttons
                    if currentPage < 2 {
                        Button(action: {
                            withAnimation {
                                currentPage += 1
                            }
                        }) {
                            Text("Next")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.mpEnergy)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    } else {
                        Button(action: {
                            UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                            isPresented = false
                        }) {
                            Text("Get Started")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.mpEnergy)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                    
                    if currentPage > 0 {
                        Button(action: {
                            UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
                            isPresented = false
                        }) {
                            Text("Skip")
                                .font(.subheadline)
                                .foregroundColor(Color.mpDeep.opacity(0.7))
                        }
                        .padding(.bottom, 10)
                    }
                }
                .padding(.bottom, 40)
            }
        }
    }
}

struct OnboardingPage: View {
    let image: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Image
            Image(systemName: image)
                .font(.system(size: 100))
                .foregroundColor(color)
                .padding(.bottom, 20)
            
            // Title
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color.mpDeep)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Description
            Text(description)
                .font(.body)
                .foregroundColor(Color.mpDeep.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(4)
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(isPresented: .constant(true))
}
