//
//  OnboardingViewModel.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Pages through the principles and finishes onboarding.
//

import Observation

@Observable
final class OnboardingViewModel {
    var page = 0
    let pages = OnboardingModel.pages
    private let onFinish: () -> Void

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var isLastPage: Bool { page == pages.count - 1 }

    func didTapContinue() {
        if isLastPage { onFinish() } else { page += 1 }
    }
}
