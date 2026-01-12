//
//  PlannerView.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import SwiftUI

struct PlannerView: View {
    @StateObject private var viewModel = PlannerViewModel()
    @State private var selectedSlot: TimeSlot?
    @State private var showingWorkoutPicker = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Week selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(viewModel.weekDates, id: \.self) { date in
                                DayColumnView(
                                    date: date,
                                    slots: viewModel.getSlotsForDate(date),
                                    onSlotTap: { slot in
                                        selectedSlot = slot
                                        showingWorkoutPicker = true
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top)
                }
            }
            .background(Color.mpBackground)
            .navigationTitle("Pulse Planner")
            .sheet(isPresented: $showingWorkoutPicker) {
                if let slot = selectedSlot {
                    WorkoutPickerSheet(
                        slot: slot,
                        onSelect: { workoutType in
                            viewModel.scheduleWorkout(for: slot, type: workoutType)
                            showingWorkoutPicker = false
                        }
                    )
                }
            }
        }
    }
}

struct DayColumnView: View {
    let date: Date
    let slots: [TimeSlot]
    let onSlotTap: (TimeSlot) -> Void
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(dayName)
                .font(.caption)
                .foregroundColor(Color.mpDeep.opacity(0.7))
            Text(dayNumber)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Color.mpDeep)
            
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(slots) { slot in
                        TimeSlotView(slot: slot, onTap: {
                            onSlotTap(slot)
                        })
                    }
                }
            }
        }
        .frame(width: 80)
    }
}

struct TimeSlotView: View {
    let slot: TimeSlot
    let onTap: () -> Void
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(slot.displayTime)
                    .font(.caption2)
                    .foregroundColor(slot.isOptimal ? .white : Color.mpDeep)
                
                if let workoutType = slot.workoutType {
                    Image(systemName: workoutType.icon)
                        .font(.caption)
                        .foregroundColor(.white)
                }
            }
            .frame(height: 50)
            .frame(maxWidth: .infinity)
            .background(backgroundColor)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: slot.isOptimal ? 2 : 0)
            )
            .scaleEffect(slot.isOptimal ? pulseScale : 1.0)
            .animation(
                slot.isOptimal ? Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true) : .default,
                value: pulseScale
            )
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            if slot.isOptimal {
                pulseScale = 1.05
            }
        }
    }
    
    private var backgroundColor: Color {
        if slot.isBusy {
            return Color.mpDeep.opacity(0.3)
        } else if slot.isOptimal {
            return Color.mpEnergy
        } else if slot.workoutType != nil {
            return Color.mpEnergy.opacity(0.7)
        } else {
            return Color.white
        }
    }
    
    private var borderColor: Color {
        if slot.isOptimal {
            return Color.mpEnergy.opacity(0.8)
        }
        return Color.clear
    }
}

struct WorkoutPickerSheet: View {
    let slot: TimeSlot
    let onSelect: (WorkoutType) -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Schedule Workout")
                    .font(.headline)
                    .foregroundColor(Color.mpDeep)
                
                Text(slot.displayTime)
                    .font(.subheadline)
                    .foregroundColor(Color.mpDeep.opacity(0.7))
                
                VStack(spacing: 16) {
                    ForEach(WorkoutType.allCases, id: \.self) { workoutType in
                        Button(action: {
                            onSelect(workoutType)
                        }) {
                            HStack {
                                Image(systemName: workoutType.icon)
                                    .font(.title2)
                                Text(workoutType.rawValue)
                                    .font(.headline)
                                Spacer()
                            }
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.mpEnergy)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
                
                Spacer()
            }
            .navigationTitle("Select Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    PlannerView()
}
