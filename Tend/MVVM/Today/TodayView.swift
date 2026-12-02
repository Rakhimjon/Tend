//
//  TodayView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Home: swipeable week strip, any-day calendar jump, colour-filled habit cards.
//

import SwiftUI

struct TodayView: View {
    @State private var viewModel: TodayViewModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: TodayViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s20) {
                weekStrip
                if viewModel.hasHabits {
                    header
                    habitList
                } else {
                    emptyState
                }
            }
            .padding(.horizontal, AppSpacing.s16)
            .padding(.bottom, AppSpacing.s32)
        }
        .hardTopScrollEdge()
        .background(Color.appBackground)
        .navigationTitle(viewModel.isToday ? Text("Today") : Text(viewModel.selectedDay, format: .dateTime.weekday(.wide).day().month()))
        .toolbar {
            ToolbarItemGroup(placement: .topBarLeading) {
                Button("Go to day", systemImage: "calendar") { viewModel.didTapCalendar() }
                if !viewModel.isToday {
                    Button("Today") { viewModel.didTapToday() }
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("New habit", systemImage: "plus") { viewModel.didTapAdd() }
            }
        }
        .sheet(isPresented: $viewModel.isPickingDate) { datePicker }
        .onAppear { viewModel.load() }
        .onChange(of: viewModel.revision) { viewModel.load() }
        .onChange(of: scenePhase) { if scenePhase == .active { viewModel.load() } }
    }

    // MARK: - Week strip

    private var weekStrip: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.week) { day in
                let isSelected = day.date == viewModel.selectedDay
                let isToday = day.date == viewModel.today
                Button { viewModel.didSelect(day) } label: {
                    VStack(spacing: AppSpacing.s8) {
                        Text(day.date, format: .dateTime.weekday(.abbreviated))
                            .font(.caption)
                            .foregroundStyle(isToday ? AnyShapeStyle(Color.accent) : AnyShapeStyle(.secondary))
                        Text(day.date, format: .dateTime.day())
                            .font(.subheadline.weight(isSelected ? .bold : .regular))
                            .monospacedDigit()
                            .frame(width: 38, height: 38)
                            .overlay {
                                if let progress = day.progress {
                                    ProgressRing(progress: progress, lineWidth: 2.5)
                                } else {
                                    Circle().stroke(Color.appTrack.opacity(0.5), lineWidth: 1)
                                }
                            }
                    }
                    .padding(.vertical, AppSpacing.s8)
                    .frame(maxWidth: .infinity)
                    .background(isSelected ? Color.accent.opacity(0.1) : .clear, in: .capsule)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide).day().month()))
                .accessibilityValue(day.progress.map { Text($0, format: .percent.precision(.fractionLength(0))) } ?? Text("Nothing planned"))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: 24).onEnded { value in
                guard abs(value.translation.width) > abs(value.translation.height) else { return }
                withAnimation(reduceMotion ? nil : .snappy) {
                    viewModel.didSwipeWeek(by: value.translation.width < 0 ? 1 : -1)
                }
            }
        )
        .accessibilityAction(named: Text("Earlier days")) { viewModel.didSwipeWeek(by: -1) }
        .accessibilityAction(named: Text("Later days")) { viewModel.didSwipeWeek(by: 1) }
    }

    private var datePicker: some View {
        NavigationStack {
            DatePicker(
                "Day",
                selection: Binding(get: { viewModel.selectedDay }, set: { viewModel.didPick($0) }),
                in: ...Date.now,
                displayedComponents: .date
            )
            .datePickerStyle(.graphical)
            .padding(.horizontal, AppSpacing.s16)
            .navigationTitle("Go to day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { viewModel.isPickingDate = false }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: AppSpacing.s16) {
            VStack(alignment: .leading, spacing: AppSpacing.s4) {
                Group {
                    if viewModel.scheduled.isEmpty {
                        Text("Free day")
                    } else {
                        Text("\(viewModel.doneCount) of \(viewModel.scheduled.count) done")
                    }
                }
                .font(.title3.weight(.semibold))
                Text(viewModel.message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2, reservesSpace: true)
            }
            Spacer(minLength: 0)
            ProgressRing(progress: viewModel.progress, lineWidth: 7)
                .frame(width: 52, height: 52)
        }
        .padding(AppSpacing.s16)
        .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Habit cards

    private var habitList: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            ForEach(viewModel.scheduled) { row in
                habitCard(row)
            }
            if !viewModel.others.isEmpty {
                Text("Not planned for this day")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
                    .padding(.top, AppSpacing.s12)
                ForEach(viewModel.others) { habit in
                    Button { viewModel.didTapHabit(habit) } label: {
                        HStack(spacing: AppSpacing.s12) {
                            icon(habit, size: 34)
                            Text(habit.name).font(.subheadline)
                            Spacer(minLength: 0)
                        }
                        .padding(AppSpacing.s12)
                        .background(Color.appSurface.opacity(0.6), in: .rect(cornerRadius: AppSpacing.cardRadius))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func habitCard(_ row: TodayModel.Row) -> some View {
        let tint = row.habit.color.color
        return HStack(spacing: AppSpacing.s12) {
            Button { viewModel.didTapHabit(row.habit) } label: {
                HStack(spacing: AppSpacing.s12) {
                    icon(row.habit, size: 42)
                    VStack(alignment: .leading, spacing: AppSpacing.s4) {
                        Text(row.habit.name)
                            .font(.body.weight(.semibold))
                        if let goal = row.goal {
                            Text(goal)
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                                .padding(.horizontal, AppSpacing.s8)
                                .padding(.vertical, 2)
                                .background(Color.appSurface.opacity(0.75), in: .capsule)
                        }
                        if let subtitle = row.subtitle {
                            Text(subtitle)
                                .font(.footnote)
                                .foregroundStyle(row.streak.atRisk && !row.isDone ? AnyShapeStyle(Color.accent) : AnyShapeStyle(.secondary))
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            VStack(alignment: .trailing, spacing: AppSpacing.s4) {
                // Always laid out so a card keeps its height when the streak appears.
                Label {
                    Text("^[\(row.streak.count) day](inflect: true)").monospacedDigit()
                } icon: {
                    Image(systemName: "flame.fill")
                }
                .labelStyle(.titleAndIcon)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(tint)
                .opacity(row.streak.count > 0 ? 1 : 0)
                .accessibilityHidden(row.streak.count == 0)
                checkButton(row, tint: tint)
            }
        }
        .padding(AppSpacing.s12)
        .background {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    tint.opacity(row.isDone ? 0.2 : 0.1)
                    tint.opacity(0.14)
                        .frame(width: proxy.size.width * (row.isDone ? 0 : row.fraction))
                }
            }
        }
        .clipShape(.rect(cornerRadius: AppSpacing.cardRadius))
        .animation(reduceMotion ? nil : .smooth, value: row.count)
        .contextMenu {
            if !row.isDone {
                Button("Mark done", systemImage: "checkmark.circle") { viewModel.didTapMarkDone(row) }
            }
            if row.count > 0 {
                Button("Reset day", systemImage: "arrow.counterclockwise") { viewModel.didTapReset(row) }
            }
        }
    }

    private func checkButton(_ row: TodayModel.Row, tint: Color) -> some View {
        let symbol = row.isDone ? "checkmark.circle.fill" : row.target > 1 ? "plus.circle" : "circle"
        return Button { viewModel.didTapCheck(row) } label: {
            Image(systemName: symbol)
                .font(.system(size: 30, weight: .light))
                .foregroundStyle(row.isDone ? AnyShapeStyle(tint) : AnyShapeStyle(tint.opacity(0.7)))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(trigger: row.count) { _, _ in row.isDone ? .success : .impact(weight: .light) }
        .accessibilityLabel(Text(row.habit.name))
        .accessibilityValue(row.goal.map { Text($0) } ?? (row.isDone ? Text("Done") : Text("Not done")))
        .accessibilityHint(row.target > 1 ? Text("Double-tap to add one") : Text("Double-tap to toggle"))
    }

    private func icon(_ habit: Habit, size: CGFloat) -> some View {
        Image(systemName: habit.symbol)
            .font(.body.weight(.semibold))
            .foregroundStyle(habit.color.color)
            .frame(width: size, height: size)
            .background(Color.appSurface.opacity(0.8), in: .circle)
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: AppSpacing.s16) {
            Image(systemName: "leaf")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Color.accent)
            Text("Start with one tiny habit")
                .font(.title3.weight(.semibold))
            Text("Pick something so small you can't say no. Two minutes is enough.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Add a habit") { viewModel.didTapAdd() }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }
}

#Preview {
    let container = AppContainer(inMemory: true)
    container.repository.insert(Habit(name: "Drink water", symbol: "drop", color: .teal, target: 8, unit: "glasses"))
    container.repository.insert(Habit(name: "Read", tinyVersion: "Read one page", cue: "pour my coffee", symbol: "book.closed"))
    container.repository.insert(Habit(name: "Walk", tinyVersion: "Walk to the corner", symbol: "figure.walk", color: .sage))
    return NavigationStack {
        container.makeTodayView(router: AppRouter())
    }
}
