//
//  TendLogo.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  The app-icon glyph (almost-closed ring + check) drawn in SwiftUI so it can animate.
//

import SwiftUI

struct TendLogo: View {
    /// How much of the ring is drawn, 0…1. The icon stops at 0.82: a habit nearly automatic.
    var ring: Double = 0.82
    /// How much of the check is drawn, 0…1.
    var check: Double = 1
    var color: Color = .white

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            // Geometry from scripts/make_icon.swift (1024 pt canvas, ring radius 300, stroke 76).
            let line = side * 76 / 600
            ZStack {
                Circle()
                    .stroke(color.opacity(0.22), lineWidth: line)
                Circle()
                    .trim(from: 0, to: ring)
                    .stroke(color, style: StrokeStyle(lineWidth: line, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                CheckShape()
                    .trim(from: 0, to: check)
                    .stroke(color, style: StrokeStyle(lineWidth: side * 70 / 600, lineCap: .round, lineJoin: .round))
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Check mark in the ring's own 600×600 box (icon points minus the 212 pt margin, y flipped).
nonisolated private struct CheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ x: Double, _ y: Double) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * (x - 212) / 600, y: rect.minY + rect.height * (1024 - y - 212) / 600)
        }
        var path = Path()
        path.move(to: point(392, 520))
        path.addLine(to: point(478, 432))
        path.addLine(to: point(640, 600))
        return path
    }
}

#Preview {
    TendLogo()
        .frame(width: 160)
        .padding(40)
        .background(Color.splashBackground)
}
