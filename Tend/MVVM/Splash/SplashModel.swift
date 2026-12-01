//
//  SplashModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Timing for the launch animation.
//

import Foundation

enum SplashModel {
    /// Ring draws, then the check, then a short hold before the app appears.
    static let ringDuration = 0.7
    static let checkDelay = 0.55
    static let checkDuration = 0.35
    static let hold: Duration = .milliseconds(1_250)
    static let reducedMotionHold: Duration = .milliseconds(500)
}
