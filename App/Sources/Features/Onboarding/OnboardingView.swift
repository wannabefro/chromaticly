import MusicTheoryCore
import NotationKit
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
            ScrollView {
                VStack(spacing: ChromaticlySpacing.sectionGap) {
                    if step == 0 {
                        welcomeStep
                    } else {
                        setupStep
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .fullScreenCover(isPresented: $runDiagnostic, onDismiss: {
                appState.hasCompletedOnboarding = true
            }) {
                ActiveDrillView(
                    title: "\(appState.targetGrade.title) Diagnostic",
                    sections: Grade5Section.dashboardOrder,
                    grade: appState.targetGrade,
                    seedOffset: 700
                )
            }
            .environment(appState)
        }
    }

    private var welcomeStep: some View {
        VStack(spacing: 22) {
            Spacer()
            ZStack {
                ManuscriptStaffLines(opacity: 0.08, lineSpacing: 11)
                    .frame(height: 84)
                ClefMedallion(glyph: SMuFLGlyph.gClef, size: 84)
            }

            VStack(spacing: 10) {
                Text("ABRSM GRADES 1–5 · 75 MARKS")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.08), in: Capsule())

                Text("Chromaticly")
                    .font(.largeTitle.bold())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Text("Calm, focused preparation for ABRSM Music Theory Grades 1–5.")
                    .font(.body)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            AlabasterCard(showStaffWatermark: true) {
                VStack(alignment: .leading, spacing: 12) {
                    highlight("Step-by-step practice tailored to your grade (Grades 1–5)")
                    highlight("Step-by-step hints that show what you missed on the stave")
                    highlight("Smart pacing toward your exam date — zero ads or tracking")
                }
            }

            Spacer()

            Button("Get Started") {
                step = 1
            }
            .buttonStyle(ChromaticlyPrimaryButtonStyle())

            Text("Aligned to ABRSM Music Theory Grades 1–5. Independent app, not affiliated with ABRSM.")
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
                        Text("Exam grade")
                            .font(.subheadline.weight(.semibold))
                        Picker("Exam grade", selection: $state.targetGrade) {
                            ForEach(ExamGrade.allCases) { grade in
                                Text(grade.shortLabel).tag(grade)
                            }
                        }
                        .pickerStyle(.segmented)
                        Text(appState.targetGrade.subtitle)
                            .font(.caption)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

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

                Button("Check my starting score (2 mins)") {
                    appState.examDate = hasExamDate ? chosenDate : nil
                    runDiagnostic = true
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())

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
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(ChromaticlyColor.sageMastery)
                .padding(.top, 2)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
