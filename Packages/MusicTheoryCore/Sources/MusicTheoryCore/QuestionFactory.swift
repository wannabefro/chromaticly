import Foundation

public struct SeededRNG: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    public mutating func pick<T>(_ array: [T]) -> T {
        precondition(!array.isEmpty)
        let idx = Int(next() % UInt64(array.count))
        return array[idx]
    }

    mutating func int(in range: ClosedRange<Int>) -> Int {
        range.lowerBound + Int(next() % UInt64(range.count))
    }

    mutating func chance(_ probability: Double) -> Bool {
        Double(next() % 10_000) / 10_000 < probability
    }
}

/// Shared builder: de-duplicates distractors, shuffles options, and attaches a deterministic diagnostic to every wrong option.
enum QuestionFactory {
    struct Feedback {
        var category: ErrorCategory
        var explanation: String
        var socratic: String
        var chips: [String]
        /// Optional option-specific explanation; falls back to `explanation`.
        var perOption: ((String) -> String?)?
        var highlightNoteIndex: Int?
        var highlightKeySigIndex: Int?

        init(
            category: ErrorCategory,
            explanation: String,
            socratic: String,
            chips: [String],
            perOption: ((String) -> String?)? = nil,
            highlightNoteIndex: Int? = nil,
            highlightKeySigIndex: Int? = nil
        ) {
            self.category = category
            self.explanation = explanation
            self.socratic = socratic
            self.chips = chips
            self.perOption = perOption
            self.highlightNoteIndex = highlightNoteIndex
            self.highlightKeySigIndex = highlightKeySigIndex
        }
    }

    static func make(
        id: String,
        section: Grade5Section,
        atomID: String,
        prompt: String,
        stave: StaveScore?,
        correct: String,
        distractors: [String],
        rng: inout SeededRNG,
        feedback: Feedback,
        confusableGroupID: String? = nil,
        foundation: Bool = false,
        reason: String?,
        fixedOptions: [String]? = nil,
        correctStave: StaveScore? = nil,
        distractorStaves: [StaveScore]? = nil,
        interactionMode: QuestionInteractionMode = .multipleChoice,
        expectedPitchName: String? = nil,
        staveNoteTarget: StaveNoteTarget? = nil
    ) -> ExerciseQuestion {
        let options: [String]
        let optionStaves: [StaveScore]?
        let correctIndex: Int
        if let fixedOptions {
            options = fixedOptions
            optionStaves = nil
            correctIndex = fixedOptions.firstIndex(of: correct) ?? 0
        } else if let correctStave, let distractorStaves {
            var pairs: [(label: String, stave: StaveScore, isCorrect: Bool)] = [(correct, correctStave, true)]
            var seen: Set<String> = [correct.lowercased()]
            for (label, ds) in zip(distractors, distractorStaves) {
                if label.isEmpty || seen.contains(label.lowercased()) { continue }
                seen.insert(label.lowercased())
                pairs.append((label, ds, false))
                if pairs.count == 4 { break }
            }
            for i in stride(from: pairs.count - 1, through: 1, by: -1) {
                let j = Int(rng.next() % UInt64(i + 1))
                pairs.swapAt(i, j)
            }
            options = pairs.map(\.label)
            optionStaves = pairs.map(\.stave)
            correctIndex = pairs.firstIndex(where: \.isCorrect) ?? 0
        } else {
            (options, correctIndex) = shuffleOptions(correct: correct, distractors: uniqueDistractors(distractors, excluding: correct), rng: &rng)
            optionStaves = nil
        }
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: feedback.category,
                section: section,
                expectedAnswer: correct,
                submittedAnswer: opt,
                deterministicExplanation: feedback.perOption?(opt) ?? feedback.explanation,
                socraticPrompt: feedback.socratic,
                reasoningChips: feedback.chips,
                highlightKeySigIndex: feedback.highlightKeySigIndex,
                highlightNoteIndex: feedback.highlightNoteIndex
            )
        }
        return ExerciseQuestion(
            id: id,
            section: section,
            atomID: atomID,
            prompt: prompt,
            stave: stave,
            options: options,
            correctIndex: correctIndex,
            optionStaves: optionStaves,
            interactionMode: interactionMode,
            expectedPitchName: expectedPitchName,
            staveNoteTarget: staveNoteTarget,
            confusableGroupID: confusableGroupID,
            isFoundationRepair: foundation,
            pedagogicalReason: reason,
            explanation: feedback.explanation,
            diagnosticsByOption: diagnostics
        )
    }

    /// Keeps order, drops blanks, case-insensitive duplicates and anything equal to `correct`; returns at most 3.
    static func uniqueDistractors(_ candidates: [String], excluding correct: String) -> [String] {
        var seen: Set<String> = [correct.lowercased()]
        var result: [String] = []
        for c in candidates where !c.isEmpty && !seen.contains(c.lowercased()) {
            seen.insert(c.lowercased())
            result.append(c)
            if result.count == 3 { break }
        }
        return result
    }

    static func shuffleOptions(
        correct: String,
        distractors: [String],
        rng: inout SeededRNG
    ) -> ([String], Int) {
        var list = [correct] + Array(distractors.prefix(3))
        for i in stride(from: list.count - 1, through: 1, by: -1) {
            let j = Int(rng.next() % UInt64(i + 1))
            list.swapAt(i, j)
        }
        let correctIdx = list.firstIndex(of: correct) ?? 0
        return (list, correctIdx)
    }
}
