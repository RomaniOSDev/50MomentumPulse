//
//  MomentumPulseWidgets.swift
//  50MomentumPulse Widget Extension
//
//  Created by Роман Главацкий on 12.01.2026.
//
//  IMPORTANT: This file should ONLY be included in the Widget Extension target,
//  NOT in the main app target. When creating Widget Extension in Xcode:
//  1. Create Widget Extension target
//  2. Add this file ONLY to Widget Extension target
//  3. Uncomment @main attribute below
//

import WidgetKit
import SwiftUI

// Uncomment @main when this file is moved to Widget Extension target:
// @main
struct MomentumPulseWidgets: WidgetBundle {
    var body: some Widget {
        EnergyCompassWidget()
        NextBestWindowWidget()
        RecoveryScoreWidget()
    }
}
