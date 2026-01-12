//
//  NextBestWindowWidget.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import WidgetKit
import SwiftUI

struct NextBestWindowWidget: Widget {
    let kind: String = "NextBestWindowWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NextBestWindowProvider()) { entry in
            NextBestWindowEntryView(entry: entry)
        }
        .configurationDisplayName("Next Best Window")
        .description("See when is the best time for your next workout.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct NextBestWindowProvider: TimelineProvider {
    func placeholder(in context: Context) -> NextBestWindowEntry {
        NextBestWindowEntry(
            date: Date(),
            nextBestWindow: "Today 18:30",
            momentumStreak: 5
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (NextBestWindowEntry) -> Void) {
        let entry = loadEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<NextBestWindowEntry>) -> Void) {
        let entry = loadEntry()
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
        completion(timeline)
    }
    
    private func loadEntry() -> NextBestWindowEntry {
        if let widgetData = WidgetData.load() {
            return NextBestWindowEntry(
                date: widgetData.lastUpdated,
                nextBestWindow: widgetData.nextBestWindow,
                momentumStreak: widgetData.momentumStreak
            )
        }
        
        return NextBestWindowEntry(
            date: Date(),
            nextBestWindow: "No data available",
            momentumStreak: 0
        )
    }
}

struct NextBestWindowEntry: TimelineEntry {
    let date: Date
    let nextBestWindow: String
    let momentumStreak: Int
}

struct NextBestWindowEntryView: View {
    var entry: NextBestWindowProvider.Entry
    
    var body: some View {
        ZStack {
            Color.mpBackground
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "clock.fill")
                        .font(.title2)
                        .foregroundColor(Color.mpEnergy)
                    Text("Next Best Window")
                        .font(.headline)
                        .foregroundColor(Color.mpDeep)
                }
                
                Text(entry.nextBestWindow)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color.mpEnergy)
                
                Divider()
                    .background(Color.mpDeep.opacity(0.3))
                
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(Color.mpEnergy)
                    Text("\(entry.momentumStreak) day streak")
                        .font(.subheadline)
                        .foregroundColor(Color.mpDeep)
                }
            }
            .padding()
        }
    }
}

#if DEBUG
struct NextBestWindowWidget_Previews: PreviewProvider {
    static var previews: some View {
        NextBestWindowEntryView(entry: NextBestWindowEntry(
            date: Date(),
            nextBestWindow: "Today 18:30",
            momentumStreak: 5
        ))
        .previewDisplayName("Next Best Window Widget")
    }
}
#endif
