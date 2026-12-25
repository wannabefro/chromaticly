import MusicTheoryCore
import SwiftUI

public struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var step = 0
    @State private var hasExamDate = true
    @State private var chosenDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
    @State private var runDiagnostic = false

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                if step == 0 {
                    welcomeStep
                } else {
                    setupStep
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(ChromaticlyColor.alabasterCanvas)
            .fullScreenCover(isPresented: $runDiagnostic, onDismiss: {
                appState.hasCompletedOnboarding = true
            }) {
                ActiveDrillView(
                    title: "Grade 5 Diagnostic",
                    sections: Grade5Section.dashboardOrder,
                    seedOffset: 700
                )
            }
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "music.quarternote.3")
                .font(.system(size: 56))
                .foregroundStyle(ChromaticlyColor.cobaltAccent)

            VStack(spacing: 10) {
                Text("Chromaticly")
                    .font(.largeTitle.bold())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Text("Calm, focused preparation for the 75-mark ABRSM Grade 5 Music Theory exam.")
                    .font(.body)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .multilineTextAlignment(.center)
            }

            AlabasterCard {
                VStack(alignment: .leading, spacing: 10) {
                    highlight("Hear intervals, chords, and melodies played aloud")
                    highlight("Step-by-step hints that show what you missed on the stave")
                    highlight("Smart pacing toward your exam date — zero ads or tracking")
                }
            }

            Spacer()

            Button {
                step = 1
            } label: {
                Text("Get Started")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 52)
                    .background(ChromaticlyColor.cobaltAccent, in: Capsule())
            }
            .buttonStyle(.plain)

            Text("Aligned to ABRSM Grade 5 Music Theory. Independent app, not affiliated with ABRSM.")
                .font(.caption2)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var setupStep: some View {
        @Bindable var state = appState
        return ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                Text("Set your exam target")
                    .font(.title.bold())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)

                AlabasterCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Toggle("I have an exam date", isOn: $hasExamDate)
                        if hasExamDate {
                            DatePicker("Exam date", selection: $chosenDate, in: Date()..., displayedComponents: .date)
                        }
                        Divider()
                        Picker("Terminology", selection: $state.terminology) {
                            Text("UK (crotchet, minim)").tag(TerminologyStandard.uk)
                            Text("US (quarter, half)").tag(TerminologyStandard.us)
                        }
                    }
                }

                Button {
                    appState.examDate = hasExamDate ? chosenDate : nil
                    runDiagnostic = true
                } label: {
                    Text("Check my starting score (2 mins)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 52)
                        .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                }
                .buttonStyle(.plain)

                Button("Skip for now") {
                    appState.examDate = hasExamDate ? chosenDate : nil
                    appState.hasCompletedOnboarding = true
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func highlight(_ text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(ChromaticlyColor.sageMastery)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)
        }
    }
}
