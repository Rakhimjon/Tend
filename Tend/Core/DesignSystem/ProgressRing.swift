//
//  ProgressRing.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Thin circular progress ring shared by Today and Habit Detail.
//

import SwiftUI

struct ProgressRing: View {
    let progress: Double
    var lineWidth: CGFloat = 6
    var tint: Color = .accent

    var body: some View {
        ZStack {
            Circle().stroke(Color.appTrack, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .animation(.smooth, value: progress)
        .accessibilityHidden(true)
    }
}

#Preview {
    ProgressRing(progress: 0.66, lineWidth: 10).frame(width: 80, height: 80)
}
