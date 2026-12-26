import Foundation

// MARK: - Chords & cadences (10 marks)

enum CadenceType: String, CaseIterable {
    case perfect, plagal, imperfect

    var label: String { "\(rawValue.capitalized) cadence" }
}

extension Grade5QuestionGenerator {
    private static let romanNumerals = [1: "I", 2: "II", 4: "IV", 5: "V"]
    private static let positionLetters = ["a", "b", "c"]

    private static func chordNoteNames(_ pitches: [Pitch]) -> String {
        pitches.map(\.pitchClassName).joined(separator: "–")
    }

    private static func rootPosition(_ key: KeySignature, degree: Int) -> [Pitch] {
        key.triad(degree: degree, inversion: 0, bassNear: 30)
    }

    static func chordInversion(
        _ ctx: GenContext,
        _ rng: inout SeededRNG,
        mode: KeyMode,
        degree requestedDegree: Int? = nil,
        inversion requestedInversion: Int? = nil
    ) -> ExerciseQuestion {
        let key = rng.pick(mode == .major ? KeySignature.allGrade5MajorKeys : KeySignature.allGrade5MinorKeys)
        // Bias minor-key chords slightly toward the high-yield exam traps IIb and V (raised 7th).
        let (degree, inversion): (Int, Int) = if let requestedDegree, let requestedInversion {
            (requestedDegree, requestedInversion)
        } else if mode == .minor && requestedDegree == nil && requestedInversion == nil && rng.chance(0.4) {
            rng.chance(0.5) ? (2, 1) : (5, rng.int(in: 0...2))
        } else {
            (requestedDegree ?? rng.pick([1, 2, 4, 5]), requestedInversion ?? rng.int(in: 0...2))
        }
        let clef: Clef = rng.pick([.treble, .bass])
        let pitches = key.triad(degree: degree, inversion: inversion, bassNear: clef.bottomLineDiatonicStep + 2)
        let roman = romanNumerals[degree] ?? "I"
        let label = "\(roman)\(positionLetters[inversion])"
        let bass = pitches[0]
        let root = key.triad(degree: degree, inversion: 0, bassNear: 30)[0]
        let role = ["root", "3rd", "5th"][inversion]

        let bassDegree = ((degree - 1 + [0, 2, 4][inversion]) % 7) + 1
        let rootMisread = inversion > 0 ? romanNumerals[bassDegree].map { "\($0)a" } : nil
        let otherInversions = positionLetters.filter { $0 != positionLetters[inversion] }.map { "\(roman)\($0)" }
        let otherDegrees = [1, 2, 4, 5].filter { $0 != degree }.shuffled(using: &rng).compactMap { romanNumerals[$0].map { "\($0)\(positionLetters[inversion])" } }
        let shuffledInversions = otherInversions.shuffled(using: &rng)
        let distractors: [String] = [shuffledInversions[0]] + [rootMisread].compactMap { $0 } + shuffledInversions + otherDegrees

        let minorTip: String = if mode == .minor && degree == 5 {
            " In minor keys, chord V raises the 7th degree (leading note)."
        } else if mode == .minor && degree == 2 {
            " In minor keys, chord II is diminished (often used in first inversion, IIb)."
        } else {
            ""
        }
        let explanation = "1. Stack the notes in 3rds: \(root.pitchClassName) is the root (degree \(degree), chord \(roman) in \(key.displayName)).\(minorTip) 2. Check the lowest note: \(bass.pitchClassName) is the \(role). 3. That gives \(label)."
        return QuestionFactory.make(
            id: "g5_chord_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "\(mode == .major ? "chord" : "chord_minor"):\(roman):\(positionLetters[inversion])",
            prompt: "In \(key.displayName), which chord is this?",
            stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: pitches, duration: 4.0)]),
            correct: label,
            distractors: Array(distractors),
            rng: &rng,
            feedback: .init(
                category: .chordInversionConfusion,
                explanation: explanation,
                socratic: "Rearrange the notes into 3rds to find the root, then check which chord note is in the bass.",
                chips: ["Find the root in 3rds", "Check the bass note", "Walk me through it"],
                perOption: { opt in
                    if opt.hasPrefix(roman) && opt.count == roman.count + 1 {
                        return "Right chord (\(roman)), wrong position: the lowest note \(bass.pitchClassName) is the \(role), giving \(label)."
                    }
                    if opt == rootMisread {
                        return "\(opt) treats the lowest note (\(bass.pitchClassName)) as the root instead of stacking in 3rds first. \(explanation)"
                    }
                    return "That names a different root degree. In \(key.displayName), the stacked triad starts on \(root.pitchClassName) (degree \(degree) = \(roman)), giving \(label)."
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: "chord_inversions_abc",
            reason: ctx.reason
        )
    }

    private static func cadenceProgression(_ type: CadenceType, mode: KeyMode, rng: inout SeededRNG) -> (Int, Int) {
        switch type {
        case .perfect: (5, 1)
        case .plagal: (4, 1)
        case .imperfect: (rng.pick(mode == .major ? [1, 2, 4] : [1, 4]), 5)
        }
    }

    static func cadence(_ ctx: GenContext, _ rng: inout SeededRNG, target: CadenceType? = nil) -> ExerciseQuestion {
        let key = rng.pick(KeySignature.allGrade5Keys)
        let type = target ?? rng.pick(CadenceType.allCases)
        let (first, second) = cadenceProgression(type, mode: key.mode, rng: &rng)
        let clef: Clef = rng.pick([.treble, .bass])
        let anchor = clef.bottomLineDiatonicStep + 2
        let chord1 = key.triad(degree: first, inversion: 0, bassNear: anchor)
        let chord2 = key.triad(degree: second, inversion: 0, bassNear: anchor)
        let r1 = romanNumerals[first] ?? "I", r2 = romanNumerals[second] ?? "I"
        let rule: String = switch type {
        case .perfect: "V–I is a perfect cadence."
        case .plagal: "IV–I is a plagal cadence."
        case .imperfect: "Any cadence that ends on V is imperfect."
        }
        let minorVTip = key.mode == .minor && (first == 5 || second == 5)
            ? " Note the raised 7th in chord V."
            : ""
        let explanation = "1. Identify the first chord in \(key.displayName): \(r1) (\(chordNoteNames(chord1))). 2. Identify the second chord: \(r2) (\(chordNoteNames(chord2))).\(minorVTip) 3. \(rule)"
        return QuestionFactory.make(
            id: "g5_cadence_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "cadence:\(type.rawValue)",
            prompt: "In \(key.displayName), which cadence do these two chords make?",
            stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: chord1, duration: 2.0), StaveNote(pitches: chord2, duration: 2.0)]),
            correct: type.label,
            distractors: CadenceType.allCases.filter { $0 != type }.map(\.label) + ["Interrupted cadence"],
            rng: &rng,
            feedback: .init(
                category: .cadenceMisidentification,
                explanation: explanation,
                socratic: "Name each chord's root as a degree of \(key.displayName). Which chord does the phrase end on?",
                chips: ["Name the final chord", "Name the first chord", "Walk me through it"],
                perOption: { opt in
                    if (type == .plagal && opt == CadenceType.perfect.label) || (type == .perfect && opt == CadenceType.plagal.label) {
                        return "Both perfect and plagal cadences end on the tonic — check the first chord. \(explanation)"
                    }
                    if opt == "Interrupted cadence" {
                        return "An interrupted cadence (V–VI) isn't on the Grade 5 syllabus. \(explanation)"
                    }
                    return nil
                },
                highlightNoteIndex: type == .imperfect ? 1 : 0
            ),
            confusableGroupID: "cadences_perfect_plagal_imperfect",
            reason: ctx.reason
        )
    }

    static func cadenceChoice(_ ctx: GenContext, _ rng: inout SeededRNG, target: CadenceType? = nil) -> ExerciseQuestion {
        let key = rng.pick(KeySignature.allGrade5Keys)
        let type = target ?? rng.pick(CadenceType.allCases)
        let (first, second) = cadenceProgression(type, mode: key.mode, rng: &rng)
        let clef: Clef = rng.pick([.treble, .bass])
        let anchor = clef.bottomLineDiatonicStep + 2
        let askFirst = type != .imperfect
        let answerDegree = askFirst ? first : second
        let shownDegree = askFirst ? second : first
        let shown = key.triad(degree: shownDegree, inversion: 0, bassNear: anchor)
        let names = Dictionary(uniqueKeysWithValues: [1, 2, 4, 5].map { ($0, chordNoteNames(rootPosition(key, degree: $0))) })
        let prompt = askFirst
            ? "In \(key.displayName), which chord should come before this chord (I) to make a \(type.rawValue) cadence?"
            : "In \(key.displayName), this chord is \(romanNumerals[shownDegree] ?? "I"). Which chord should follow it to make an imperfect cadence?"
        let answerRoman = romanNumerals[answerDegree] ?? "V"
        return QuestionFactory.make(
            id: "g5_cadence_choice_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "cadence_choose:\(type.rawValue)",
            prompt: prompt,
            stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: shown, duration: 4.0)]),
            correct: names[answerDegree] ?? "",
            distractors: [1, 2, 4, 5].filter { $0 != answerDegree }.compactMap { names[$0] },
            rng: &rng,
            feedback: .init(
                category: .cadenceMisidentification,
                explanation: "1. Recall the cadence rule: \(type == .imperfect ? "an" : "a") \(type.rawValue) cadence is \(type == .perfect ? "V–I" : type == .plagal ? "IV–I" : "any chord–V"). 2. Count to degree \(answerDegree) (\(answerRoman)) in \(key.displayName). 3. Build the triad: \(names[answerDegree] ?? "").\(key.mode == .minor && answerDegree == 5 ? " Remember to raise the 7th in minor V." : "")",
                socratic: "Which degree does \(indefiniteArticle(for: type.rawValue)) \(type.rawValue) cadence need, and which notes make that chord in \(key.displayName)?",
                chips: ["Which degree is needed?", "Build the triad", "Walk me through it"],
                perOption: { opt in
                    if let wrongDeg = names.first(where: { $0.value == opt })?.key {
                        return "\(opt) is chord \(romanNumerals[wrongDeg] ?? "?") in \(key.displayName), not chord \(answerRoman) (\(names[answerDegree] ?? ""))."
                    }
                    return nil
                }
            ),
            confusableGroupID: "cadences_perfect_plagal_imperfect",
            reason: ctx.reason
        )
    }
}
