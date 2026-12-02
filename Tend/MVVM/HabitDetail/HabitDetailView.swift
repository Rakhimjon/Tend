//
//  HabitDetailView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  One habit: intention, nudge, stats, month calendar, and 16-week history.
//

import SwiftUI

struct HabitDetailView: View {
    @State private var viewModel: HabitDetailViewModel

    init(viewModel: HabitDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var tint: Color { viewModel.habit.color.color }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.s20) {
                header
                if viewModel.streak.atRisk, !viewModel.habit.isArchived { nudge }
                stats
                monthCalendar
                history
                explainer
            }
            .padding(.horizontal, AppSpacing.s16)
            .padding(.bottom, AppSpacing.s32)
        }
        .hardTopScrollEdge()
        .background(Color.appBackground)
        .navigationTitle(viewModel.habit.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu("More", systemImage: "ellipsis") {
                    Button("Edit", systemImage: "pencil") { viewModel.didTapEdit() }
                    Button(viewModel.habit.isArchived ? "Unarchive" : "Archive",
                           systemImage: viewModel.habit.isArchived ? "tray.and.arrow.up" : "archivebox") {
                        viewModel.didTapArchive()
                    }
                    Button("Delete", systemImage: "trash", role: .destructive) { viewModel.didTapDelete() }
                }
            }
        }
        .confirmationDialog("Delete this habit and its history?", isPresented: $viewModel.isConfirmingDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { viewModel.didConfirmDelete() }
        }
        .onAppear { viewModel.load() }
        .onChange(of: viewModel.revision) { viewModel.load() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            Image(systemName: viewModel.habit.symbol)
                .font(.title2.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 56, height: 56)
                .background(tint.opacity(0.12), in: .circle)
            Text(viewModel.habit.name)
                .font(.largeTitle.weight(.bold))
            Text(viewModel.habit.intention)
                .font(.body)
                .foregroundStyle(.secondary)
            if viewModel.habit.isArchived {
                Label("Archived", systemImage: "archivebox")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, AppSpacing.s8)
    }

    private var nudge: some View {
        Label {
            Text("You missed last time. That's normal. Never miss twice: do the tiny version today.")
        } icon: {
            Image(systemName: "arrow.uturn.forward")
        }
        .font(.subheadline)
        .foregroundStyle(Color.accent)
        .padding(AppSpacing.s16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.accent.opacity(0.1), in: .rect(cornerRadius: AppSpacing.cardRadius))
    }

    private var stats: some View {
        Grid(horizontalSpacing: AppSpacing.s12, verticalSpacing: AppSpacing.s12) {
            GridRow {
                tile(value: Text("\(viewModel.streak.count)"), label: Text("day streak · best \(viewModel.bestStreak)"))
                tile(value: Text(viewModel.strength, format: .percent.precision(.fractionLength(0))), label: Text("strength"))
            }
            GridRow {
                tile(value: viewModel.recentRate.map { Text($0, format: .percent.precision(.fractionLength(0))) } ?? Text(verbatim: "–"),
                     label: Text("last 30 days"))
                tile(value: Text("\(viewModel.checkIns)/\(viewModel.formationDays)"), label: Text("to automatic"), ring: viewModel.formationProgress)
            }
        }
    }

    private func tile(value: Text, label: Text, ring: Double? = nil) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.s4) {
            HStack {
                value
                    .font(.title3.weight(.semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                if let ring {
                    ProgressRing(progress: ring, lineWidth: 3, tint: tint).frame(width: 18, height: 18)
                }
            }
            label
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(AppSpacing.s12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))
        .accessibilityElement(children: .combine)
    }

    private var monthCalendar: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s8) {
            MonthHeader(
                month: viewModel.month,
                isCurrentMonth: viewModel.isCurrentMonth,
                onPrevious: viewModel.didTapPreviousMonth,
                onNext: viewModel.didTapNextMonth,
                onToday: viewModel.didTapToday
            )
            MonthGrid(month: viewModel.month) { day in dayCell(day) }
            Text("Tap a past day to log or undo it. Dashed days are planned.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(AppSpacing.s16)
        .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))
    }

    private func dayCell(_ day: Date) -> some View {
        let state = viewModel.state(for: day)
        let isToday = day == viewModel.today
        return Button { viewModel.didTapDay(day) } label: {
            Text(day, format: .dateTime.day())
                .font(.subheadline.weight(state == .done || isToday ? .semibold : .regular))
                .monospacedDigit()
                .foregroundStyle(state == .done ? AnyShapeStyle(Color.appBackground) : AnyShapeStyle(day > viewModel.today ? .secondary : .primary))
                .frame(width: 36, height: 36)
                .background {
                    switch state {
                    case .done: Circle().fill(tint)
                    case .missed: Circle().stroke(Color.appTrack, lineWidth: 2)
                    case .rest: Circle().fill(Color.appTrack.opacity(0.5))
                    case .planned: Circle().stroke(tint.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [2, 3]))
                    case .off, .future: Color.clear
                    }
                }
                .overlay { if isToday, state != .done { Circle().stroke(tint, lineWidth: 1.5) } }
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .disabled(day > viewModel.today)
        .sensoryFeedback(.success, trigger: state == .done) { _, isDone in isDone }
        .accessibilityLabel(Text(day, format: .dateTime.weekday(.wide).day().month()))
        .accessibilityValue(accessibilityValue(state))
    }

    private func accessibilityValue(_ state: HabitDetailModel.CellState) -> Text {
        switch state {
        case .done: Text("Done")
        case .missed: Text("Missed")
        case .rest: Text("Rest day")
        case .off: Text("Not planned")
        case .planned: Text("Planned")
        case .future: Text("Upcoming")
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s12) {
            Text("Last \(HabitDetailModel.historyWeeks) weeks")
                .font(.subheadline.weight(.semibold))
            HStack(spacing: 3) {
                ForEach(viewModel.weeks) { week in
                    VStack(spacing: 3) {
                        ForEach(week.cells) { cell in
                            RoundedRectangle(cornerRadius: 3)
                                .fill(fill(for: cell.state))
                                .aspectRatio(1, contentMode: .fit)
                        }
                    }
                }
            }
            .accessibilityElement()
            .accessibilityLabel(Text("\(viewModel.checkIns) check-ins"))
        }
        .padding(AppSpacing.s16)
        .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))
    }

    private func fill(for state: HabitDetailModel.CellState) -> Color {
        switch state {
        case .done: tint
        case .missed: .appTrack
        case .off, .rest: .appTrack.opacity(0.4)
        case .planned, .future: .clear
        }
    }

    private var explainer: some View {
        Text("Strength grows with every check-in and fades gently when you miss, so one slip never wipes out your progress. Most habits feel automatic after about \(viewModel.formationDays) days, though it varies from person to person.")
            .font(.footnote)
            .foregroundStyle(.secondary)
    }
}

#Preview {
    let container = AppContainer(inMemory: true)
    let habit = Habit(name: "Read", tinyVersion: "Read one page", cue: "pour my morning coffee", symbol: "book.closed")
    container.repository.insert(habit)
    return NavigationStack {
        container.makeHabitDetailView(habit: habit, router: AppRouter())
    }
}
