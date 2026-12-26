import AudioKitEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Real 2-step visual micro-lesson backed by `Grade5Lesson.teach` & bespoke `StudyGuideExamples`.
public struct MicroLessonView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(AppState.self) private var appState

    let lesson: Grade5Lesson
    let startsDrillOnFinish: Bool

    @State private var step = 0
    @State private var exampleIndex = 0
    @State private var foundationLesson: Grade5Lesson?
    @State private var drillPlan: [ReviewTarget]?
    @State private var drillSeedOffset: UInt64 = 1

    public init(lesson: Grade5Lesson, startsDrillOnFinish: Bool = true) {
        self.lesson = lesson
        self.startsDrillOnFinish = startsDrillOnFinish
    }

    private var localizedLessonTitle: String {
        appState.terminology.localize(lesson.title)
    }

    private var visualExamples: [GuideVisualExample] {
        StudyGuideExamples.examples(for: lesson)
    }

    private var tipExample: GuideVisualExample {
        StudyGuideExamples.tipExample(for: lesson)
    }

    private var priorGradeGuide: Grade5Lesson? {
        guard lesson.grade.rawValue > 1,
              let prevGrade = ExamGrade(rawValue: lesson.grade.rawValue - 1) else {
            return nil
        }
        return CurriculumStore.shared.lessons(for: lesson.section, grade: prevGrade).first
    }

    public var body: some View {
        let examples = visualExamples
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
                        examTipCard(tip: tipExample)

                        if let prior = priorGradeGuide {
                            AlabasterCard {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Foundation refresher")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    Button {
                                        AudioTheoryPlayer.shared.stop()
                                        foundationLesson = prior
                                    } label: {
                                        HStack(spacing: 10) {
                                            GradeBadgePill(grade: prior.grade)
                                            Text(appState.terminology.localize(prior.title))
                                                .font(.subheadline.weight(.medium))
                                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                                                .multilineTextAlignment(.leading)
                                                .fixedSize(horizontal: false, vertical: true)
                                            Spacer()
                                            Image(systemName: ChromaticlyIcon.chevronRight)
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.6))
                                        }
                                        .frame(minHeight: 44)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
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
            .sheet(item: $foundationLesson) { prior in
                MicroLessonView(lesson: prior, startsDrillOnFinish: false)
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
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

    private func workedExampleCard(examples: [GuideVisualExample], activeIndex: Int) -> some View {
        let example = examples[activeIndex]
        let stave = example.stave
        let isCompact = horizontalSizeClass != .regular
        let staveHeight = StaveView.recommendedHeight(for: stave, compactWidth: isCompact)

        return AlabasterCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(L(examples.count > 1 ? "Worked examples" : "Worked example"))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    Spacer()
                    if stave.hasPlayableAudio {
                        Button {
                            AudioTheoryPlayer.shared.play(score: stave)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: ChromaticlyIcon.audioPlay)
                                Text(String(format: L("Hear on %@"), L(stave.instrumentProgram)))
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
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(0..<examples.count, id: \.self) { idx in
                                let selected = idx == activeIndex
                                Button {
                                    AudioTheoryPlayer.shared.stop()
                                    withAnimation(.snappy) { exampleIndex = idx }
                                } label: {
                                    Text(appState.terminology.localize(examples[idx].title))
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(selected ? .white : ChromaticlyColor.inkSecondary)
                                        .padding(.horizontal, 12)
                                        .frame(minHeight: 34)
                                        .background(selected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterCanvas, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Text(appState.terminology.localize(example.caption))
                    .font(.subheadline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                StaveView(score: stave, showDiagnosticHighlight: true, minHeight: 112, showFinalBarline: true)
                    .frame(height: staveHeight)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: ChromaticlyIcon.masteryCheck)
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                        .padding(.top, 2)
                    FormattedChordText(
                        text: appState.terminology.localize(example.takeaway),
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
            }
        }
    }

    private func examTipCard(tip: GuideVisualExample) -> some View {
        let stave = tip.stave
        let isCompact = horizontalSizeClass != .regular
        let staveHeight = StaveView.recommendedHeight(for: stave, compactWidth: isCompact)

        return AlabasterCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Label("Exam tip", systemImage: ChromaticlyIcon.hintActive)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.amberAttention)
                    Spacer()
                    if stave.hasPlayableAudio {
                        Button {
                            AudioTheoryPlayer.shared.play(score: stave)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: ChromaticlyIcon.audioPlay)
                                Text(String(format: L("Hear on %@"), L(stave.instrumentProgram)))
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

                formattedText(lesson.teach.smartTip)
                    .font(.body)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                StaveView(score: stave, showDiagnosticHighlight: true, minHeight: 112, showFinalBarline: true)
                    .frame(height: staveHeight)

                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: ChromaticlyIcon.hintActive)
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.amberAttention)
                        .padding(.top, 2)
                    FormattedChordText(
                        text: appState.terminology.localize(tip.takeaway),
                        baseFont: .caption.weight(.semibold),
                        chordScale: .caption,
                        accentPositionColor: ChromaticlyColor.amberAttention
                    )
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(ChromaticlyColor.amberAttention.opacity(0.11), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(ChromaticlyColor.amberAttention.opacity(0.28), lineWidth: 1)
                )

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
                    AudioTheoryPlayer.shared.stop()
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
