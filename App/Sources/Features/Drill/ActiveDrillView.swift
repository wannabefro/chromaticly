import AudioKitEngine
import CoachingEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Screen 2: Active Drill & Micro-Socratic Error Recovery (Apple Intelligence + Deterministic Fallback)
/// Includes Worked-Example "Teach" cards for unseen atoms, Foundation Repair badges, and Generative Note Production.
public struct ActiveDrillView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    let title: String
    let questions: [ExerciseQuestion]

    @State private var currentIndex = 0
    @State private var selectedIndex: Int?
    @State private var coaching: SocraticCoachingResponse?
    @State private var chipFollowUpText: String?
    @State private var scoreCount = 0
    @State private var isFinished = false
    @State private var showTeachCard = false

    private let coachingEngine = CoachingEngine()

    public init(title: String, sections: [Grade5Section], grade: ExamGrade = .grade5, seedOffset: UInt64 = 100) {
        self.title = title
        let base = UInt64(Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 1000))
        self.questions = sections.enumerated().map { idx, section in
            Grade5QuestionGenerator.generate(
                section: section,
                grade: grade,
                seed: seedOffset + UInt64(idx) * 17 + base
            )
        }
    }

    public init(title: String, plan: [ReviewTarget], grade: ExamGrade = .grade5, seedOffset: UInt64 = 200) {
        self.title = title
        let base = UInt64(Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 1000))
        self.questions = plan.enumerated().map { idx, target in
            let seed = seedOffset + UInt64(idx) * 17 + base
            if let atomID = target.atomID, grade == .grade5 {
                return Grade5QuestionGenerator.generate(
                    forAtomID: atomID,
                    grade: grade,
                    seed: seed,
                    isFoundationRepair: target.isFoundationRepair,
                    pedagogicalReason: target.reason
                )
            }
            return Grade5QuestionGenerator.generate(
                section: target.section,
                grade: grade,
                seed: seed,
                includeFoundationRepair: target.isFoundationRepair,
                pedagogicalReason: target.reason
            )
        }
    }

    public var body: some View {
        NavigationStack {
            Group {
                if isFinished {
                    sessionCompleteView
                } else if currentIndex < questions.count {
                    drillBody(for: questions[currentIndex])
                }
            }
            .background(ChromaticlyColor.alabasterCanvas)
        }
    }

    @ViewBuilder
    private func drillBody(for question: ExerciseQuestion) -> some View {
        ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                topProgressHeader(for: question)

                DuoAdaptiveSplitView {
                    VStack(spacing: ChromaticlySpacing.sectionGap) {
                        if let reason = question.pedagogicalReason {
                            HStack(spacing: 6) {
                                Image(systemName: question.isFoundationRepair ? "wrench.and.screwdriver.fill" : "arrow.triangle.2.circlepath")
                                    .font(.caption)
                                Text(reason)
                                    .font(.caption.weight(.semibold))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(question.isFoundationRepair ? ChromaticlyColor.amberAttention : ChromaticlyColor.cobaltAccent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                (question.isFoundationRepair ? ChromaticlyColor.amberAttention : ChromaticlyColor.cobaltAccent).opacity(0.10),
                                in: Capsule()
                            )
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }

                        if let lesson = CurriculumStore.shared.lesson(containingAtom: question.atomID),
                           !appState.hasSeenAtom(question.atomID) {
                            workedExampleBanner(lesson)
                        }

                        notationAndPromptCard(for: question)
                    }
                } secondary: {
                    VStack(spacing: ChromaticlySpacing.sectionGap) {
                        if question.interactionMode == .noteLetterProduction {
                            noteLetterProductionStrip(for: question)
                        } else {
                            optionsGrid(for: question)
                        }
                        if let coaching, let sel = selectedIndex, sel != question.correctIndex {
                            socraticCard(coaching, question: question, selectedIdx: sel)
                        }
                        if selectedIndex != nil {
                            Button(currentIndex + 1 == questions.count ? "Finish session" : "Continue") {
                                advance()
                            }
                            .buttonStyle(ChromaticlyPrimaryButtonStyle())
                        }
                    }
                }
                .id(question.id)
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
    }

    private func topProgressHeader(for question: ExerciseQuestion) -> some View {
        VStack(spacing: 10) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .frame(width: 44, height: 44)
                        .chromaticlyGlassCircle()
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Close drill")

                Spacer()
                Text("\(question.section.title) · \(currentIndex + 1) of \(questions.count)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }

            GeometryReader { geo in
                let fraction = CGFloat(currentIndex + 1) / CGFloat(max(1, questions.count))
                ZStack(alignment: .leading) {
                    Capsule().fill(ChromaticlyColor.hairline)
                    Capsule()
                        .fill(ChromaticlyColor.cobaltAccent)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 5)
        }
    }

    private func notationAndPromptCard(for question: ExerciseQuestion) -> some View {
        AlabasterCard {
            VStack(spacing: 14) {
                Text(question.prompt)
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                if let stave = question.stave {
                    let isWrong = selectedIndex != nil && selectedIndex != question.correctIndex
                    StaveView(score: stave, showDiagnosticHighlight: isWrong)
                        .frame(height: 155)

                    if stave.hasPlayableAudio {
                        let audiationLocked = appState.audiationLockEnabled && selectedIndex == nil
                        Button {
                            AudioTheoryPlayer.shared.play(score: stave)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: audiationLocked ? "ear" : "waveform")
                                Text(audiationLocked ? "Hear after answering" : "Hear on \(stave.instrumentProgram)")
                            }
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(audiationLocked ? ChromaticlyColor.inkSecondary : ChromaticlyColor.cobaltAccent)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .chromaticlyGlassPill()
                        }
                        .buttonStyle(.plain)
                        .disabled(audiationLocked)
                    }
                }
            }
        }
    }

    private func workedExampleBanner(_ lesson: Grade5Lesson) -> some View {
        AlabasterCard {
            VStack(alignment: .leading, spacing: 8) {
                Button {
                    withAnimation(.snappy) {
                        showTeachCard.toggle()
                    }
                } label: {
                    HStack {
                        Label("Quick guide · \(lesson.title)", systemImage: "lightbulb.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        Image(systemName: showTeachCard ? "chevron.up" : "chevron.down")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                    }
                }
                .buttonStyle(.plain)

                if showTeachCard {
                    Text(lesson.teach.concept.body)
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Tip: \(lesson.teach.smartTip)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                }
            }
        }
    }

    private func noteLetterProductionStrip(for question: ExerciseQuestion) -> some View {
        AlabasterCard {
            VStack(alignment: .leading, spacing: 10) {
                Text("Produce the note name")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                HStack(spacing: 6) {
                    ForEach(Array(question.options.enumerated()), id: \.offset) { idx, letter in
                        let isSelected = selectedIndex == idx
                        let isCorrect = idx == question.correctIndex
                        let isRevealed = selectedIndex != nil

                        let bg: Color = if isRevealed && isCorrect {
                            ChromaticlyColor.sageMastery
                        } else if isRevealed && isSelected && !isCorrect {
                            ChromaticlyColor.coralError
                        } else {
                            ChromaticlyColor.alabasterCanvas
                        }
                        let fg: Color = (isRevealed && (isCorrect || isSelected)) ? .white : ChromaticlyColor.inkPrimary

                        Button {
                            submitAnswer(idx, for: question)
                        } label: {
                            Text(letter)
                                .font(.headline.bold())
                                .foregroundStyle(fg)
                                .frame(maxWidth: .infinity, minHeight: 58)
                                .background(bg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(selectedIndex != nil)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func optionsGrid(for question: ExerciseQuestion) -> some View {
        let useSingleColumn = question.options.contains { $0.count > 18 }
        let optionLetters = ["A", "B", "C", "D"]
        if useSingleColumn {
            VStack(spacing: 10) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { idx, option in
                    optionButton(idx: idx, option: option, question: question, optionLetters: optionLetters)
                }
            }
        } else {
            let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { idx, option in
                    optionButton(idx: idx, option: option, question: question, optionLetters: optionLetters)
                }
            }
        }
    }

    private func optionButton(idx: Int, option: String, question: ExerciseQuestion, optionLetters: [String]) -> some View {
        let isSelected = selectedIndex == idx
        let isCorrect = idx == question.correctIndex
        let isRevealed = selectedIndex != nil

        let borderColor: Color = if !isRevealed {
            ChromaticlyColor.hairline
        } else if isCorrect {
            ChromaticlyColor.sageMastery
        } else if isSelected {
            ChromaticlyColor.coralError
        } else {
            ChromaticlyColor.hairline
        }

        let fillColor: Color = if isRevealed && isSelected && !isCorrect {
            ChromaticlyColor.coralError.opacity(0.08)
        } else if isRevealed && isCorrect {
            ChromaticlyColor.sageMastery.opacity(0.10)
        } else {
            ChromaticlyColor.cardWhite
        }

        let letterBadgeBg: Color = if isRevealed && isCorrect {
            ChromaticlyColor.sageMastery
        } else if isRevealed && isSelected && !isCorrect {
            ChromaticlyColor.coralError
        } else {
            ChromaticlyColor.alabasterMuted
        }
        let letterBadgeFg: Color = (isRevealed && (isCorrect || isSelected)) ? .white : ChromaticlyColor.inkSecondary

        return Button {
            submitAnswer(idx, for: question)
        } label: {
            HStack(spacing: 10) {
                if idx < optionLetters.count {
                    Text(optionLetters[idx])
                        .font(.caption.bold())
                        .foregroundStyle(letterBadgeFg)
                        .frame(width: 24, height: 24)
                        .background(letterBadgeBg, in: Circle())
                }
                Text(option)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(
                        isRevealed && isSelected && !isCorrect
                            ? ChromaticlyColor.coralError
                            : ChromaticlyColor.inkPrimary
                    )
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.9)
                Spacer(minLength: 4)
                if isRevealed && isSelected && !isCorrect {
                    Image(systemName: "xmark")
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.coralError)
                } else if isRevealed && isCorrect {
                    Image(systemName: "checkmark")
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .background(fillColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isSelected || (isRevealed && isCorrect) ? 1.8 : 1)
            )
        }
        .buttonStyle(.plain)
        .disabled(selectedIndex != nil)
    }

    private func socraticCard(
        _ response: SocraticCoachingResponse,
        question: ExerciseQuestion,
        selectedIdx: Int
    ) -> some View {
        AlabasterCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    Text(response.headline)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                }

                Text(chipFollowUpText ?? response.prompt)
                    .font(.subheadline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                FlowLayoutChips(chips: response.chips) { chip in
                    if let diag = question.diagnostic(forSelectedIndex: selectedIdx) {
                        Task {
                            chipFollowUpText = await coachingEngine.followUp(chip: chip, for: diag)
                        }
                    }
                }
            }
        }
    }

    private var sessionCompleteView: some View {
        let pct = questions.isEmpty ? 0 : Int((Double(scoreCount) / Double(questions.count)) * 100)
        return VStack(spacing: 20) {
            Spacer()
            ClefMedallion(glyph: SMuFLGlyph.gClef, size: 78)
            Text("Review complete")
                .font(.system(.title2, design: .serif, weight: .bold))
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            AlabasterCard(showStaffWatermark: true) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Score")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                        Text("\(scoreCount) / \(questions.count)")
                            .font(.title.monospacedDigit().bold())
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Accuracy")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                        Text("\(pct)%")
                            .font(.title.monospacedDigit().bold())
                            .foregroundStyle(pct >= 67 ? ChromaticlyColor.sageMastery : ChromaticlyColor.amberAttention)
                    }
                }
            }
            .padding(.horizontal, 12)

            Text("Your Readiness Dashboard is updated.")
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
                .multilineTextAlignment(.center)
            Button("Back to Today") {
                appState.completeSession()
                dismiss()
            }
            .buttonStyle(ChromaticlyPrimaryButtonStyle())
            .padding(.horizontal, 12)
            Spacer()
        }
        .padding()
    }

    private func submitAnswer(_ idx: Int, for question: ExerciseQuestion) {
        selectedIndex = idx
        let isCorrect = idx == question.correctIndex
        if isCorrect { scoreCount += 1 }
        appState.recordAnswer(question: question, wasCorrect: isCorrect)

        if let stave = question.stave, appState.audiationLockEnabled {
            AudioTheoryPlayer.shared.play(score: stave)
        }

        if let diag = question.diagnostic(forSelectedIndex: idx) {
            Task {
                coaching = await coachingEngine.coach(for: diag)
            }
        }
    }

    private func advance() {
        selectedIndex = nil
        coaching = nil
        chipFollowUpText = nil
        showTeachCard = false
        if currentIndex + 1 < questions.count {
            currentIndex += 1
        } else {
            isFinished = true
        }
    }
}

private struct FlowLayoutChips: View {
    let chips: [String]
    let onTap: (String) -> Void

    var body: some View {
        ChromaticlyFlowLayout(spacing: 8) {
            ForEach(chips, id: \.self) { chip in
                Button {
                    onTap(chip)
                } label: {
                    Text(chip)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(ChromaticlyColor.alabasterCanvas, in: Capsule())
                        .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
