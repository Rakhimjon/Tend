//
//  HabitsView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  All habits at a glance: strength ring, streak, intention.
//

import SwiftUI

struct HabitsView: View {
    @State private var viewModel: HabitsViewModel

    init(viewModel: HabitsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.s12) {
                ForEach(viewModel.rows) { row in
                    Button { viewModel.didTapHabit(row.habit) } label: { habitRow(row) }
                        .buttonStyle(.plain)
                }
                if !viewModel.archived.isEmpty {
                    archivedSection
                }
            }
            .padding(.horizontal, AppSpacing.s16)
            .padding(.bottom, AppSpacing.s32)
        }
        .hardTopScrollEdge()
        .background(Color.appBackground)
        .overlay {
            if viewModel.rows.isEmpty, viewModel.archived.isEmpty {
                ContentUnavailableView {
                    Label("No habits yet", systemImage: "leaf")
                } description: {
                    Text("Add one tiny habit to begin.")
                } actions: {
                    Button("Add a habit") { viewModel.didTapAdd() }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.capsule)
                }
            }
        }
        .navigationTitle("Habits")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("New habit", systemImage: "plus") { viewModel.didTapAdd() }
            }
        }
        .onAppear { viewModel.load() }
        .onChange(of: viewModel.revision) { viewModel.load() }
    }

    /// Own container so archived rows never share identity with active ones.
    private var archivedSection: some View {
        VStack(spacing: AppSpacing.s12) {
            Text("Archived")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, AppSpacing.s12)
            ForEach(viewModel.archived) { row in
                Button { viewModel.didTapHabit(row.habit) } label: { habitRow(row).opacity(0.55) }
                    .buttonStyle(.plain)
            }
        }
    }

    private func habitRow(_ row: HabitsModel.Row) -> some View {
        let tint = row.habit.color.color
        return HStack(spacing: AppSpacing.s12) {
            Image(systemName: row.habit.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(tint.opacity(0.12), in: .circle)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.habit.name)
                    .font(.body.weight(.medium))
                Text(row.habit.tinyVersion.isEmpty ? row.habit.intention : row.habit.tinyVersion)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 2) {
                Text(row.strength, format: .percent.precision(.fractionLength(0)))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                Text("\(row.streak.count)-day streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ProgressRing(progress: row.strength, lineWidth: 4, tint: tint)
                .frame(width: 28, height: 28)
        }
        .padding(AppSpacing.s12)
        .background(Color.appSurface, in: .rect(cornerRadius: AppSpacing.cardRadius))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    let container = AppContainer(inMemory: true)
    NavigationStack {
        container.makeHabitsView(router: AppRouter())
    }
}
