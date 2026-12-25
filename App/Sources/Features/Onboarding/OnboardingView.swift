import MusicTheoryCore
import NotationKit
import SwiftUI

public struct OnboardingView: View {
    @Environment(AppState.self) private var appState
    @State private var step = 0
    @State private var pacePreset: PacePreset = .oneMonth
    @State private var chosenDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? Date()
    @State private var wantsReminders = false
    @State private var runDiagnostic = false

    private enum PacePreset: String, CaseIterable, Identifiable {
        case oneMonth = "1 month"
        case threeMonths = "3 months"
        case custom = "Custom"
        case selfPaced = "Self-paced"
        var id: String { rawValue }
    }

    private var hasExamDate: Bool {
        pacePreset != .selfPaced
    }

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
                miniPreviewRow("Keys and scales", value: "9 / 15", progress: 0.60, tint: ChromaticlyColor.amberAttention)
                miniPreviewRow("Rhythm", value: "8 / 10", progress: 0.80, tint: ChromaticlyColor.sageMastery)
                miniPreviewRow("Pitch and transposition", value: "8 / 10", progress: 0.80, tint: ChromaticlyColor.sageMastery)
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
        let chips = topicChips(for: appState.targetGrade)
        let durationLabel = appState.targetGrade.rawValue <= 3 ? "90 mins" : "2 hrs"

        return VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
            HStack {
                Button {
                    withAnimation(.snappy) { step = 0 }
                } label: {
                    Image(systemName: ChromaticlyIcon.chevronLeft)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .frame(width: 44, height: 44)
                        .chromaticlyGlassCircle()
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back to welcome")

                Spacer()

                Text("Step 2 of 2")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(ChromaticlyColor.alabasterMuted, in: Capsule())
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("Set your exam target")
                    .font(.system(.title, design: .serif, weight: .bold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Text("Choose your grade and pace. You can change this anytime.")
                    .font(.subheadline)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            AlabasterCard {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        ForEach(ExamGrade.allCases) { grade in
                            let isSelected = appState.targetGrade == grade
                            Button {
                                ChromaticlyHaptics.tap()
                                appState.targetGrade = grade
                            } label: {
                                Text(grade.shortLabel)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(isSelected ? .white : ChromaticlyColor.inkPrimary)
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .background(
                                        isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterMuted,
                                        in: Capsule()
                                    )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(grade.title)
                        }
                    }

                    Divider()

                    HStack(alignment: .firstTextBaseline) {
                        Text(appState.targetGrade.title)
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Spacer()
                        Text("75 marks · \(durationLabel)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                    }

                    ChromaticlyFlowLayout(spacing: 8) {
                        ForEach(chips, id: \.self) { chip in
                            Text(chip)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(ChromaticlyColor.alabasterMuted, in: Capsule())
                        }
                    }
                }
            }

            AlabasterCard {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Exam date")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            Spacer()
                            if hasExamDate {
                                DatePicker("Exam date", selection: $chosenDate, in: Date()..., displayedComponents: .date)
                                    .labelsHidden()
                                    .datePickerStyle(.compact)
                                    .onChange(of: chosenDate) { _, _ in
                                        if pacePreset != .custom {
                                            pacePreset = .custom
                                        }
                                    }
                            } else {
                                Text("No deadline")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                        }

                        ChromaticlyFlowLayout(spacing: 8) {
                            ForEach(PacePreset.allCases) { preset in
                                let isOn = pacePreset == preset
                                Button {
                                    ChromaticlyHaptics.tap()
                                    pacePreset = preset
                                    switch preset {
                                    case .oneMonth:
                                        chosenDate = Calendar.current.date(byAdding: .day, value: 28, to: Date()) ?? chosenDate
                                    case .threeMonths:
                                        chosenDate = Calendar.current.date(byAdding: .day, value: 90, to: Date()) ?? chosenDate
                                    case .custom, .selfPaced:
                                        break
                                    }
                                } label: {
                                    Text(preset.rawValue)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(isOn ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.inkSecondary)
                                        .padding(.horizontal, 11)
                                        .frame(minHeight: 34)
                                        .background(
                                            isOn ? ChromaticlyColor.cobaltAccent.opacity(0.11) : ChromaticlyColor.alabasterMuted,
                                            in: Capsule()
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Divider()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notation terms")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Picker("Notation terms", selection: $state.terminology) {
                            Text("UK · Crotchet").tag(TerminologyStandard.uk)
                            Text("US · Quarter").tag(TerminologyStandard.us)
                        }
                        .pickerStyle(.segmented)
                    }

                    Divider()

                    Toggle("6:00 PM calm reminder", isOn: $wantsReminders)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                }
            }
        }
    }

    private func topicChips(for grade: ExamGrade) -> [String] {
        switch grade {
        case .grade1: ["Treble & bass", "C, G, D, F major", "Simple time"]
        case .grade2: ["Triplets", "A, B♭, E♭ major", "A, E, D minor"]
        case .grade3: ["Compound time", "Octave transposition", "M / m / P intervals"]
        case .grade4: ["Alto clef", "5♯ / 5♭", "Primary triads"]
        case .grade5: ["Tenor clef", "6♯ / 6♭", "Cadences & chords"]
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
            VStack(spacing: 6) {
                Button("Check my starting score · 2 min") {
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
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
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
