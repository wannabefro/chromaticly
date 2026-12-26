#if DEBUG
import MusicTheoryCore
import SwiftUI

/// `#if DEBUG`-only automated walkthrough for recording the App Review demo video
/// (`--qa-review-demo`) and capturing the IAP review paywall screenshot (`--qa-iap-screenshot`).
/// Never compiled into Release builds.
public struct ReviewDemoWalkthroughView: View {
    @State private var step = 0
    @State private var demoState: AppState = {
        let state = AppState()
        state.applyStoreScreenshotFixture(terminology: .uk)
        return state
    }()

    private let isIAPOnly = ProcessInfo.processInfo.arguments.contains("--qa-iap-screenshot")
    private let totalSteps = 8

    public init() {}

    public var body: some View {
        Group {
            if isIAPOnly {
                iapPaywallState
            } else {
                walkthroughStep
                    .animation(.easeInOut(duration: 0.3), value: step)
                    .task {
                        while !Task.isCancelled && step + 1 < totalSteps {
                            try? await Task.sleep(for: .seconds(4.2))
                            guard !Task.isCancelled else { return }
                            step += 1
                        }
                    }
            }
        }
        .tint(ChromaticlyColor.cobaltAccent)
    }

    private var iapPaywallState: some View {
        let lockedState = AppState()
        lockedState.hasCompletedOnboarding = true
        return Grade5PaywallView()
            .environment(lockedState)
    }

    @ViewBuilder
    private var walkthroughStep: some View {
        switch step {
        case 0:
            OnboardingView()
                .environment(AppState())
        case 1:
            TodayView()
                .environment(demoState)
        case 2:
            DrillDemoStep(mode: .chords, state: demoState)
        case 3:
            DrillDemoStep(mode: .context, state: demoState)
        case 4:
            PracticeView()
                .environment(demoState)
        case 5:
            MocksView()
                .environment(demoState)
        case 6:
            iapPaywallState
        default:
            SettingsSheetView()
                .environment(demoState)
        }
    }
}

private struct DrillDemoStep: View {
    enum Mode { case chords, context }
    let mode: Mode
    let state: AppState

    var body: some View {
        let raw: ExerciseQuestion = switch mode {
        case .chords:
            Grade5QuestionGenerator.generate(forAtomID: "chord:I:c", grade: .grade5, seed: 4)
        case .context:
            MockExamPaper.build(grade: .grade5, seed: 3).questions.first(where: {
                $0.section == .musicInContext && $0.optionStaves != nil && $0.stave?.isMultiSystem == true
            }) ?? Grade5QuestionGenerator.generate(section: .musicInContext, seed: 3)
        }
        let q = raw.applying(terminology: state.terminology)

        return ActiveDrillView(
            title: mode == .chords ? "Chords and cadences" : "Music in context",
            questions: [q],
            grade: .grade5
        )
        .environment(state)
    }
}
#endif
