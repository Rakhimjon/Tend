//
//  SettingsViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Owns the theme choice (RootView reads the same UserDefaults key) and the CSV export.
//

import Foundation
import Observation

@Observable
final class SettingsViewModel {
    var theme: AppTheme {
        didSet { defaults.set(theme.rawValue, forKey: AppTheme.storageKey) }
    }

    private let repository: HabitRepository
    private let defaults: UserDefaults

    init(repository: HabitRepository, defaults: UserDefaults = .standard) {
        self.repository = repository
        self.defaults = defaults
        theme = AppTheme(rawValue: defaults.string(forKey: AppTheme.storageKey) ?? "") ?? .system
    }

    var version: String { SettingsModel.version }
    private(set) var exportURL: URL?

    var revision: Int { repository.revision }

    /// Refreshes the CSV file the share button sends.
    func load() {
        exportURL = try? repository.exportCheckIns()
    }

    func didSelect(_ theme: AppTheme) {
        self.theme = theme
    }
}
