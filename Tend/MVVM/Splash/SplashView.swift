//
//  SplashView.swift
//  Tend
//
//  Created by Rakhim Abdullayev on 01.12.2026.
//
//  Brand splash: the logo ring draws itself, the check lands, a ripple, then the app.
//

import SwiftUI

struct SplashView: View {
    @State private var viewModel: SplashViewModel
    let onFinished: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: SplashViewModel, onFinished: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onFinished = onFinished
    }

    private var started: Bool { viewModel.hasStarted || reduceMotion }

    var body: some View {
        ZStack {
            Color.splashBackground.ignoresSafeArea()

            VStack(spacing: AppSpacing.s24) {
                TendLogo(ring: started ? 0.82 : 0, check: started ? 1 : 0)
                    .frame(width: 112, height: 112)
                    .animation(reduceMotion ? nil : .easeInOut(duration: SplashModel.ringDuration), value: started)
                    .background { if !reduceMotion { ripple } }
                    .scaleEffect(started ? 1 : 0.9)
                    .animation(reduceMotion ? nil : .spring(duration: 0.6, bounce: 0.35), value: started)

                VStack(spacing: AppSpacing.s4) {
                    Text(verbatim: "Tend")
                        .font(.largeTitle.weight(.bold))
                    Text("Small steps, every day.")
                        .font(.subheadline)
                        .opacity(0.75)
                }
                .foregroundStyle(.white)
                .opacity(started ? 1 : 0)
                .offset(y: started ? 0 : 8)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.5).delay(SplashModel.checkDelay), value: started)
            }
        }
        .sensoryFeedback(.success, trigger: started) { _, new in new && !reduceMotion }
        .task {
            do {
                try await viewModel.run(reduceMotion: reduceMotion)
                onFinished()
            } catch {
                // Cancelled: the splash left the screen first.
            }
        }
    }

    /// A soft ring that expands from the logo and fades, repeating until the splash closes.
    private var ripple: some View {
        Circle()
            .stroke(.white, lineWidth: 1.5)
            .phaseAnimator([false, true]) { content, isExpanded in
                content
                    .scaleEffect(isExpanded ? 2.6 : 1)
                    .opacity(isExpanded ? 0 : 0.3)
            } animation: { isExpanded in
                isExpanded ? .easeOut(duration: 1.6) : nil
            }
    }
}

#Preview {
    SplashView(viewModel: SplashViewModel(), onFinished: {})
}
