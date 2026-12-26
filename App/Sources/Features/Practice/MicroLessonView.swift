import AudioKitEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Real 2-step visual micro-lesson backed by `Grade5Lesson.teach`, with multi-example switcher & targeted drill.
public struct MicroLessonView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(AppState.self) private var appState

    let lesson: Grade5Lesson
    let startsDrillOnFinish: Bool

    @State private var step = 0
    @State private var exampleIndex = 0
    @State private var drillPlan: [ReviewTarget]?
    @State private var drillSeedOffset: UInt64 = 1

    public init(lesson: Grade5Lesson, startsDrillOnFinish: Bool = true) {
        self.lesson = lesson
        self.startsDrillOnFinish = startsDrillOnFinish
    }

    private var localizedLessonTitle: String {
        appState.terminology.localize(lesson.title)
    }

    /// Generates up to 3 distinct worked examples spread across the lesson's atoms (using the lesson's own grade).
    private var workedExamples: [ExerciseQuestion] {
        guard !lesson.atoms.isEmpty else { return [] }
        let selectedAtoms: [(String, UInt64)] = {
            if lesson.atoms.count >= 3 {
                let last = lesson.atoms.count - 1
                let mid = last / 2
                return [(lesson.atoms[0], 1), (lesson.atoms[mid], 5), (lesson.atoms[last], 11)]
            } else if lesson.atoms.count == 2 {
                return [(lesson.atoms[0], 1), (lesson.atoms[1], 5), (lesson.atoms[0], 11)]
            } else {
                return [(lesson.atoms[0], 1), (lesson.atoms[0], 7), (lesson.atoms[0], 13)]
            }
        }()

        var results: [ExerciseQuestion] = []
        var seenKeys = Set<String>()
        for (atomID, seed) in selectedAtoms {
            let q = Grade5QuestionGenerator.generate(forAtomID: atomID, grade: lesson.grade, seed: seed)
                .applying(terminology: appState.terminology)
            let key = "\(q.prompt)|\(q.correctAnswer)"
            if seenKeys.insert(key).inserted {
                results.append(q)
            }
        }
        return results
    }

    public var body: some View {
        let examples = workedExamples
        let clampedExampleIndex = examples.isEmpty ? 0 : min(exampleIndex, examples.count - 1)

        return NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text(String(format: L("Grade %d · %@"), lesson.grade.rawValue, L(lesson.section.title)))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(ChromaticlyColor.cardWhite, in: Capsule())
                        .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))

                    stepPills

                    if step == 0 {
                        AlabasterCard(showStaffWatermark: true) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(appState.terminology.localize(lesson.teach.concept.title))
                                    .font(.system(.title3, design: .serif, weight: .bold))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                formattedText(lesson.teach.concept.body)
                                    .font(.body)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .fixedSize(horizontal: false, vertical: true)

                                if !lesson.teach.objectives.isEmpty {
                                    Divider()
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("What you'll learn")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                                        ForEach(lesson.teach.objectives, id: \.self) { obj in
                                            HStack(alignment: .top, spacing: 8) {
                                                Image(systemName: ChromaticlyIcon.masteryCheck)
                                                    .font(.caption)
                                                    .foregroundStyle(ChromaticlyColor.sageMastery)
                                                    .padding(.top, 3)
                                                formattedText(obj)
                                                    .font(.subheadline)
                                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        if !examples.isEmpty {
                            workedExampleCard(examples: examples, activeIndex: clampedExampleIndex)
                        }
                    } else {
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Exam tip", systemImage: ChromaticlyIcon.hintActive)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.amberAttention)
                                formattedText(lesson.teach.smartTip)
                                    .font(.body)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .fixedSize(horizontal: false, vertical: true)

                                if let fact = lesson.teach.didYouKnow, !fact.isEmpty {
                                    Divider()
                                    formattedText(fact)
                                        .font(.subheadline)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    if step == 0 {
                        Button("Next: Exam tip") {
                            AudioTheoryPlayer.shared.stop()
                            withAnimation(.snappy) { step = 1 }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else if startsDrillOnFinish {
                        Button("Try 4 questions") {
                            AudioTheoryPlayer.shared.stop()
                            drillSeedOffset = UInt64.random(in: 1...999_999)
                            let atoms = lesson.atoms
                            let targets: [ReviewTarget] = (0..<4).map { idx in
                                let atomID = atoms.isEmpty ? nil : atoms[idx % atoms.count]
                                return ReviewTarget(section: lesson.section, atomID: atomID)
                            }
                            drillPlan = targets
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else {
                        Button("Got it") {
                            AudioTheoryPlayer.shared.stop()
                            dismiss()
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
                .background(ChromaticlyColor.alabasterCanvas)
            }
            .navigationTitle(localizedLessonTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        AudioTheoryPlayer.shared.stop()
                        dismiss()
                    }
                }
            }
            .onDisappear {
                AudioTheoryPlayer.shared.stop()
            }
            .fullScreenCover(isPresented: Binding(
                get: { drillPlan != nil },
                set: { if !$0 { drillPlan = nil } }
            ), onDismiss: { dismiss() }) {
                if let plan = drillPlan {
                    ActiveDrillView(
                        title: localizedLessonTitle,
                        plan: plan,
                        grade: lesson.grade,
                        seedOffset: drillSeedOffset,
                        countsTowardDailyLimit: false
                    )
                }
            }
        }
    }

    private func workedExampleCard(examples: [ExerciseQuestion], activeIndex: Int) -> some View {
        let example = examples[activeIndex]
        let displayStave: StaveScore? = {
            if let direct = example.stave { return direct }
            if let optionStaves = example.optionStaves,
               optionStaves.indices.contains(example.correctIndex) {
                return optionStaves[example.correctIndex]
            }
            return nil
        }()
        let isCompact = horizontalSizeClass != .regular
        let explanation = example.baseExplanation

        return AlabasterCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(L(examples.count > 1 ? "Worked examples" : "Worked example"))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    Spacer()
                    if let displayStave, displayStave.hasPlayableAudio {
                        Button {
                            AudioTheoryPlayer.shared.play(score: displayStave)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: ChromaticlyIcon.audioPlay)
                                Text(String(format: L("Hear on %@"), L(displayStave.instrumentProgram)))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 36)
                            .chromaticlyGlassPill()
                        }
                        .buttonStyle(.plain)
                    }
                }

                if examples.count > 1 {
                    HStack(spacing: 6) {
                        ForEach(0..<examples.count, id: \.self) { idx in
                            let selected = idx == activeIndex
                            Button {
                                AudioTheoryPlayer.shared.stop()
                                withAnimation(.snappy) { exampleIndex = idx }
                            } label: {
                                Text(String(format: L("Example %d"), idx + 1))
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(selected ? .white : ChromaticlyColor.inkSecondary)
                                    .padding(.horizontal, 11)
                                    .frame(minHeight: 32)
                                    .background(selected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterCanvas, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer()
                    }
                }

                Text(example.prompt)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                if let displayStave {
                    StaveView(score: displayStave, minHeight: 110)
                        .frame(height: StaveView.recommendedHeight(for: displayStave, compactWidth: isCompact))
                }

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: ChromaticlyIcon.masteryCheck)
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                        .padding(.top, 2)
                    FormattedChordText(
                        text: "Answer: \(example.correctAnswer)",
                        baseFont: .caption.weight(.semibold),
                        chordScale: .caption,
                        accentPositionColor: ChromaticlyColor.sageMastery
                    )
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ChromaticlyColor.sageMastery.opacity(0.11), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(ChromaticlyColor.sageMastery.opacity(0.28), lineWidth: 1)
                )

                if !explanation.isEmpty {
                    FormattedChordText(
                        text: explanation,
                        baseFont: .caption,
                        chordScale: .caption,
                        accentPositionColor: ChromaticlyColor.cobaltAccent
                    )
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func formattedText(_ raw: String) -> Text {
        let localized = appState.terminology.localize(raw)
        if let attr = try? AttributedString(
            markdown: localized,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        ) {
            return Text(attr)
        }
        return Text(localized)
    }

    private var stepPills: some View {
        let labels = ["1. Rule", "2. Exam tip"]
        return HStack(spacing: 8) {
            ForEach(0..<labels.count, id: \.self) { idx in
                let active = step == idx
                Button {
                    withAnimation(.snappy) { step = idx }
                } label: {
                    Text(LocalizedStringKey(labels[idx]))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(active ? .white : ChromaticlyColor.inkSecondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .frame(minHeight: 38)
                        .background(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                        .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: active ? 0 : 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }
}
