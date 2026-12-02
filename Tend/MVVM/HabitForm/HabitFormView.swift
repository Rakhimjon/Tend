//
//  HabitFormView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Create or edit a habit: tiny version, cue, days, reminder, look.
//

import SwiftUI

struct HabitFormView: View {
    @State private var viewModel: HabitFormViewModel

    init(viewModel: HabitFormViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Section("Name") {
                TextField("Name", text: $viewModel.name, prompt: Text("Read"))
                    .font(.title3.weight(.medium))
            }

            Section {
                TextField("Tiny version", text: $viewModel.tinyVersion, prompt: Text("Read one page"))
            } header: {
                Text("Make it tiny")
            } footer: {
                Text("Shrink it until it takes under two minutes. Showing up matters more than size.")
            }

            Section {
                HStack(spacing: AppSpacing.s8) {
                    Text("After I").foregroundStyle(.secondary)
                    TextField("Cue", text: $viewModel.cue, prompt: Text("pour my morning coffee"))
                }
            } header: {
                Text("Anchor it")
            } footer: {
                Text("Tie it to something you already do every day. A clear cue makes a habit far more likely to stick.")
            }

            Section {
                Stepper(value: $viewModel.target, in: 1...100) {
                    Text(viewModel.target == 1 ? "Once a day" : "\(viewModel.target) times a day")
                }
                if viewModel.target > 1 {
                    TextField("Unit", text: $viewModel.unit, prompt: Text("glasses, pages, minutes"))
                }
            } header: {
                Text("Daily goal")
            } footer: {
                Text(viewModel.target == 1 ? "Done or not done. Simple is good." : "Tap the habit on Today to count up.")
            }

            Section("Days") {
                HStack(spacing: AppSpacing.s4) {
                    ForEach(viewModel.weekdayOrder, id: \.self) { weekday in
                        let isOn = viewModel.weekdays.contains(weekday)
                        Button { viewModel.didToggle(weekday: weekday) } label: {
                            Text(viewModel.weekdaySymbol(weekday))
                                .font(.subheadline.weight(.medium))
                                .frame(maxWidth: .infinity, minHeight: 36)
                                .foregroundStyle(isOn ? Color.appBackground : .primary)
                                .background(isOn ? viewModel.color.color : Color.appTrack, in: .circle)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Calendar.current.weekdaySymbols[weekday - 1])
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
            }

            Section {
                Toggle("Remind me", isOn: $viewModel.remindersOn)
                if viewModel.remindersOn {
                    DatePicker("Time", selection: $viewModel.reminderTime, displayedComponents: .hourAndMinute)
                }
            } footer: {
                Text("Pick the moment right after your cue.")
            }

            Section("Look") {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: AppSpacing.s12) {
                    ForEach(HabitFormModel.symbols) { symbol in
                        let isOn = viewModel.symbol == symbol.name
                        Button { viewModel.symbol = symbol.name } label: {
                            Image(systemName: symbol.name)
                                .font(.body)
                                .frame(width: 34, height: 34)
                                .foregroundStyle(isOn ? viewModel.color.color : .secondary)
                                .background(isOn ? viewModel.color.color.opacity(0.14) : .clear, in: .circle)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(symbol.label))
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                HStack {
                    ForEach(HabitColor.allCases) { color in
                        Button { viewModel.color = color } label: {
                            Circle()
                                .fill(color.color)
                                .frame(width: 26, height: 26)
                                .padding(3)
                                .overlay { if viewModel.color == color { Circle().stroke(color.color, lineWidth: 2) } }
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(color.rawValue)
                        .accessibilityAddTraits(viewModel.color == color ? .isSelected : [])
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.appBackground)
        .tint(viewModel.color.color)
        .navigationTitle(viewModel.isEditing ? "Edit habit" : "New habit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { viewModel.didTapCancel() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") { viewModel.didTapSave() }
                    .disabled(!viewModel.canSave)
            }
        }
        .onChange(of: viewModel.remindersOn) { _, isOn in
            if isOn { Task { await viewModel.didEnableReminders() } }
        }
    }
}

#Preview {
    let container = AppContainer(inMemory: true)
    NavigationStack {
        container.makeHabitFormView(sheet: .newHabit, router: AppRouter())
    }
}
