//
//  MonthHeader.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Month title with previous / next buttons and a jump back to today.
//

import SwiftUI

struct MonthHeader: View {
    let month: Date
    let isCurrentMonth: Bool
    let onPrevious: () -> Void
    let onNext: () -> Void
    let onToday: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Text(month, format: .dateTime.month(.wide).year())
                .font(.headline)
                .contentTransition(.numericText())
            Spacer()
            if !isCurrentMonth {
                Button("Today", action: onToday)
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, AppSpacing.s8)
            }
            Button("Previous month", systemImage: "chevron.left", action: onPrevious)
                .labelStyle(.iconOnly)
                .frame(width: 44, height: 44)
            Button("Next month", systemImage: "chevron.right", action: onNext)
                .labelStyle(.iconOnly)
                .frame(width: 44, height: 44)
        }
        .font(.body.weight(.semibold))
    }
}
