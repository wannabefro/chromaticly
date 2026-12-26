import AudioKitEngine
import CoachingEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Focused zero-scroll Music Stand with true Socratic Retry and docked payoff drawer.
public struct ActiveDrillView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(AppState.self) private var appState

    let title: String
    let grade: ExamGrade
    let countsTowardDailyLimit: Bool
    @State private var queue: [ExerciseQuestion]
    @State private var currentIndex = 0
    @State private var eliminatedIndices: Set<Int> = []
    @State private var lastWrongIndex: Int?
    @State private var solvedIndex: Int?
    @State private var hasRevealed = false
    @State private var usedHint = false
    @State private var coaching: SocraticCoachingResponse?
    @State private var coachingTask: Task<Void, Never>?
    @State private var activeCoachingDiag: DiagnosticPayload?
    @State private var activeCoachingIncludeWrong = true
    @State private var isRephrasingHint = false
    @State private var hasRephrasedHint = false
    @State private var resolvedFeedback: ResolvedFeedback?
    @State private var activeHighlightNoteIndex: Int?
    @State private var triedPitches: [String] = []
    @State private var triedPositions: [Int] = []
    @State private var stepOutcomes: [StepOutcome] = []
    @State private var missedQuestions: [ExerciseQuestion] = []
    @State private var recheckedIDs: Set<String> = []
    @State private var initialReadiness: Grade5ReadinessSummary?
    @State private var sessionRecord: StudySessionRecord?
    @State private var firstTryCorrectCount = 0
    @State private var baseCount: Int
    @State private var teachLesson: Grade5Lesson?

    private let coachingEngine = CoachingEngine()

    private enum StepOutcome {
        case firstTry
        case retried
        case missed
    }

    private struct ResolvedFeedback: Equatable {
        let questionIndex: Int
        let isSuccess: Bool
        let answerText: String
        let explanation: String?
        let stave: StaveScore?
        let buttonTitle: String
    }

    private func performWithoutAnimation(_ updates: () -> Void) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction, updates)
    }

    public init(
        title: String,
        sections: [Grade5Section],
        grade: ExamGrade = .grade5,
        seedOffset: UInt64 = 100,
        countsTowardDailyLimit: Bool = true
    ) {
        self.title = title
        self.grade = grade
        self.countsTowardDailyLimit = countsTowardDailyLimit
        let base = UInt64(Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 1000))
        let generated = sections.enumerated().map { idx, section in
            Grade5QuestionGenerator.generate(
                section: section,
                grade: grade,
                seed: seedOffset + UInt64(idx) * 17 + base
            )
        }
        _queue = State(initialValue: generated)
        _baseCount = State(initialValue: generated.count)
    }

    public init(
        title: String,
        plan: [ReviewTarget],
        grade: ExamGrade = .grade5,
        seedOffset: UInt64 = 200,
        countsTowardDailyLimit: Bool = true
    ) {
        self.title = title
        self.grade = grade
        self.countsTowardDailyLimit = countsTowardDailyLimit
        let base = UInt64(Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 1000))
        let generated = plan.enumerated().map { idx, target in
            let seed = seedOffset + UInt64(idx) * 17 + base
            if let atomID = target.atomID {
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
        _queue = State(initialValue: generated)
        _baseCount = State(initialValue: generated.count)
    }

    public init(
        title: String,
        questions: [ExerciseQuestion],
        grade: ExamGrade = .grade5,
        countsTowardDailyLimit: Bool = false
    ) {
        self.title = title
        self.grade = grade
        self.countsTowardDailyLimit = countsTowardDailyLimit
        _queue = State(initialValue: questions)
        _baseCount = State(initialValue: questions.count)
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let record = sessionRecord {
                    DrillSessionSummaryView(
                        record: record,
                        missedCount: missedQuestions.count,
                        onReviewMissed: missedQuestions.isEmpty ? nil : { startMissedReview() },
                        onDone: { dismiss() }
                    )
                } else if currentIndex < queue.count {
                    drillBody(for: queue[currentIndex])
                } else {
                    EmptyView()
                }
            }
            .background(ChromaticlyColor.alabasterCanvas)
        }
        .onAppear {
            if initialReadiness == nil {
                initialReadiness = appState.readiness
            }
        }
        .onDisappear {
            AudioTheoryPlayer.shared.stop()
            coachingTask?.cancel()
            coachingTask = nil
        }
    }

    private func drillBody(for rawQuestion: ExerciseQuestion) -> some View {
        let question = rawQuestion.applying(terminology: appState.terminology)
        let isResolved = resolvedFeedback?.questionIndex == currentIndex
        let showDiagnostic = !eliminatedIndices.isEmpty || usedHint || hasRevealed
        let lesson = CurriculumStore.shared.lesson(containingAtom: question.atomID, grade: appState.targetGrade)

        return ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 14) {
                    Color.clear.frame(height: 0).id("drill_top")
                    topStepHeader(for: question)

                    DuoAdaptiveSplitView {
                        musicStandCard(for: question, showDiagnostic: showDiagnostic, lesson: lesson)
                    } secondary: {
                        VStack(spacing: 12) {
                            if let coaching, !isResolved {
                                SocraticRetryBanner(
                                    prompt: coaching.prompt,
                                    canReveal: !eliminatedIndices.isEmpty || usedHint,
                                    canRephrase: CoachingEngine.isOnDeviceAvailable && activeCoachingDiag != nil && !hasRephrasedHint,
                                    isRephrasing: isRephrasingHint,
                                    onRephrase: { rephraseCoaching(for: question) }
                                ) {
                                    revealAnswer(for: question)
                                }
                            }

                            if question.interactionMode == .staveNotePlacement, let target = question.staveNoteTarget {
                                InteractiveStaveNotePad(
                                    target: target,
                                    isResolved: isResolved,
                                    isSuccess: solvedIndex != nil,
                                    triedPositions: triedPositions,
                                    audiationLocked: appState.audiationLockEnabled && !isResolved
                                ) { pos in
                                    submitStaffPosition(pos, for: question)
                                }
                            } else if question.interactionMode == .pitchProduction {
                                PitchNotePickerPad(
                                    expectedPitchName: question.expectedPitchName ?? question.correctAnswer,
                                    allowDoubleAccidentals: grade.rawValue >= 4,
                                    isResolved: isResolved,
                                    triedPitches: triedPitches,
                                    audiationLocked: appState.audiationLockEnabled && !isResolved
                                ) { letter, accidental in
                                    submitPitch(letter: letter, accidental: accidental, for: question)
                                }
                            } else if let optionStaves = question.optionStaves, optionStaves.count == question.options.count {
                                VisualStaveChoicePad(
                                    optionStaves: optionStaves,
                                    optionLabels: question.options,
                                    eliminatedIndices: eliminatedIndices,
                                    solvedIndex: solvedIndex ?? (hasRevealed ? question.correctIndex : nil),
                                    revealDisabled: isResolved
                                ) { idx in
                                    submitAnswer(idx, for: question)
                                }
                            } else if BeatGroupingPad.matches(question.options) {
                                BeatGroupingPad(
                                    options: question.options,
                                    eliminatedIndices: eliminatedIndices,
                                    solvedIndex: solvedIndex ?? (hasRevealed ? question.correctIndex : nil),
                                    revealDisabled: isResolved
                                ) { idx in
                                    submitAnswer(idx, for: question)
                                }
                            } else if TimeSignaturePad.matches(question.options) {
                                TimeSignaturePad(
                                    options: question.options,
                                    eliminatedIndices: eliminatedIndices,
                                    solvedIndex: solvedIndex ?? (hasRevealed ? question.correctIndex : nil),
                                    revealDisabled: isResolved
                                ) { idx in
                                    submitAnswer(idx, for: question)
                                }
                            } else if ChordInversionPad.matches(question.options) {
                                ChordInversionPad(
                                    options: question.options,
                                    eliminatedIndices: eliminatedIndices,
                                    solvedIndex: solvedIndex ?? (hasRevealed ? question.correctIndex : nil),
                                    revealDisabled: isResolved
                                ) { idx in
                                    submitAnswer(idx, for: question)
                                }
                            } else {
                                CleanChoicePad(
                                    options: question.options,
                                    eliminatedIndices: eliminatedIndices,
                                    solvedIndex: solvedIndex ?? (hasRevealed ? question.correctIndex : nil),
                                    revealDisabled: isResolved
                                ) { idx in
                                    submitAnswer(idx, for: question)
                                }
                            }
                        }
                        .animation(nil, value: eliminatedIndices)
                        .animation(nil, value: coaching?.prompt)
                    }
                    .id("\(currentIndex)_\(question.id)")
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 10)
            }
            .onChange(of: currentIndex) { _, _ in
                performWithoutAnimation {
                    proxy.scrollTo("drill_top", anchor: .top)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let feedback = resolvedFeedback, feedback.questionIndex == currentIndex {
                DockedPayoffDrawer(
                    isSuccess: feedback.isSuccess,
                    answerText: feedback.answerText,
                    explanation: feedback.explanation,
                    stave: feedback.stave,
                    buttonTitle: feedback.buttonTitle,
                    onContinue: advance
                )
                .id("payoff_\(feedback.questionIndex)")
                .transition(.identity)
                .transaction { $0.animation = nil }
            }
        }
        .sheet(item: $teachLesson) { lesson in
            MicroLessonView(lesson: lesson, startsDrillOnFinish: false)
                .presentationDetents([.large])
                .presentationSizing(.page)
                .presentationDragIndicator(.visible)
        }
    }

    private func topStepHeader(for question: ExerciseQuestion) -> some View {
        HStack(spacing: 10) {
            Button {
                if sessionRecord == nil && !stepOutcomes.isEmpty {
                    let before = initialReadiness ?? appState.readiness
                    let after = appState.readiness
                    sessionRecord = appState.recordSession(
                        correctCount: firstTryCorrectCount,
                        totalCount: stepOutcomes.count,
                        before: before,
                        after: after,
                        countsTowardDailyLimit: countsTowardDailyLimit && stepOutcomes.count >= baseCount
                    )
                }
                AudioTheoryPlayer.shared.stop()
                dismiss()
            } label: {
                Image(systemName: ChromaticlyIcon.dismiss)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .frame(width: 44, height: 44)
                    .chromaticlyGlassCircle()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")

            HStack(spacing: 4) {
                ForEach(0..<queue.count, id: \.self) { idx in
                    Capsule()
                        .fill(segmentColor(for: idx))
                        .frame(height: 5)
                }
            }
            .frame(maxWidth: .infinity)

            Button {
                triggerHint(for: question)
            } label: {
                Image(systemName: usedHint ? ChromaticlyIcon.hintActive : ChromaticlyIcon.hint)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(usedHint ? ChromaticlyColor.amberAttention : ChromaticlyColor.inkPrimary)
                    .frame(width: 44, height: 44)
                    .chromaticlyGlassCircle()
            }
            .buttonStyle(.plain)
            .disabled(solvedIndex != nil || hasRevealed)
            .accessibilityLabel("Hint")
        }
    }

    private func musicStandCard(for question: ExerciseQuestion, showDiagnostic: Bool, lesson: Grade5Lesson?) -> some View {
        AlabasterCard {
            VStack(spacing: 14) {
                HStack(alignment: .center, spacing: 8) {
                    Text(question.section.title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(question.isFoundationRepair ? ChromaticlyColor.amberAttention : ChromaticlyColor.inkSecondary)
                    Spacer()
                    if let lesson {
                        Button {
                            teachLesson = lesson
                        } label: {
                            Text("Quick rule")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(question.prompt)
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                if let stave = question.stave {
                    let isCompact = horizontalSizeClass != .regular
                    let staveHeight = StaveView.recommendedHeight(for: stave, compactWidth: isCompact)
                    let isMultiBar = stave.barCount > 1
                    StaveView(
                        score: stave,
                        showDiagnosticHighlight: showDiagnostic,
                        highlightNoteIndex: activeHighlightNoteIndex
                    )
                    .frame(height: staveHeight)
                    .padding(.horizontal, isMultiBar ? -6 : 0)

                    if stave.hasPlayableAudio && solvedIndex == nil && !hasRevealed {
                        let audiationLocked = appState.audiationLockEnabled
                        Button {
                            AudioTheoryPlayer.shared.play(score: stave)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: audiationLocked ? ChromaticlyIcon.audioLocked : ChromaticlyIcon.audioPlay)
                                Text(audiationLocked ? "Hear after answering" : "Hear on \(stave.instrumentProgram)")
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(audiationLocked ? ChromaticlyColor.inkSecondary : ChromaticlyColor.cobaltAccent)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                            .chromaticlyGlassPill()
                        }
                        .buttonStyle(.plain)
                        .disabled(audiationLocked)
                    }
                }
            }
        }
    }

    private func segmentColor(for idx: Int) -> Color {
        if idx < stepOutcomes.count {
            switch stepOutcomes[idx] {
            case .firstTry: return ChromaticlyColor.sageMastery
            case .retried: return ChromaticlyColor.amberAttention
            case .missed: return ChromaticlyColor.coralError.opacity(0.75)
            }
        }
        if idx == currentIndex { return ChromaticlyColor.cobaltAccent }
        return ChromaticlyColor.hairline
    }

    private func requestCoaching(
        for diag: DiagnosticPayload,
        question: ExerciseQuestion,
        includeSubmittedAnswer: Bool
    ) {
        coachingTask?.cancel()
        coachingTask = nil
        activeCoachingDiag = diag
        activeCoachingIncludeWrong = includeSubmittedAnswer
        isRephrasingHint = false
        hasRephrasedHint = false
        coaching = SocraticCoachingResponse(
            headline: "Take a closer look",
            prompt: diag.socraticPrompt,
            chips: diag.reasoningChips,
            usedAppleIntelligence: false
        )
    }

    private func rephraseCoaching(for question: ExerciseQuestion) {
        guard let diag = activeCoachingDiag, !isRephrasingHint else { return }
        coachingTask?.cancel()
        let expectedID = question.id
        let expectedIndex = currentIndex
        let includeWrong = activeCoachingIncludeWrong
        isRephrasingHint = true
        coachingTask = Task {
            let response = await coachingEngine.coach(
                for: diag,
                questionPrompt: question.prompt,
                includeSubmittedAnswer: includeWrong
            )
            guard !Task.isCancelled else { return }
            guard currentIndex == expectedIndex,
                  currentIndex < queue.count,
                  queue[currentIndex].id == expectedID,
                  resolvedFeedback == nil
            else { return }
            performWithoutAnimation {
                isRephrasingHint = false
                hasRephrasedHint = true
                coaching = response
            }
        }
    }

    private func triggerHint(for question: ExerciseQuestion) {
        ChromaticlyHaptics.tap()
        performWithoutAnimation {
            usedHint = true
            let fallbackDiag = question.diagnosticsByOption.values.first
            activeHighlightNoteIndex = fallbackDiag?.highlightNoteIndex
            guard let diag = fallbackDiag else {
                coachingTask?.cancel()
                coaching = SocraticCoachingResponse(
                    headline: "Take a closer look",
                    prompt: "Check the clef, key signature, and accidentals on the stave before choosing.",
                    chips: [],
                    usedAppleIntelligence: false
                )
                return
            }
            requestCoaching(for: diag, question: question, includeSubmittedAnswer: false)
        }
    }

    private func submitAnswer(_ idx: Int, for question: ExerciseQuestion) {
        let isCorrect = idx == question.correctIndex

        if isCorrect {
            coachingTask?.cancel()
            coachingTask = nil
            ChromaticlyHaptics.success()
            let cleanFirstTry = eliminatedIndices.isEmpty && triedPitches.isEmpty && triedPositions.isEmpty && !usedHint
            let hadWrongGuess = !eliminatedIndices.isEmpty || !triedPitches.isEmpty || !triedPositions.isEmpty
            let explanation = hadWrongGuess
                ? (lastWrongIndex.flatMap { question.diagnostic(forSelectedIndex: $0)?.deterministicExplanation } ?? question.baseExplanation)
                : question.baseExplanation
            performWithoutAnimation {
                coaching = nil
                activeCoachingDiag = nil
                isRephrasingHint = false
                hasRephrasedHint = false
                solvedIndex = idx
                if cleanFirstTry && currentIndex < baseCount {
                    firstTryCorrectCount += 1
                }
                stepOutcomes.append(cleanFirstTry ? .firstTry : .retried)
                appState.recordAnswer(question: question, wasCorrect: !hadWrongGuess, usedHint: usedHint || hadWrongGuess)
                resolvedFeedback = ResolvedFeedback(
                    questionIndex: currentIndex,
                    isSuccess: true,
                    answerText: question.correctAnswer,
                    explanation: explanation,
                    stave: question.stave,
                    buttonTitle: currentIndex + 1 == queue.count ? "Finish" : "Continue"
                )
            }
            if let stave = question.stave, appState.audiationLockEnabled {
                AudioTheoryPlayer.shared.play(score: stave)
            }
            return
        }

        // True Socratic Retry: 1st miss dims only that option and keeps remaining choices live.
        ChromaticlyHaptics.retry()
        performWithoutAnimation {
            eliminatedIndices.insert(idx)
            lastWrongIndex = idx
            if eliminatedIndices.count == 1 {
                if let diag = question.diagnostic(forSelectedIndex: idx) {
                    activeHighlightNoteIndex = diag.highlightNoteIndex
                    requestCoaching(for: diag, question: question, includeSubmittedAnswer: true)
                }
            } else {
                revealAnswer(for: question)
            }
        }
    }

    private func revealAnswer(for question: ExerciseQuestion) {
        coachingTask?.cancel()
        coachingTask = nil
        let explanation = lastWrongIndex.flatMap { question.diagnostic(forSelectedIndex: $0)?.deterministicExplanation } ?? question.baseExplanation
        performWithoutAnimation {
            coaching = nil
            hasRevealed = true
            stepOutcomes.append(.missed)
            appState.recordAnswer(question: question, wasCorrect: false, usedHint: usedHint)
            if !missedQuestions.contains(where: { $0.id == question.id }) {
                missedQuestions.append(question)
            }
            if !recheckedIDs.contains(question.id), queue.count < baseCount + 2 {
                recheckedIDs.insert(question.id)
                queue.append(question)
            }
            resolvedFeedback = ResolvedFeedback(
                questionIndex: currentIndex,
                isSuccess: false,
                answerText: "Answer: \(question.correctAnswer)",
                explanation: explanation,
                stave: question.stave,
                buttonTitle: currentIndex + 1 == queue.count ? "Finish" : "Continue"
            )
        }
        if let stave = question.stave, appState.audiationLockEnabled {
            AudioTheoryPlayer.shared.play(score: stave)
        }
    }

    private func submitPitch(letter: NoteLetter, accidental: Accidental, for question: ExerciseQuestion) {
        if question.matchesPitch(letter: letter, accidental: accidental) {
            submitAnswer(question.correctIndex, for: question)
            return
        }
        let label = "\(letter.rawValue)\(accidental == .natural ? "♮" : accidental.symbol)"
        ChromaticlyHaptics.retry()
        performWithoutAnimation {
            if !triedPitches.contains(label) {
                triedPitches.append(label)
            }
            if let matched = question.optionIndex(matchingPitch: letter, accidental: accidental) {
                lastWrongIndex = matched
            }
            if triedPitches.count == 1 {
                let diag = lastWrongIndex.flatMap { question.diagnostic(forSelectedIndex: $0) }
                    ?? question.diagnosticsByOption.values.first
                if let diag {
                    activeHighlightNoteIndex = diag.highlightNoteIndex
                    requestCoaching(for: diag, question: question, includeSubmittedAnswer: true)
                }
            } else {
                revealAnswer(for: question)
            }
        }
    }

    private func submitStaffPosition(_ position: Int, for question: ExerciseQuestion) {
        guard let target = question.staveNoteTarget else { return }
        if position == target.expectedStaffPosition {
            submitAnswer(question.correctIndex, for: question)
            return
        }
        ChromaticlyHaptics.retry()
        performWithoutAnimation {
            if !triedPositions.contains(position) {
                triedPositions.append(position)
            }
            if let matched = question.optionIndex(matchingStaffPosition: position) {
                lastWrongIndex = matched
            }
            if triedPositions.count == 1 {
                let diag = lastWrongIndex.flatMap { question.diagnostic(forSelectedIndex: $0) }
                    ?? question.diagnosticsByOption.values.first
                if let diag {
                    activeHighlightNoteIndex = diag.highlightNoteIndex
                    requestCoaching(for: diag, question: question, includeSubmittedAnswer: true)
                }
            } else {
                revealAnswer(for: question)
            }
        }
    }

    private func advance() {
        AudioTheoryPlayer.shared.stop()
        coachingTask?.cancel()
        coachingTask = nil
        performWithoutAnimation {
            resolvedFeedback = nil
            eliminatedIndices = []
            triedPitches = []
            triedPositions = []
            lastWrongIndex = nil
            solvedIndex = nil
            hasRevealed = false
            usedHint = false
            coaching = nil
            activeCoachingDiag = nil
            isRephrasingHint = false
            hasRephrasedHint = false
            activeHighlightNoteIndex = nil
            if currentIndex + 1 < queue.count {
                currentIndex += 1
            } else {
                let before = initialReadiness ?? appState.readiness
                let after = appState.readiness
                sessionRecord = appState.recordSession(
                    correctCount: firstTryCorrectCount,
                    totalCount: baseCount,
                    before: before,
                    after: after,
                    countsTowardDailyLimit: countsTowardDailyLimit
                )
            }
        }
    }

    private func startMissedReview() {
        AudioTheoryPlayer.shared.stop()
        coachingTask?.cancel()
        coachingTask = nil
        performWithoutAnimation {
            let retry = missedQuestions
            missedQuestions = []
            recheckedIDs = []
            queue = retry
            baseCount = retry.count
            currentIndex = 0
            firstTryCorrectCount = 0
            stepOutcomes = []
            resolvedFeedback = nil
            eliminatedIndices = []
            triedPitches = []
            triedPositions = []
            lastWrongIndex = nil
            solvedIndex = nil
            hasRevealed = false
            usedHint = false
            coaching = nil
            activeCoachingDiag = nil
            isRephrasingHint = false
            hasRephrasedHint = false
            activeHighlightNoteIndex = nil
            sessionRecord = nil
            initialReadiness = appState.readiness
        }
    }
}
