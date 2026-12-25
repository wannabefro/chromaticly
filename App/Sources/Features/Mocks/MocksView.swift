import ActivityKit
import MusicTheoryCore
import NotationKit
import SwiftUI

public struct MockExamActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var sectionIndex: Int
        public var totalSections: Int
        public var remainingSeconds: Int

        public init(sectionIndex: Int, totalSections: Int, remainingSeconds: Int) {
            self.sectionIndex = sectionIndex
            self.totalSections = totalSections
            self.remainingSeconds = remainingSeconds
        }
    }

    public var paperTitle: String
    public init(paperTitle: String) {
        self.paperTitle = paperTitle
    }
}

public struct MocksView: View {
    @Environment(AppState.self) private var appState
    @State private var activePaper: MockExamPaper?
    @State private var pastResults: [MockExamResult] = []

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text("Mocks")
                        .font(.title.bold())
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    DuoAdaptiveSplitView {
                        AlabasterCard(showStaffWatermark: true) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("75 MARKS · \(appState.targetGrade.mockDurationLabel) · 7 SECTIONS")
                                    .font(.caption2.weight(.bold))
                                    .tracking(1.1)
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(ChromaticlyColor.cobaltAccent.opacity(0.08), in: Capsule())

                                Text("ABRSM \(appState.targetGrade.title) Mock Paper")
                                    .font(.title3.bold())
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Text("Full exam conditions: no hints, no coaching, and no timer pauses — just like exam day.")
                                    .font(.subheadline)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)

                                Button("Begin 75-mark paper") {
                                    activePaper = MockExamPaper.build(grade: appState.targetGrade, seed: UInt64(Date().timeIntervalSince1970))
                                }
                                .buttonStyle(ChromaticlyPrimaryButtonStyle())
                            }
                        }
                    } secondary: {
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Recent papers")
                                    .font(.headline)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                if pastResults.isEmpty {
                                    Text("No completed papers yet.")
                                        .font(.subheadline)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                } else {
                                    ForEach(pastResults, id: \.paperID) { res in
                                        HStack {
                                            Text(res.band.rawValue)
                                                .font(.subheadline.weight(.semibold))
                                            Spacer()
                                            Text("\(res.totalScore) / \(res.totalMarks)")
                                                .font(.subheadline.monospacedDigit().bold())
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .fullScreenCover(item: $activePaper) { paper in
                MockExamRunnerView(paper: paper) { result in
                    pastResults.insert(result, at: 0)
                    activePaper = nil
                }
            }
        }
    }
}

public struct MockExamRunnerView: View {
    @Environment(\.dismiss) private var dismiss
    let paper: MockExamPaper
    let onFinish: (MockExamResult) -> Void

    @State private var index = 0
    @State private var answers: [String: Int] = [:]
    @State private var remainingSeconds: Int
    @State private var result: MockExamResult?
    @State private var reflectionTags: [String: MistakeReflectionTag] = [:]
    @State private var activity: Activity<MockExamActivityAttributes>?

    public init(paper: MockExamPaper, onFinish: @escaping (MockExamResult) -> Void) {
        self.paper = paper
        self.onFinish = onFinish
        self._remainingSeconds = State(initialValue: paper.durationSeconds)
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
                try? await Task.sleep(for: .seconds(1))
                remainingSeconds -= 1
            }
            if remainingSeconds <= 0 && result == nil {
                submitPaper()
            }
        }
        .onDisappear {
            endLiveActivity()
        }
    }

    private var examBody: some View {
        let q = paper.questions[index]
        return ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                HStack {
                    Button("Exit") { dismiss() }
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Spacer()
                    Text("Question \(index + 1) / \(paper.totalMarks)")
                        .font(.subheadline.monospacedDigit().weight(.semibold))
                    Spacer()
                    Text(formattedTime(remainingSeconds))
                        .font(.subheadline.monospacedDigit().bold())
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                }

                AlabasterCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(q.section.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                        Text(q.prompt)
                            .font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                        if let stave = q.stave {
                            StaveView(score: stave)
                                .frame(height: 150)
                        }
                    }
                }

                VStack(spacing: 10) {
                    ForEach(Array(q.options.enumerated()), id: \.offset) { optIdx, opt in
                        let selected = answers[q.id] == optIdx
                        Button {
                            answers[q.id] = optIdx
                        } label: {
                            HStack {
                                Text(opt)
                                    .font(.subheadline.weight(.medium))
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                Spacer()
                                if selected {
                                    Image(systemName: "checkmark.circle.fill")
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
                .id(q.id)

                HStack {
                    if index > 0 {
                        Button("Previous") { index -= 1 }
                            .buttonStyle(.bordered)
                    }
                    Spacer()
                    if index + 1 < paper.questions.count {
                        Button("Next") { index += 1 }
                            .buttonStyle(.borderedProminent)
                    } else {
                        Button("Submit paper") { submitPaper() }
                            .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
    }

    private func reflectionView(_ res: MockExamResult) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    VStack(spacing: 8) {
                        Text("\(res.totalScore) / \(res.totalMarks)")
                            .font(.system(size: 40, weight: .bold).monospacedDigit())
                        Text(res.band.rawValue)
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        Text("60-second review — tag what tripped you up so your next session targets it.")
                            .font(.caption)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }

                ForEach(res.missedQuestions.prefix(5)) { q in
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(q.prompt)
                                .font(.subheadline.weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Text("Answer: \(q.correctAnswer)")
                                .font(.caption)
                                .foregroundStyle(ChromaticlyColor.sageMastery)
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(MistakeReflectionTag.allCases) { tag in
                                        let active = reflectionTags[q.id] == tag
                                        Button(tag.rawValue) {
                                            reflectionTags[q.id] = tag
                                        }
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

                Button {
                    onFinish(res)
                } label: {
                    Text("Save reflection")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 50)
                        .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
    }

    private func submitPaper() {
        endLiveActivity()
        result = MockExamPaper.grade(paper: paper, answers: answers)
    }

    private func formattedTime(_ secs: Int) -> String {
        let h = secs / 3600
        let m = (secs % 3600) / 60
        let s = secs % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attrs = MockExamActivityAttributes(paperTitle: "\(paper.grade.title) Mock")
        let state = MockExamActivityAttributes.ContentState(sectionIndex: 1, totalSections: 7, remainingSeconds: remainingSeconds)
        activity = try? Activity.request(attributes: attrs, content: .init(state: state, staleDate: nil))
    }

    private func endLiveActivity() {
        guard let current = activity else { return }
        activity = nil
        nonisolated(unsafe) let endingActivity = current
        Task {
            await endingActivity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
