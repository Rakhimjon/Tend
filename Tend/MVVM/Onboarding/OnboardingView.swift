//
//  OnboardingView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  First-launch intro to the habit principles.
//

import SwiftUI

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: AppSpacing.s24) {
            TabView(selection: $viewModel.page) {
                ForEach(viewModel.pages) { page in
                    VStack(spacing: AppSpacing.s20) {
                        Image(systemName: page.symbol)
                            .font(.system(size: 44, weight: .light))
                            .foregroundStyle(Color.accent)
                            .frame(width: 104, height: 104)
                            .background(Color.accent.opacity(0.1), in: .circle)
                        Text(page.title)
                            .font(.largeTitle.weight(.bold))
                        Text(page.body)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, AppSpacing.s32)
                    }
                    .tag(page.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button { viewModel.didTapContinue() } label: {
                Text(viewModel.isLastPage ? "Begin" : "Continue")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .buttonBorderShape(.capsule)
            .padding(.horizontal, AppSpacing.s24)
            .padding(.bottom, AppSpacing.s16)
        }
        .background(Color.appBackground)
        .animation(.smooth, value: viewModel.page)
    }
}

#Preview {
    AppContainer(inMemory: true).makeOnboardingView {}
}
