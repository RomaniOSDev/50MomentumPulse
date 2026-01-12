//
//  EnergyCompassWidget.swift
//  50MomentumPulse
//
//  Created by Роман Главацкий on 12.01.2026.
//

import WidgetKit
import SwiftUI

struct EnergyCompassWidget: Widget {
    let kind: String = "EnergyCompassWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EnergyCompassProvider()) { entry in
            EnergyCompassEntryView(entry: entry)
        }
        .configurationDisplayName("Energy Compass")
        .description("View your current energy score and recommendation.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct EnergyCompassProvider: TimelineProvider {
    func placeholder(in context: Context) -> EnergyCompassEntry {
        EnergyCompassEntry(
            date: Date(),
            energyScore: 75,
            recommendation: "Perfect for strength training"
        )
    }
    
    func getSnapshot(in context: Context, completion: @escaping (EnergyCompassEntry) -> Void) {
        let entry = loadEntry()
        completion(entry)
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<EnergyCompassEntry>) -> Void) {
        let entry = loadEntry()
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600)))
        completion(timeline)
    }
    
    private func loadEntry() -> EnergyCompassEntry {
        if let widgetData = WidgetData.load() {
            return EnergyCompassEntry(
                date: widgetData.lastUpdated,
                energyScore: widgetData.energyScore,
                recommendation: widgetData.recommendation
            )
        }
        
        return EnergyCompassEntry(
            date: Date(),
            energyScore: 0,
            recommendation: "No data available"
        )
    }
}

struct EnergyCompassEntry: TimelineEntry {
    let date: Date
    let energyScore: Double
    let recommendation: String
}

struct EnergyCompassEntryView: View {
    var entry: EnergyCompassProvider.Entry
    
    var body: some View {
        ZStack {
            Color.mpBackground
            
            VStack(spacing: 8) {
                // Energy Score Circle
                ZStack {
                    Circle()
                        .stroke(Color.mpDeep.opacity(0.2), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(entry.energyScore / 100))
                        .stroke(
                            LinearGradient(
                                colors: [Color.mpEnergy, Color.mpEnergy.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 2) {
                        Text("\(Int(entry.energyScore))")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color.mpDeep)
                        Text("Energy")
                            .font(.caption2)
                            .foregroundColor(Color.mpDeep.opacity(0.7))
                    }
                }
                
                // Recommendation
                Text(entry.recommendation)
                    .font(.caption)
                    .foregroundColor(Color.mpDeep)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.horizontal, 4)
            }
            .padding()
        }
    }
}

#if DEBUG
struct EnergyCompassWidget_Previews: PreviewProvider {
    static var previews: some View {
        EnergyCompassEntryView(entry: EnergyCompassEntry(
            date: Date(),
            energyScore: 75,
            recommendation: "Perfect for strength training"
        ))
        .previewDisplayName("Energy Compass Widget")
    }
}
#endif
