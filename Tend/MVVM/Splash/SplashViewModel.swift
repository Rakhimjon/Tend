//
//  SplashViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Drives the splash animation and says when it is done.
//

import Foundation
import Observation

@Observable
final class SplashViewModel {
    private(set) var hasStarted = false

    /// Starts the animation, waits for it, and returns. Throws `CancellationError` if the splash leaves early.
    func run(reduceMotion: Bool) async throws {
        hasStarted = true
        try await Task.sleep(for: reduceMotion ? SplashModel.reducedMotionHold : SplashModel.hold)
    }
}
