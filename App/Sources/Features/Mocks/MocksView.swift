import ActivityKit
import AudioKitEngine
import Charts
import MusicTheoryCore
import NotationKit
import SwiftUI

public struct MocksView: View {
    @Environment(AppState.self) private var appState
    @State private var mode: MockMode = .mini
    @State private var activePaper: MockExamPaper?
    @State private var resumeDraft: ActiveMockDraft?
    @State private var missedDrillQuestions: [ExerciseQuestion]?
    @State private var showPaywall = false

    private enum MockMode: CaseIterable {
        case mini
        case full

        func label(for grade: ExamGrade) -> String {
            switch self {
            case .mini: L("Mini · 20 min")
            case .full: grade.rawValue <= 3 ? L("Full · 90 min") : L("Full · 2 hrs")
            }
        }
    }

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text("Mocks")
                        .font(.system(.title, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    DuoAdaptiveSplitView {
                        VStack(spacing: ChromaticlySpacing.sectionGap) {
                            if let draft = appState.activeMockDraft {
                                resumeDraftCard(draft)
                            }
                            launchCard
                        }
                    } secondary: {
                        if appState.mockResults.isEmpty {
                            ExamBlueprintCard(grade: appState.targetGrade, latestScore: nil)
                        } else {
                            let latest = appState.mockResults.last.map {
                                Int((Double($0.totalScore) / Double(max(1, $0.totalMarks)) * 75.0).rounded())
                            }
                            VStack(spacing: ChromaticlySpacing.sectionGap) {
                                progressionCard
                                ExamBlueprintCard(grade: appState.targetGrade, latestScore: latest)
                            }
                        }
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .fullScreenCover(item: $activePaper) { paper in
                let draftForPaper = resumeDraft?.paper.id == paper.id ? resumeDraft : nil
                MockExamRunnerView(
                    paper: paper,
                    initialDraft: draftForPaper,
                    onSaveDraft: { draft in
                        appState.saveMockDraft(draft)
                    },
                    onDiscardDraft: {
                        appState.clearMockDraft()
                        resumeDraft = nil
                    },
                    onGraded: { result, answers in
                        appState.clearMockDraft()
                        resumeDraft = nil
                        for q in paper.questions {
                            let wasCorrect = answers[q.id] == q.correctIndex
                            appState.recordAnswer(question: q, wasCorrect: wasCorrect, usedHint: false)
                        }
                        appState.recordMockResult(result)
                    },
                    onDrillMissed: { missed in
                        activePaper = nil
                        resumeDraft = nil
                        missedDrillQuestions = Array(missed.prefix(8))
                    },
                    onFinish: { _, _ in
                        activePaper = nil
                        resumeDraft = nil
                    }
                )
            }
            .fullScreenCover(isPresented: Binding(
                get: { missedDrillQuestions != nil },
                set: { if !$0 { missedDrillQuestions = nil } }
            )) {
                if let missed = missedDrillQuestions {
                    ActiveDrillView(title: "Missed Mock Questions", questions: missed)
                }
            }
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private func resumeDraftCard(_ draft: ActiveMockDraft) -> some View {
        let mins = max(1, draft.remainingSeconds / 60)
        return AlabasterCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Paper in progress")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    Spacer()
                    Text("\(mins) min left")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
                Text("\(draft.paper.grade.title) · \(draft.answers.count) / \(draft.paper.totalMarks) answered")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                HStack(spacing: 10) {
                    Button("Resume paper") {
                        resumeDraft = draft
                        activePaper = draft.paper
                    }
                    .buttonStyle(ChromaticlyPrimaryButtonStyle())

                    Button("Discard") {
                        appState.clearMockDraft()
                    }
                    .buttonStyle(ChromaticlySecondaryButtonStyle())
                    .frame(maxWidth: 110)
                }
            }
        }
    }

    private var launchCard: some View {
        let canLaunch = EntitlementPolicy.canAccessMockPaper(
            isFullPaper: mode == .full,
            completedMiniCount: appState.completedMiniMockCount,
            isUnlocked: appState.isGrade5Unlocked
        )
        return AlabasterCard {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Length", selection: $mode) {
                    ForEach(MockMode.allCases, id: \.self) { m in
                        Text(m.label(for: appState.targetGrade)).tag(m)
                    }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(L(appState.targetGrade.title)) \(L(mode == .mini ? "mini paper" : "mock paper"))")
                        .font(.title3.bold())
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Text(mode == .mini
                         ? "25 marks across all 7 sections · no hints."
                         : "75 marks · aligned to ABRSM exam conditions.")
                        .font(.subheadline)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }

                Button {
                    if canLaunch {
                        activePaper = buildPaper()
                    } else {
                        showPaywall = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        if !canLaunch {
                            Image(systemName: "lock.fill")
                        }
                        Text(canLaunch
                             ? (mode == .mini ? "Begin mini paper" : "Begin 75-mark paper")
                             : "Unlock Grades 1–5 Pass")
                    }
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())

                if !canLaunch && mode == .mini {
                    Text("Your free mini paper is complete. Unlock Grades 1–5 Pass for unlimited mocks.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                } else if !canLaunch && mode == .full {
                    Text("Full 75-mark timed mock papers are included with the Grades 1–5 Pass.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }
        }
    }

    private var progressionCard: some View {
        let results = appState.mockResults
        let recent = Array(results.suffix(5))
        return AlabasterCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Progress")
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)

                Chart {
                    RuleMark(y: .value("Pass", 66.7))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.35))
                    RuleMark(y: .value("Merit", 80.0))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.35))

