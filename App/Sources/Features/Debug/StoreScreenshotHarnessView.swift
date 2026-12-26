#if DEBUG
import MusicTheoryCore
import NotationKit
import SwiftUI

/// `#if DEBUG`-only App Store screenshot harness launched via `--qa-store-shot <1..5>`
/// (and optional `--qa-store-us` for US terminology). Never included in Release builds.
public struct StoreScreenshotHarnessView: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var fixtureState: AppState = {
        let state = AppState()
        let isUS = ProcessInfo.processInfo.arguments.contains("--qa-store-us")
        state.applyStoreScreenshotFixture(terminology: isUS ? .us : .uk)
        return state
    }()

    private var shotNumber: Int {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "--qa-store-shot"), idx + 1 < args.count,
           let value = Int(args[idx + 1]) {
            return value
        }
        return 1
    }

    public init() {}

    public var body: some View {
        Group {
            switch shotNumber {
            case 1:
                shotTabShell(tab: .today)
            case 2:
                shotChordsDrill
            case 3:
                shotMusicInContext
            case 4:
                shotTabShell(tab: .mocks)
            default:
                shotTabShell(tab: .learn)
            }
        }
        .environment(fixtureState)
        .tint(ChromaticlyColor.cobaltAccent)
    }

    private func shotTabShell(tab: AppTab) -> some View {
        TabView(selection: .constant(tab)) {
            Tab("Today", systemImage: ChromaticlyIcon.tabToday, value: AppTab.today) {
                TodayView()
            }
            Tab("Learn", systemImage: ChromaticlyIcon.tabLearn, value: AppTab.learn) {
                PracticeView()
            }
            Tab("Mocks", systemImage: ChromaticlyIcon.tabMocks, value: AppTab.mocks) {
                MocksView()
            }
            Tab("Reference", systemImage: ChromaticlyIcon.tabReference, value: AppTab.reference) {
                LibraryView()
            }
        }
    }

    private var shotChordsDrill: some View {
        let raw = Grade5QuestionGenerator.generate(forAtomID: "chord:I:c", grade: .grade5, seed: 4)
        let q = raw.applying(terminology: fixtureState.terminology)
        let isCompact = sizeClass == .compact
        return NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    drillHeader(sectionLabel: "Chords and cadences", progress: 0.62)

                    DuoAdaptiveSplitView {
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(L(q.prompt))
                                    .font(.headline)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                if let stave = q.stave {
                                    StaveView(score: stave, showDiagnosticHighlight: true, highlightNoteIndex: 0)
                                        .frame(height: isCompact ? 164 : 210)
                                }
                            }
                        }
                    } secondary: {
                        VStack(spacing: 12) {
                            ChordInversionPad(
                                options: ["Ia", "Ib", "Ic", "IIb"],
                                eliminatedIndices: [1],
                                solvedIndex: 2,
                                revealDisabled: true
                            ) { _ in }
                        }
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .safeAreaInset(edge: .bottom) {
                DockedPayoffDrawer(
                    isSuccess: true,
                    answerText: "Ic",
                    explanation: L(q.baseExplanation),
                    stave: q.stave,
                    buttonTitle: "Continue",
                    onContinue: {}
                )
            }
        }
    }

    private var shotMusicInContext: some View {
        let paper = MockExamPaper.build(grade: .grade5, seed: 3)
        let isCompact = sizeClass == .compact
        let raw = paper.questions.first(where: {
            $0.section == .musicInContext && $0.optionStaves != nil && $0.stave?.isMultiSystem == true
        }) ?? paper.questions.first(where: { $0.section == .musicInContext })
            ?? Grade5QuestionGenerator.generate(section: .musicInContext, seed: 3)
        let q = raw.applying(terminology: fixtureState.terminology)

        return NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    drillHeader(sectionLabel: "Music in context", progress: 0.78)

                    DuoAdaptiveSplitView {
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Shared 8-bar score · Bars 1–8")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 3)
                                    .background(ChromaticlyColor.cobaltAccent.opacity(0.09), in: Capsule())
                                Text(L(q.prompt))
                                    .font(.headline)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                                if let stave = q.stave {
                                    let h = StaveView.recommendedHeight(for: stave, compactWidth: isCompact)
                                    StaveView(score: stave, minHeight: h - 4)
                                        .frame(height: h)
                                        .padding(.horizontal, -6)
                                }
                            }
                        }
                    } secondary: {
                        if let optionStaves = q.optionStaves, optionStaves.count == q.options.count {
                            VisualStaveChoicePad(
                                optionStaves: optionStaves,
                                optionLabels: q.options,
                                eliminatedIndices: [],
                                solvedIndex: nil,
                                revealDisabled: false
                            ) { _ in }
                        } else {
                            CleanChoicePad(
                                options: q.options,
                                eliminatedIndices: [],
                                solvedIndex: nil,
                                revealDisabled: false
                            ) { _ in }
                        }
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
        }
    }

    private func drillHeader(sectionLabel: LocalizedStringKey, progress: Double) -> some View {
        HStack(spacing: 10) {
            Image(systemName: ChromaticlyIcon.dismiss)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .frame(width: 40, height: 40)
                .chromaticlyGlassCircle()

            VStack(alignment: .leading, spacing: 4) {
                Text(sectionLabel)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(ChromaticlyColor.hairline)
                        Capsule()
                            .fill(ChromaticlyColor.cobaltAccent)
                            .frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 6)
            }

            Image(systemName: ChromaticlyIcon.hint)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                .frame(width: 40, height: 40)
                .chromaticlyGlassCircle()
        }
    }
}
#endif
