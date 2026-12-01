//
//  CalendarView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Month view of every habit. Pick a day to log it or mark it a rest day.
//

import SwiftUI

struct CalendarView: View {
    @State private var viewModel: CalendarViewModel

    init(viewModel: CalendarViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s16) {
                VStack(spacing: AppSpacing.s8) {
                    MonthHeader(
                        month: viewModel.month,
                        isCurrentMonth: viewModel.isCurrentMonth,
                        onPrevious: viewModel.didTapPreviousMonth,
                        onNext: viewModel.didTapNextMonth,
                        onToday: viewModel.didTapToday
                    )
                    MonthGrid(month: viewModel.month) { day in dayCell(day) }
                }
                .padding(AppSpacing.s16)
                .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))

                dayCard
            }
            .padding(.horizontal, AppSpacing.s16)
            .padding(.bottom, AppSpacing.s32)
        }
        .hardTopScrollEdge()
        .background(Color.appBackground)
        .navigationTitle("Calendar")
        .onAppear { viewModel.load() }
        .onChange(of: viewModel.revision) { viewModel.load() }
    }

    private func dayCell(_ day: Date) -> some View {
        let isSelected = day == viewModel.selectedDay
        let isFuture = day > viewModel.today
        let isRest = viewModel.restDays.contains(day)
        return Button { viewModel.didSelect(day) } label: {
            ZStack {
                Text(day, format: .dateTime.day())
                    .font(.subheadline.weight(isSelected ? .bold : .regular))
                    .monospacedDigit()
                    .frame(width: 36, height: 36)
                    .background(isSelected ? Color.accent.opacity(0.12) : .clear, in: .circle)
                    .foregroundStyle(isFuture ? .secondary : .primary)
                    .overlay {
                        if isFuture {
                            Circle().stroke(Color.appTrack, style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
                        } else if let progress = viewModel.progress[day] {
                            ProgressRing(progress: progress, lineWidth: 2.5)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if isRest {
                            Image(systemName: "moon.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(Color.accent)
                                .offset(x: 4, y: -4)
                                .accessibilityHidden(true)
                        }
                    }
                    .overlay {
                        if day == viewModel.today, !isSelected {
                            Circle().stroke(Color.accent, lineWidth: 1).padding(-3)
                        }
                    }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(day, format: .dateTime.weekday(.wide).day().month()))
        .accessibilityValue(isRest ? Text("Rest day") : isFuture ? Text("Upcoming") : viewModel.progress[day].map { Text($0, format: .percent.precision(.fractionLength(0))) } ?? Text("Nothing planned"))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var dayCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            HStack {
                Text(viewModel.selectedDay, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(.headline)
                Spacer()
                if !viewModel.canCheckIn {
                    Text("Planned")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, AppSpacing.s8)
                        .padding(.vertical, AppSpacing.s4)
                        .background(Color.appTrack, in: .capsule)
                } else if !viewModel.rows.isEmpty {
                    Text("\(viewModel.doneCount)/\(viewModel.rows.count)")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }

            Toggle(isOn: Binding(get: { viewModel.isRestDay }, set: { _ in viewModel.didToggleRest() })) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rest day")
                    Text(viewModel.canCheckIn
                         ? "Illness, travel, a day off. Rest days never count as misses."
                         : "Plan a day off ahead, like a trip. It won't count as a miss.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            if viewModel.rows.isEmpty {
                Text("No habits planned for this day.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            ForEach(viewModel.rows) { row in
                let tint = row.habit.color.color
                HStack(spacing: AppSpacing.s12) {
                    Button { viewModel.didTapHabit(row.habit) } label: {
                        HStack(spacing: AppSpacing.s12) {
                            Image(systemName: row.habit.symbol)
                                .foregroundStyle(tint)
                                .frame(width: 32, height: 32)
                                .background(tint.opacity(0.12), in: .circle)
                            Text(row.habit.name)
                            Spacer(minLength: 0)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    Button { viewModel.didToggle(row) } label: {
                        Image(systemName: row.isDone ? "checkmark.circle.fill" : viewModel.canCheckIn ? "circle" : "circle.dashed")
                            .font(.system(size: 26, weight: .light))
                            .foregroundStyle(row.isDone ? AnyShapeStyle(tint) : AnyShapeStyle(.tertiary))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .disabled(!viewModel.canCheckIn)
                    .sensoryFeedback(.success, trigger: row.isDone) { _, isDone in isDone }
                    .accessibilityLabel(Text(row.habit.name))
                    .accessibilityValue(row.isDone ? Text("Done") : Text("Not done"))
                }
            }
        }
        .padding(AppSpacing.s16)
        .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))
    }
}

#Preview {
    let container = AppContainer(inMemory: true)
    NavigationStack {
        container.makeCalendarView(router: AppRouter())
    }
}