                    ForEach(Array(recent.enumerated()), id: \.offset) { idx, res in
                        let pct = Double(res.totalScore) / Double(max(1, res.totalMarks)) * 100.0
                        let color: Color = switch res.band {
                        case .belowPass: ChromaticlyColor.amberAttention
                        case .pass: ChromaticlyColor.cobaltAccent
                        case .merit, .distinction: ChromaticlyColor.sageMastery
                        }
                        BarMark(x: .value("Paper", "#\(idx + 1)"), y: .value("Percent", pct))
                            .foregroundStyle(color)
                            .cornerRadius(6)
                    }
                }
                .chartYScale(domain: 0...100)
                .chartYAxis(.hidden)
                .frame(height: 150)

                if let latest = recent.last {
                    HStack {
                        Text(LocalizedStringKey(latest.band.rawValue))
                            .font(.caption.weight(.bold))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        Spacer()
                        Text("\(latest.totalScore) / \(latest.totalMarks)")
                            .font(.caption.monospacedDigit().bold())
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                    }
                }
            }
        }
    }

    private func buildPaper() -> MockExamPaper {
        let seed = UInt64(Date().timeIntervalSince1970)
        let full = MockExamPaper.build(grade: appState.targetGrade, seed: seed, terminology: appState.terminology)
        guard mode == .mini else { return full }
        var miniQuestions: [ExerciseQuestion] = []
        for section in Grade5Section.dashboardOrder {
            let take = section == .keysAndScales ? 7 : 3
            miniQuestions.append(contentsOf: full.questions.filter { $0.section == section }.prefix(take))
        }
        return MockExamPaper(
            id: "mini_g\(appState.targetGrade.rawValue)_\(seed)",
            grade: appState.targetGrade,
            seed: seed,
            questions: miniQuestions,
            durationSeconds: 1200
        )
    }
}

