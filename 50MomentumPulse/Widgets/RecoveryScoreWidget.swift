//
//  RecoveryScoreWidget.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import WidgetKit
import SwiftUI

struct RecoveryScoreWidget: Widget {
    let kind: String = "RecoveryScoreWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RecoveryScoreProvider()) { entry in
            RecoveryScoreEntryView(entry: entry)
        }
        .configurationDisplayName("Recovery Score")
        .description("Track your recovery score and readiness.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct RecoveryScoreProvider: TimelineProvider {
    func placeholder(in context: Context) -> RecoveryScoreEntry {
        RecoveryScoreEntry(
            date: Date(),
            recoveryScore: 75
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (RecoveryScoreEntry) -> Void) {
        let entry = loadEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<RecoveryScoreEntry>) -> Void) {
        let entry = loadEntry()
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
        completion(timeline)
    }
    
    private func loadEntry() -> RecoveryScoreEntry {
        if let widgetData = WidgetData.load() {
            return RecoveryScoreEntry(
                date: widgetData.lastUpdated,
                recoveryScore: widgetData.recoveryScore
            )
        }
        
        return RecoveryScoreEntry(
            date: Date(),
            recoveryScore: 0
        )
    }
}

struct RecoveryScoreEntry: TimelineEntry {
    let date: Date
    let recoveryScore: Double
}

struct RecoveryScoreEntryView: View {
    var entry: RecoveryScoreProvider.Entry
    
    private var recoveryStatus: String {
        if entry.recoveryScore >= 70 {
            return "Ready"
        } else if entry.recoveryScore >= 40 {
            return "Moderate"
        } else {
            return "Rest"
        }
    }
    
    private var statusColor: Color {
        if entry.recoveryScore >= 70 {
            return Color.mpEnergy
        } else if entry.recoveryScore >= 40 {
            return Color.orange
        } else {
            return Color.mpDeep.opacity(0.6)
        }
    }
    
    var body: some View {
        ZStack {
            Color.mpBackground
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.title2)
                        .foregroundColor(Color.mpEnergy)
                    Text("Recovery Score")
                        .font(.headline)
                        .foregroundColor(Color.mpDeep)
                }
                
                ZStack {
                    Circle()
                        .stroke(Color.mpDeep.opacity(0.2), lineWidth: 10)
                        .frame(width: 100, height: 100)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(entry.recoveryScore / 100))
                        .stroke(
                            statusColor,
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text("\(Int(entry.recoveryScore))%")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(Color.mpDeep)
                        Text(recoveryStatus)
                            .font(.caption)
                            .foregroundColor(statusColor)
                    }
                }
            }
            .padding()
        }
    }
}

#if DEBUG
struct RecoveryScoreWidget_Previews: PreviewProvider {
    static var previews: some View {
        RecoveryScoreEntryView(entry: RecoveryScoreEntry(
            date: Date(),
            recoveryScore: 75
        ))
        .previewDisplayName("Recovery Score Widget")
    }
}
#endif
