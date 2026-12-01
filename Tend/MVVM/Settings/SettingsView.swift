//
//  SettingsView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Appearance (System / Light / Dark), data export and about.
//

import SwiftUI

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Form {
            Section("Appearance") {
                HStack(spacing: AppSpacing.s12) {
                    ForEach(AppTheme.allCases) { theme in
                        themeOption(theme)
                    }
                }
                .padding(.vertical, AppSpacing.s4)
            }

            Section {
                if let url = viewModel.exportURL {
                    ShareLink(item: url) {
                        Label("Export check-ins (CSV)", systemImage: "square.and.arrow.up")
                    }
                }
            } header: {
                Text("Your data")
            } footer: {
                Text("Your habits stay on this device. Export them any time.")
            }

            Section("About") {
                LabeledContent("Version", value: viewModel.version)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.appBackground)
        .navigationTitle("Settings")
        .onAppear { viewModel.load() }
        .onChange(of: viewModel.revision) { viewModel.load() }
    }

    private func themeOption(_ theme: AppTheme) -> some View {
        let isOn = viewModel.theme == theme
        return Button { viewModel.didSelect(theme) } label: {
            VStack(spacing: AppSpacing.s8) {
                Image(systemName: theme.symbol)
                    .font(.title3)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .foregroundStyle(isOn ? Color.accent : .secondary)
                    .background(isOn ? Color.accent.opacity(0.12) : Color.appTrack.opacity(0.5), in: .rect(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isOn ? Color.accent : .clear, lineWidth: 1.5)
                    }
                Text(theme.title)
                    .font(.footnote.weight(isOn ? .semibold : .regular))
                    .foregroundStyle(isOn ? .primary : .secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: isOn) { _, new in new }
    }
}

#Preview {
    NavigationStack {
        AppContainer(inMemory: true).makeSettingsView()
    }
}
