import AudioKitEngine
import CoachingEngine
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Screen 2: Active Drill & Micro-Socratic Error Recovery (Apple Intelligence + Deterministic Fallback)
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

    private let coachingEngine = CoachingEngine()

    public init(title: String, sections: [Grade5Section], seedOffset: UInt64 = 100) {
        self.title = title
        self.questions = sections.enumerated().map { idx, section in
            Grade5QuestionGenerator.generate(
                section: section,
                seed: seedOffset + UInt64(idx) * 17 + UInt64(Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 1000))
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
                    notationAndPromptCard(for: question)
                } secondary: {
                    VStack(spacing: ChromaticlySpacing.sectionGap) {
                        optionsGrid(for: question)
                        if let coaching, let sel = selectedIndex, sel != question.correctIndex {
                            socraticCard(coaching, question: question, selectedIdx: sel)
                        }
                        if selectedIndex != nil {
                            Button {
                                advance()
                            } label: {
                                Text(currentIndex + 1 == questions.count ? "Finish session" : "Continue")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 50)
                                    .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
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
                        .frame(width: 36, height: 36)
                        .background(ChromaticlyColor.cardWhite, in: Circle())
                        .overlay(Circle().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
                }
                .buttonStyle(.plain)

                Spacer()
                Text("\(question.section.title) · Question \(currentIndex + 1) of \(questions.count)")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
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

                if let stave = question.stave {
                    let isWrong = selectedIndex != nil && selectedIndex != question.correctIndex
                    StaveView(score: stave, showDiagnosticHighlight: isWrong)
                        .frame(height: 155)

                    let audiationLocked = appState.audiationLockEnabled && selectedIndex == nil
                    Button {
                        AudioTheoryPlayer.shared.play(score: stave)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: audiationLocked ? "ear" : "waveform")
                            Text(audiationLocked ? "Audiation Lock active" : "Listen on \(stave.instrumentProgram)")
                        }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(audiationLocked ? ChromaticlyColor.inkSecondary : ChromaticlyColor.cobaltAccent)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(ChromaticlyColor.alabasterCanvas, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(audiationLocked)
                }
            }
        }
    }

    private func optionsGrid(for question: ExerciseQuestion) -> some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: columns, spacing: 12) {
            ForEach(Array(question.options.enumerated()), id: \.offset) { idx, option in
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

                Button {
                    submitAnswer(idx, for: question)
                } label: {
                    HStack {
                        Text(option)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(
                                isRevealed && isSelected && !isCorrect
                                    ? ChromaticlyColor.coralError
                                    : ChromaticlyColor.inkPrimary
                            )
                            .multilineTextAlignment(.leading)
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
                    .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                    .background(fillColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: isSelected || (isRevealed && isCorrect) ? 1.8 : 1)
                    )
                }
                .buttonStyle(.plain)
                .disabled(selectedIndex != nil)
            }
        }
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
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundStyle(ChromaticlyColor.sageMastery)
            Text("Review complete")
                .font(.title2.bold())
                .foregroundStyle(ChromaticlyColor.inkPrimary)
            Text("\(scoreCount) of \(questions.count) correct — your Readiness Dashboard is updated.")
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
                .multilineTextAlignment(.center)
            Button {
                appState.completeSession()
                dismiss()
            } label: {
                Text("Back to Today")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
                    .background(ChromaticlyColor.cobaltAccent, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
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
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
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
}