public struct MockExamRunnerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    let paper: MockExamPaper
    let onSaveDraft: ((ActiveMockDraft) -> Void)?
    let onDiscardDraft: (() -> Void)?
    let onGraded: ((MockExamResult, [String: Int]) -> Void)?
    let onDrillMissed: (([ExerciseQuestion]) -> Void)?
    let onFinish: (MockExamResult, [String: Int]) -> Void

    @State private var index: Int
    @State private var answers: [String: Int]
    @State private var customPitchSelections: [String: (letter: NoteLetter, accidental: Accidental)] = [:]
    @State private var customStaffPositions: [String: Int] = [:]
    @State private var customAnswerLabels: [String: String] = [:]
    @State private var flaggedIDs: Set<String>
    @State private var remainingSeconds: Int
    @State private var result: MockExamResult?
    @State private var hasRecordedResult = false
    @State private var reflectionTags: [String: MistakeReflectionTag] = [:]
    @State private var activity: Activity<MockExamActivityAttributes>?
    @State private var showExitConfirm = false
    @State private var showSubmitConfirm = false
    @State private var showNavigator = false

    public init(
        paper: MockExamPaper,
        initialDraft: ActiveMockDraft? = nil,
        onSaveDraft: ((ActiveMockDraft) -> Void)? = nil,
        onDiscardDraft: (() -> Void)? = nil,
        onGraded: ((MockExamResult, [String: Int]) -> Void)? = nil,
        onDrillMissed: (([ExerciseQuestion]) -> Void)? = nil,
        onFinish: @escaping (MockExamResult, [String: Int]) -> Void
    ) {
        self.paper = paper
        self.onSaveDraft = onSaveDraft
        self.onDiscardDraft = onDiscardDraft
        self.onGraded = onGraded
        self.onDrillMissed = onDrillMissed
        self.onFinish = onFinish
        self._index = State(initialValue: min(max(0, initialDraft?.index ?? 0), max(0, paper.questions.count - 1)))
        self._answers = State(initialValue: initialDraft?.answers ?? [:])
        self._flaggedIDs = State(initialValue: initialDraft?.flaggedIDs ?? [])
        self._remainingSeconds = State(initialValue: max(1, initialDraft?.remainingSeconds ?? paper.durationSeconds))
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let result {
                    reflectionView(result)
                } else {
                    examBody
                }
            }
            .background(ChromaticlyColor.alabasterCanvas)
        }
        .task {
            startLiveActivity()
            while remainingSeconds > 0 && result == nil {
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                remainingSeconds -= 1
            }
            guard !Task.isCancelled else { return }
            if remainingSeconds <= 0 && result == nil {
                submitPaper()
            }
        }
        .onDisappear {
            AudioTheoryPlayer.shared.stop()
            endLiveActivity()
        }
        .onChange(of: answers) { _, _ in
            persistDraftIfActive()
            updateLiveActivity()
        }
        .onChange(of: index) { _, _ in
            AudioTheoryPlayer.shared.stop()
            persistDraftIfActive()
            updateLiveActivity()
        }
        .onChange(of: flaggedIDs) { _, _ in persistDraftIfActive() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background {
                persistDraftIfActive()
            } else if phase == .active && result == nil {
                updateLiveActivity()
            }
        }
    }

    private func persistDraftIfActive() {
        guard result == nil else { return }
        let draft = ActiveMockDraft(
            paper: paper,
            index: index,
            answers: answers,
            flaggedIDs: flaggedIDs,
            remainingSeconds: remainingSeconds,
            savedAt: Date()
        )
        onSaveDraft?(draft)
    }

    private var examBody: some View {
        let q = paper.questions[index]
        let isFlagged = flaggedIDs.contains(q.id)
        let unansweredCount = paper.questions.filter { answers[$0.id] == nil }.count
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: ChromaticlySpacing.sectionGap) {
                    Color.clear.frame(height: 0).id("mock_top")
                    HStack {
                    Button("Exit") { showExitConfirm = true }
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    Spacer()
                    Button { showNavigator = true } label: {
                        HStack(spacing: 4) {
                            Text("Q\(index + 1) of \(paper.questions.count)")
                                .font(.subheadline.monospacedDigit().weight(.semibold))
                            Image(systemName: ChromaticlyIcon.questionGrid).font(.caption2)
                        }
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 44)
                        .chromaticlyGlassPill()
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text(formattedTime(remainingSeconds))
                        .font(.subheadline.monospacedDigit().bold())
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        .frame(minWidth: 52, alignment: .trailing)
                }

                AlabasterCard {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(q.section.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                            Spacer()
                            Button {
                                if isFlagged { flaggedIDs.remove(q.id) } else { flaggedIDs.insert(q.id) }
                            } label: {
                                Label(isFlagged ? "Flagged" : "Flag", systemImage: isFlagged ? "flag.fill" : "flag")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(isFlagged ? ChromaticlyColor.amberAttention : ChromaticlyColor.inkSecondary)
                                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        Text(q.prompt)
                            .font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                        if let stave = q.stave {
                            if q.section == .musicInContext && stave.isMultiSystem {
                                Text("Shared 8-bar score · Bars 1–8")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 3)
                                    .background(ChromaticlyColor.cobaltAccent.opacity(0.09), in: Capsule())
                            }
                            let isCompact = true
                            let staveHeight = StaveView.recommendedHeight(for: stave, compactWidth: isCompact)
                            StaveView(score: stave, minHeight: staveHeight - 6)
                                .frame(height: staveHeight)
                                .padding(.horizontal, stave.barCount > 1 ? -6 : 0)
                        }
                    }
                }

                Group {
                    if q.interactionMode == .staveNotePlacement, let target = q.staveNoteTarget {
                        InteractiveStaveNotePad(
                            target: target,
                            isResolved: false,
                            isSuccess: false,
                            isMockMode: true,
                            initialPosition: customStaffPositions[q.id]
                        ) { pos in
                            customStaffPositions[q.id] = pos
                            customAnswerLabels[q.id] = "\(target.targetClef.title) clef, \(target.targetClef.pitch(atPosition: pos).displayName)"
                            answers[q.id] = q.optionIndex(matchingStaffPosition: pos) ?? -1
                        }
                    } else if q.interactionMode == .pitchProduction {
                        PitchNotePickerPad(
                            expectedPitchName: q.expectedPitchName ?? q.correctAnswer,
                            allowDoubleAccidentals: paper.grade.rawValue >= 4,
                            isResolved: false,
                            isMockMode: true,
                            initialSelection: customPitchSelections[q.id]
                        ) { letter, accidental in
                            customPitchSelections[q.id] = (letter, accidental)
                            customAnswerLabels[q.id] = "\(letter.rawValue)\(accidental == .natural ? "" : accidental.symbol)"
                            if q.matchesPitch(letter: letter, accidental: accidental) {
                                answers[q.id] = q.correctIndex
                            } else {
                                answers[q.id] = q.optionIndex(matchingPitch: letter, accidental: accidental) ?? -1
                            }
                        }
                    } else if let optionStaves = q.optionStaves, optionStaves.count == q.options.count {
                        VisualStaveChoicePad(
                            optionStaves: optionStaves,
                            optionLabels: q.options,
                            selectedIndex: answers[q.id]
                        ) { optIdx in
                            answers[q.id] = optIdx
                        }
                    } else if BeatGroupingPad.matches(q.options) {
                        BeatGroupingPad(
                            options: q.options,
                            eliminatedIndices: [],
                            solvedIndex: nil,
                            revealDisabled: false,
                            selectedIndex: answers[q.id],
                            isMockMode: true
                        ) { optIdx in
                            answers[q.id] = optIdx
                        }
                    } else if TimeSignaturePad.matches(q.options) {
                        TimeSignaturePad(
                            options: q.options,
                            eliminatedIndices: [],
                            solvedIndex: nil,
                            revealDisabled: false,
                            selectedIndex: answers[q.id],
                            isMockMode: true
                        ) { optIdx in
                            answers[q.id] = optIdx
                        }
                    } else if ChordInversionPad.matches(q.options) {
                        ChordInversionPad(
                            options: q.options,
                            eliminatedIndices: [],
                            solvedIndex: nil,
                            revealDisabled: false,
                            selectedIndex: answers[q.id],
                            isMockMode: true
                        ) { optIdx in
                            answers[q.id] = optIdx
                        }
                    } else {
                        VStack(spacing: 10) {
                            ForEach(Array(q.options.enumerated()), id: \.offset) { optIdx, opt in
                                let selected = answers[q.id] == optIdx
                                Button { answers[q.id] = optIdx } label: {
                                    HStack {
                                        FormattedChordText(
                                            text: opt,
                                            baseFont: .subheadline.weight(.medium)
                                        )
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        Spacer()
                                        if selected {
                                            Image(systemName: ChromaticlyIcon.masteryCheck)
                                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                        }
                                    }
                                    .padding(14)
                                    .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(selected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline, lineWidth: selected ? 1.8 : 1)
                                    )
                                }
                                .buttonStyle(.plain)
                                .id("\(q.id)_\(optIdx)")
                            }
                        }
                    }
                }
                .id(q.id)

                HStack(spacing: 12) {
                    if index > 0 {
                        Button("Previous") { index -= 1 }
                            .buttonStyle(ChromaticlySecondaryButtonStyle())
                    }
                    if index + 1 < paper.questions.count {
                        Button("Next") { index += 1 }
                            .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else {
                        Button("Submit") {
                            if unansweredCount > 0 {
                                showSubmitConfirm = true
                            } else {
                                submitPaper()
                            }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    }
                }
            }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .onChange(of: index) { _, _ in
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) {
                    proxy.scrollTo("mock_top", anchor: .top)
                }
            }
        }
        .alert("Leave paper?", isPresented: $showExitConfirm) {
            Button("Save & pause") {
                persistDraftIfActive()
                dismiss()
            }
            Button("Discard paper", role: .destructive) {
                onDiscardDraft?()
                dismiss()
            }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text("Save your progress to resume later, or discard this paper.")
        }
        .confirmationDialog(
            "\(unansweredCount) unanswered \(unansweredCount == 1 ? "question" : "questions")",
            isPresented: $showSubmitConfirm,
            titleVisibility: .visible
        ) {
            Button("Submit anyway") { submitPaper() }
            Button("Keep checking", role: .cancel) {}
        }
        .sheet(isPresented: $showNavigator) {
            questionNavigatorSheet
                .presentationDetents([.medium])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
        }
    }

    private var questionNavigatorSheet: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 6)
        return NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(Array(paper.questions.enumerated()), id: \.offset) { idx, q in
                        let isAnswered = answers[q.id] != nil
                        let isCurrent = idx == index
                        let isFlagged = flaggedIDs.contains(q.id)
                        Button {
                            index = idx
                            showNavigator = false
                        } label: {
                            ZStack(alignment: .topTrailing) {
                                Text("\(idx + 1)")
                                    .font(.caption.monospacedDigit().bold())
                                    .foregroundStyle(isCurrent || isAnswered ? .white : ChromaticlyColor.inkPrimary)
                                    .frame(maxWidth: .infinity, minHeight: 40)
                                    .background(
                                        isCurrent ? ChromaticlyColor.cobaltAccent : (isAnswered ? ChromaticlyColor.sageMastery : ChromaticlyColor.cardWhite),
                                        in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .strokeBorder(isFlagged ? ChromaticlyColor.amberAttention : ChromaticlyColor.hairline, lineWidth: isFlagged ? 2 : (isCurrent || isAnswered ? 0 : 1))
                                    )
                                if isFlagged {
                                    Image(systemName: "flag.fill")
                                        .font(.system(size: 8))
                                        .foregroundStyle(ChromaticlyColor.amberAttention)
                                        .padding(4)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationTitle("Questions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { showNavigator = false }
                }
            }
        }
    }

    private func reflectionView(_ res: MockExamResult) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    VStack(spacing: 6) {
                        Text("\(res.totalScore) / \(res.totalMarks)")
                            .font(.system(size: 40, weight: .bold).monospacedDigit())
                        Text(res.band.rawValue)
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    }
                    .frame(maxWidth: .infinity)
                }

                AlabasterCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Section breakdown")
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        ForEach(Grade5Section.dashboardOrder) { section in
                            let maxForPaper = max(1, paper.questions.filter { $0.section == section }.count)
                            let got = res.sectionScores[section] ?? 0
                            let pct = Double(got) / Double(maxForPaper)
                            HStack {
                                Text(section.title)
                                    .font(.subheadline)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Spacer()
                                Text("\(got) / \(maxForPaper)")
                                    .font(.subheadline.monospacedDigit().weight(.semibold))
                                    .foregroundStyle(pct >= 0.7 ? ChromaticlyColor.sageMastery : ChromaticlyColor.amberAttention)
                            }
                        }
                    }
                }

                if !res.missedQuestions.isEmpty {
                    Text("Missed questions (\(res.missedQuestions.count))")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                }

                ForEach(res.missedQuestions) { q in
                    let chosenText: String = if let custom = customAnswerLabels[q.id] {
                        custom
                    } else if let ans = answers[q.id], q.options.indices.contains(ans) {
                        q.options[ans]
                    } else {
                        "Skipped"
                    }
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(q.section.title)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                            Text(q.prompt)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            if let stave = q.stave {
                                let h: CGFloat = stave.isMultiSystem ? 228 : (stave.secondaryNotes != nil ? 195 : 128)
                                StaveView(score: stave, minHeight: h - 6)
                                    .frame(height: h)
                            }
                            FormattedChordText(
                                text: "Your answer: \(chosenText)",
                                baseFont: .caption,
                                chordScale: .caption,
                                accentPositionColor: ChromaticlyColor.coralError
                            )
                            .foregroundStyle(ChromaticlyColor.coralError)
                            FormattedChordText(
                                text: "Correct: \(q.correctAnswer)",
                                baseFont: .caption.weight(.semibold),
                                chordScale: .caption,
                                accentPositionColor: ChromaticlyColor.sageMastery
                            )
                            .foregroundStyle(ChromaticlyColor.sageMastery)
                            if !q.baseExplanation.isEmpty {
                                FormattedChordText(
                                    text: q.baseExplanation,
                                    baseFont: .caption,
                                    chordScale: .caption,
                                    accentPositionColor: ChromaticlyColor.cobaltAccent
                                )
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                            }
                            ChromaticlyFlowLayout(spacing: 8) {
                                ForEach(MistakeReflectionTag.allCases) { tag in
                                    let active = reflectionTags[q.id] == tag
                                    Button(tag.rawValue) { reflectionTags[q.id] = tag }
                                        .font(.caption.weight(.medium))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterCanvas, in: Capsule())
                                        .foregroundStyle(active ? .white : ChromaticlyColor.inkPrimary)
                                }
                            }
                        }
                    }
                }

            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Divider()
                if !res.missedQuestions.isEmpty, let onDrillMissed {
                    let count = min(8, res.missedQuestions.count)
                    Button("Drill \(count) missed \(count == 1 ? "question" : "questions")") {
                        onDrillMissed(res.missedQuestions)
                    }
                    .buttonStyle(ChromaticlyPrimaryButtonStyle())

                    Button("Done") { onFinish(res, answers) }
                        .buttonStyle(ChromaticlySecondaryButtonStyle())
                } else {
                    Button("Done") { onFinish(res, answers) }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.top, 0)
            .padding(.bottom, 12)
            .background(ChromaticlyColor.alabasterCanvas)
        }
    }

    private func submitPaper() {
        endLiveActivity()
        let graded = MockExamPaper.grade(paper: paper, answers: answers)
        result = graded
        if !hasRecordedResult {
            hasRecordedResult = true
            onGraded?(graded, answers)
        }
    }

    private func formattedTime(_ secs: Int) -> String {
        let h = secs / 3600
        let m = (secs % 3600) / 60
        let s = secs % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    private func currentActivityState() -> MockExamActivityAttributes.ContentState {
        let currentQuestion = paper.questions.indices.contains(index) ? paper.questions[index] : nil
        let sectionIndex: Int = currentQuestion.flatMap { q in
            Grade5Section.dashboardOrder.firstIndex(of: q.section).map { $0 + 1 }
        } ?? 1
        return MockExamActivityAttributes.ContentState(
            sectionIndex: sectionIndex,
            totalSections: Grade5Section.dashboardOrder.count,
            sectionTitle: currentQuestion?.section.title ?? "In progress",
            answeredCount: answers.count,
            totalQuestions: paper.questions.count,
            endsAt: Date().addingTimeInterval(TimeInterval(max(0, remainingSeconds))),
            remainingSeconds: remainingSeconds
        )
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let existing = Activity<MockExamActivityAttributes>.activities
        if !existing.isEmpty {
            for stale in existing {
                nonisolated(unsafe) let ending = stale
                Task.detached { await ending.end(nil, dismissalPolicy: .immediate) }
            }
        }
        let attrs = MockExamActivityAttributes(paperTitle: "\(paper.grade.title) Mock")
        let state = currentActivityState()
        activity = try? Activity.request(attributes: attrs, content: .init(state: state, staleDate: nil))
    }

    private func updateLiveActivity() {
        guard result == nil, let current = activity else { return }
        let state = currentActivityState()
        nonisolated(unsafe) let updatingActivity = current
        Task.detached {
            await updatingActivity.update(ActivityContent(state: state, staleDate: nil))
        }
    }

    private func endLiveActivity() {
        guard let current = activity else { return }
        activity = nil
        nonisolated(unsafe) let endingActivity = current
        Task { await endingActivity.end(nil, dismissalPolicy: .immediate) }
    }
}
