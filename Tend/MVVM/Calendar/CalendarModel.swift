//
//  CalendarModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  View-state for the Calendar screen.
//

import Foundation
import SwiftData

enum CalendarModel {
    struct Row: Identifiable {
        let habit: Habit
        let isDone: Bool

        var id: PersistentIdentifier { habit.persistentModelID }
    }
}
