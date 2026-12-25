import MusicTheoryCore
import NotationKit
import SwiftUI

public struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var step = 0
    @State private var hasExamDate = true
    @State private var chosenDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
    @State private var wantsReminders = false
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
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .safeAreaInset(edge: .bottom) {
                bottomActionBar
                    .padding(.horizontal, ChromaticlySpacing.screenPadding)
                    .padding(.top, 12)
                    .padding(.bottom, 10)
                    .background(ChromaticlyColor.alabasterCanvas)
            }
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
        VStack(spacing: 20) {
            ZStack {
                ManuscriptStaffLines(opacity: 0.08, lineSpacing: 11)
                    .frame(height: 84)
                ClefMedallion(glyph: SMuFLGlyph.gClef, size: 80)
            }
            .padding(.top, 8)

            VStack(spacing: 8) {
                Text("GRADES 1–5 · 75 MARKS")
                    .font(.caption.weight(.bold))
                    .tracking(1.2)
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.08), in: Capsule())

                Text("Chromaticly")
                    .font(.system(.largeTitle, design: .serif, weight: .bold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Text("Calm, focused preparation for ABRSM Music Theory Grades 1–5.")
                    .font(.body)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            miniReadinessPreview

            AlabasterCard(showStaffWatermark: true) {
                VStack(alignment: .leading, spacing: 12) {
                    highlight("Step-by-step practice tailored to Grades 1–5")
                    highlight("Guided hints that highlight what you missed on the stave")
                    highlight("Smart pacing toward your exam date with zero ads or tracking")
                }
            }
        }
    }

    private var miniReadinessPreview: some View {
        AlabasterCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Sample readiness view")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Spacer()
                    Text("58 / 75 · PASS")
                        .font(.caption2.monospacedDigit().bold())
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(ChromaticlyColor.cobaltAccent.opacity(0.09), in: Capsule())
                }
                miniPreviewRow("Keys & Scales", value: "9 / 15", progress: 0.60, tint: ChromaticlyColor.amberAttention)
                miniPreviewRow("Rhythm", value: "8 / 10", progress: 0.80, tint: ChromaticlyColor.sageMastery)
                miniPreviewRow("Pitch & Transposition", value: "8 / 10", progress: 0.80, tint: ChromaticlyColor.sageMastery)
            }
        }
    }

    private func miniPreviewRow(_ title: String, value: String, progress: CGFloat, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                Text(value)
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(ChromaticlyColor.hairline)
                    Capsule().fill(tint).frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 5)
        }
    }

    private var setupStep: some View {
        @Bindable var state = appState
        return VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
            Button {
                withAnimation(.snappy) { step = 0 }
            } label: {
                Label("Welcome", systemImage: ChromaticlyIcon.chevronLeft)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
            }
            .buttonStyle(.plain)

            Text("Set your exam target")
                .font(.system(.title, design: .serif, weight: .bold))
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
                    HStack {
                        Text("Terminology")
                        Spacer()
                        Picker("Terminology", selection: $state.terminology) {
                            Text("UK (crotchet, minim)").tag(TerminologyStandard.uk)
                            Text("US (quarter, half)").tag(TerminologyStandard.us)
                        }
                        .labelsHidden()
                    }
                    Divider()
                    Toggle("Calm daily reminders (6:00 PM)", isOn: $wantsReminders)
                }
            }

            AlabasterCard(showStaffWatermark: true) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Your study plan preview")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    Text("\(appState.targetGrade.title) · \(appState.terminology == .uk ? "UK terms (crotchet, minim, bar)" : "US terms (quarter, half, measure)")")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Text(hasExamDate
                         ? "Daily pacing tuned toward \(chosenDate.formatted(date: .abbreviated, time: .omitted))."
                         : "Calm self-paced weekly sessions with no countdown pressure.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }
        }
    }

    @ViewBuilder
    private var bottomActionBar: some View {
        if step == 0 {
            VStack(spacing: 8) {
                Button("Get Started") {
                    withAnimation(.snappy) { step = 1 }
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())

                Text("Aligned to ABRSM Music Theory Grades 1–5. Independent app, not affiliated with ABRSM.")
                    .font(.caption2)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .multilineTextAlignment(.center)
            }
        } else {
            VStack(spacing: 10) {
                Button("Check my starting score (2 mins)") {
                    appState.examDate = hasExamDate ? chosenDate : nil
                    if wantsReminders {
                        Task {
                            let granted = await StudyNotificationManager.shared.requestAuthorization()
                            appState.remindersEnabled = granted
                        }
                    }
                    runDiagnostic = true
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())

                Button("Skip for now") {
                    appState.examDate = hasExamDate ? chosenDate : nil
                    if wantsReminders {
                        Task {
                            let granted = await StudyNotificationManager.shared.requestAuthorization()
                            appState.remindersEnabled = granted
                        }
                    }
                    appState.hasCompletedOnboarding = true
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                .frame(maxWidth: .infinity, minHeight: 36)
            }
        }
    }

    private func highlight(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: ChromaticlyIcon.masteryCheck)
                .foregroundStyle(ChromaticlyColor.sageMastery)
                .padding(.top, 2)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
