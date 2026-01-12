//
//  PlannerViewModel.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import Foundation
import Combine
import EventKit

struct TimeSlot: Identifiable {
    let id = UUID()
    let date: Date
    let hour: Int
    let isOptimal: Bool
    let isBusy: Bool
    var workoutType: WorkoutType?
    
    var displayTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

class PlannerViewModel: ObservableObject {
    @Published var timeSlots: [TimeSlot] = []
    @Published var selectedDate: Date = Date()
    @Published var weekDates: [Date] = []
    
    private let eventStore = EKEventStore()
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupWeekDates()
        requestCalendarAccess()
    }
    
    private func setupWeekDates() {
        let calendar = Calendar.current
        let today = Date()
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today))!
        
        weekDates = (0..<7).compactMap { dayOffset in
            calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek)
        }
    }
    
    func requestCalendarAccess() {
        eventStore.requestAccess(to: .event) { [weak self] granted, error in
            if granted {
                DispatchQueue.main.async {
                    self?.loadTimeSlots()
                }
            }
        }
    }
    
    func loadTimeSlots() {
        let calendar = Calendar.current
        var slots: [TimeSlot] = []
        
        // Generate slots for the week (6 AM to 10 PM, hourly)
        for date in weekDates {
            for hour in 6..<22 {
                if let slotDate = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date) {
                    let isBusy = isTimeSlotBusy(date: slotDate)
                    let isOptimal = calculateOptimalSlot(date: slotDate, isBusy: isBusy)
                    
                    slots.append(TimeSlot(
                        date: slotDate,
                        hour: hour,
                        isOptimal: isOptimal,
                        isBusy: isBusy,
                        workoutType: nil
                    ))
                }
            }
        }
        
        timeSlots = slots
    }
    
    private func isTimeSlotBusy(date: Date) -> Bool {
        let endDate = Calendar.current.date(byAdding: .hour, value: 1, to: date) ?? date
        let predicate = eventStore.predicateForEvents(
            withStart: date,
            end: endDate,
            calendars: nil
        )
        let events = eventStore.events(matching: predicate)
        return !events.isEmpty
    }
    
    private func calculateOptimalSlot(date: Date, isBusy: Bool) -> Bool {
        // Algorithm: exclude busy slots, morning after short sleep, time after heavy workout
        if isBusy { return false }
        
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        
        // Exclude early morning (before 7 AM)
        if hour < 7 { return false }
        
        // Optimal windows: 7-9 AM, 12-14 PM, 18-20 PM
        let optimalHours = [7, 8, 9, 12, 13, 14, 18, 19, 20]
        return optimalHours.contains(hour)
    }
    
    func scheduleWorkout(for slot: TimeSlot, type: WorkoutType) {
        if let index = timeSlots.firstIndex(where: { $0.id == slot.id }) {
            timeSlots[index].workoutType = type
            
            // Save to history
            let historyViewModel = HistoryViewModel()
            let workout = WorkoutRecord(
                date: slot.date,
                workoutType: type.rawValue,
                energyScore: 70.0, // Default, should be fetched from DashboardViewModel
                recoveryScore: 70.0
            )
            historyViewModel.saveWorkout(workout)
        }
    }
    
    func getSlotsForDate(_ date: Date) -> [TimeSlot] {
        let calendar = Calendar.current
        return timeSlots.filter { slot in
            calendar.isDate(slot.date, inSameDayAs: date)
        }
    }
}
