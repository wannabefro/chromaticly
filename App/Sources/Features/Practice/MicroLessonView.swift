import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Real 2-step visual micro-lesson backed by `Grade5Lesson.teach`, leading into a targeted drill on the lesson's atoms.
public struct MicroLessonView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    let lesson: Grade5Lesson
    let startsDrillOnFinish: Bool

    @State private var step = 0
    @State private var drillPlan: [ReviewTarget]?
    @State private var drillSeedOffset: UInt64 = 1

    public init(lesson: Grade5Lesson, startsDrillOnFinish: Bool = true) {
        self.lesson = lesson
        self.startsDrillOnFinish = startsDrillOnFinish
    }

    private var workedExample: ExerciseQuestion? {
        guard let firstAtom = lesson.atoms.first else { return nil }
        return Grade5QuestionGenerator.generate(forAtomID: firstAtom, grade: appState.targetGrade, seed: 1)
            .applying(terminology: appState.terminology)
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    stepPills

                    if step == 0 {
                        AlabasterCard(showStaffWatermark: true) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(lesson.teach.concept.title)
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

                        if let example = workedExample, let stave = example.stave {
                            AlabasterCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Worked example")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    Text(example.prompt)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    StaveView(score: stave, minHeight: 120)
                                        .frame(height: 128)
                                    Text("Answer: \(example.correctAnswer)")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.sageMastery)
                                }
                            }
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
                            withAnimation(.snappy) { step = 1 }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else if startsDrillOnFinish {
                        Button("Try 4 questions") {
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
                        Button("Got it") { dismiss() }
                            .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
                .background(ChromaticlyColor.alabasterCanvas)
            }
            .navigationTitle(lesson.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            .fullScreenCover(isPresented: Binding(
                get: { drillPlan != nil },
                set: { if !$0 { drillPlan = nil } }
            ), onDismiss: { dismiss() }) {
                if let plan = drillPlan {
                    ActiveDrillView(
                        title: lesson.title,
                        plan: plan,
                        grade: appState.targetGrade,
                        seedOffset: drillSeedOffset,
                        countsTowardDailyLimit: false
                    )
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
        let labels = ["1. Rule", "2. Tip"]
        return HStack(spacing: 8) {
            ForEach(0..<labels.count, id: \.self) { idx in
                let active = step == idx
                Button {
                    withAnimation(.snappy) { step = idx }
                } label: {
                    Text(labels[idx])
                        .font(.caption.weight(.bold))
                        .foregroundStyle(active ? .white : ChromaticlyColor.inkSecondary)
                        .padding(.horizontal, 12)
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
