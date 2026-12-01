//
//  HabitDetailModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  View-state for the Habit Detail screen.
//

import Foundation

enum HabitDetailModel {
    enum CellState {
        case done, missed, off, rest, planned, future
    }

    struct Cell: Identifiable {
        let day: Date
        let state: CellState

        var id: Date { day }
    }

    struct Week: Identifiable {
        let cells: [Cell]

        var id: Date { cells.first?.day ?? .distantPast }
    }

    /// Weeks shown in the history grid.
    static let historyWeeks = 16
}
