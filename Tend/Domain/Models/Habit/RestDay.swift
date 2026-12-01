//
//  RestDay.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  A day off from every habit. Rest days never count as misses.
//

import Foundation
import SwiftData

@Model
final class RestDay {
    /// Start of the local day.
    @Attribute(.unique) var day: Date

    init(day: Date) {
        self.day = day
    }
}
