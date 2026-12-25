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
}

public struct TermEntry: Codable, Hashable, Sendable, Identifiable {
    public var id: String { "\(grade)_\(term)" }
    public let grade: Int
    public let term: String
    public let abbr: String?
    public let meaning: String
    public let language: String
}

public enum Grade5QuestionGenerator {
    /// Generates a deterministic Grade 5 question for any of the 7 exam sections.
    public static func generate(
        section: Grade5Section,
        seed: UInt64,
        includeFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        var rng = SeededRNG(seed: seed)
        switch section {
        case .keysAndScales:
            return generateKeySignatureQuestion(seed: seed, rng: &rng, foundation: includeFoundationRepair, reason: pedagogicalReason)
        case .pitchAndTransposition:
            if includeFoundationRepair || seed % 2 == 0 {
                return generateTenorClefNoteQuestion(seed: seed, rng: &rng, foundation: includeFoundationRepair, reason: pedagogicalReason)
            } else {
                return generateTransposingInstrumentQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            }
        case .rhythm:
            return generateIrregularMetreQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
        case .intervals:
            return generateIntervalQuestion(seed: seed, rng: &rng, foundation: includeFoundationRepair, reason: pedagogicalReason)
        case .chordsAndCadences:
            return generateChordInversionQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
        case .termsAndSigns:
            return generateTermsQuestion(seed: seed, rng: &rng, foundation: includeFoundationRepair, reason: pedagogicalReason)
        case .musicInContext:
            return generateMusicInContextQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
        }
    }

    /// Generates a targeted question for a specific curriculum atom ID (e.g. from `grade5-lessons.json`).
    public static func generate(
        forAtomID atomID: String,
        seed: UInt64,
        isFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        let section = CurriculumStore.shared.lesson(containingAtom: atomID)?.section ?? .keysAndScales
        return generate(
            section: section,
            seed: seed,
            includeFoundationRepair: isFoundationRepair,
            pedagogicalReason: pedagogicalReason
        )
    }

    // MARK: - 1. Keys & Scales (15 marks)
    private static func generateKeySignatureQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        foundation: Bool,
        reason: String?
    ) -> ExerciseQuestion {
        let pool = foundation
            ? KeySignature.allGrade5Keys.filter { abs($0.accidentalsCount) <= 3 }
            : KeySignature.allGrade5Keys.filter { abs($0.accidentalsCount) >= 3 }
        let target = rng.pick(pool)
        let clef: Clef = rng.pick([.treble, .bass, .alto, .tenor])

        var distractors: [String] = []
        if let rel = target.relativePair {
            distractors.append(rel.displayName)
        }
        let sameModePool = KeySignature.allGrade5Keys.filter {
            $0.mode == target.mode && $0.id != target.id
        }
        while distractors.count < 3 {
            let candidate = rng.pick(sameModePool).displayName
            if candidate != target.displayName && !distractors.contains(candidate) {
                distractors.append(candidate)
            }
        }

        let (options, correctIndex) = shuffleOptions(correct: target.displayName, distractors: distractors, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            let isRelative = opt == target.relativePair?.displayName
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .keySignatureOmission,
                section: .keysAndScales,
                expectedAnswer: target.displayName,
                submittedAnswer: opt,
                deterministicExplanation: isRelative
                    ? "\(opt) shares this key signature, but the question asks for the \(target.mode.rawValue) key (\(target.displayName))."
                    : "Count the \(abs(target.accidentalsCount)) \(target.accidentalsCount >= 0 ? "sharps" : "flats") carefully — that gives \(target.displayName).",
                socraticPrompt: isRelative
                    ? "You spotted the right number of accidentals—now check whether the question asks for major or minor."
                    : "Count the accidentals in the key signature from left to right before naming the tonic.",
                reasoningChips: ["Check major vs minor", "Count the accidentals", "Walk me through it"],
                highlightKeySigIndex: target.accidentalsCount == 0 ? nil : abs(target.accidentalsCount) - 1
            )
        }

        return ExerciseQuestion(
            id: "g5_keys_\(seed)",
            section: .keysAndScales,
            atomID: "key_sig:\(target.id)",
            prompt: "Which \(target.mode.rawValue) key has this key signature?",
            stave: StaveScore(clef: clef, keySignature: target, notes: []),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "relative_major_minor",
            isFoundationRepair: foundation,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 2. Pitch & Transposition (10 marks)
    private static func generateTenorClefNoteQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        foundation: Bool,
        reason: String?
    ) -> ExerciseQuestion {
        let clef: Clef = foundation ? rng.pick([.treble, .bass, .alto]) : .tenor
        let noteOptions: [Pitch] = [
            Pitch(letter: .c, octave: 4),
            Pitch(letter: .d, octave: 4),
            Pitch(letter: .e, octave: 4),
            Pitch(letter: .f, octave: 3),
            Pitch(letter: .g, octave: 3),
            Pitch(letter: .a, octave: 3),
            Pitch(letter: .b, octave: 3),
        ]
        let target = rng.pick(noteOptions)
        let trebleReading = Pitch(
            letter: NoteLetter.from(diatonicIndex: target.diatonicStep + (Clef.treble.bottomLineDiatonicStep - clef.bottomLineDiatonicStep)),
            octave: target.octave
        )

        var distractors: [String] = []
        if trebleReading.pitchClassName != target.pitchClassName {
            distractors.append(trebleReading.pitchClassName)
        }
        let otherLetters = NoteLetter.allCases.map(\.rawValue).filter {
            $0 != target.pitchClassName && !distractors.contains($0)
        }
        while distractors.count < 3 {
            distractors.append(rng.pick(otherLetters.filter { !distractors.contains($0) }))
        }

        let useProduction = !foundation && (seed % 3 == 1)
        let options: [String]
        let correctIndex: Int
        if useProduction {
            options = NoteLetter.allCases.map(\.rawValue)
            correctIndex = options.firstIndex(of: target.pitchClassName) ?? 0
        } else {
            (options, correctIndex) = shuffleOptions(correct: target.pitchClassName, distractors: distractors, rng: &rng)
        }
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .clefMisread,
                section: .pitchAndTransposition,
                expectedAnswer: target.pitchClassName,
                submittedAnswer: opt,
                deterministicExplanation: "In the \(clef.title.lowercased()) clef, Middle C sits on line \(clef == .tenor ? "4" : "3"). Counting from Middle C gives \(target.pitchClassName).",
                socraticPrompt: "Check the clef first—where does Middle C sit on this stave?",
                reasoningChips: ["Locate Middle C", "Count lines from C4", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_pitch_clef_\(seed)",
            section: .pitchAndTransposition,
            atomID: "clef:\(clef.rawValue)_\(target.pitchClassName)",
            prompt: "Name this note in the \(clef.title.lowercased()) clef.",
            stave: StaveScore(clef: clef, notes: [StaveNote(pitches: [target], duration: 4.0)]),
            options: options,
            correctIndex: correctIndex,
            interactionMode: useProduction ? .noteLetterProduction : .multipleChoice,
            confusableGroupID: "alto_vs_tenor_clef",
            isFoundationRepair: foundation,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateTransposingInstrumentQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let instrument = rng.pick(TheoryCalculator.TransposingInstrument.allCases)
        let concertNotes: [Pitch] = [
            Pitch(letter: .c, octave: 4),
            Pitch(letter: .d, octave: 4),
            Pitch(letter: .f, octave: 4),
            Pitch(letter: .g, octave: 4),
            Pitch(letter: .b, accidental: .flat, octave: 4),
        ]
        let concert = rng.pick(concertNotes)
        let written = instrument.writtenFromConcert(concert)
        let wrongDirection = instrument.concertFromWritten(concert)

        var distractors: [String] = [wrongDirection.pitchClassName]
        let pool = ["C", "D", "E♭", "E", "F", "G", "A", "B♭", "B"].filter {
            $0 != written.pitchClassName && !distractors.contains($0)
        }
        while distractors.count < 3 {
            distractors.append(rng.pick(pool.filter { !distractors.contains($0) }))
        }

        let (options, correctIndex) = shuffleOptions(correct: written.pitchClassName, distractors: distractors, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .transpositionDirection,
                section: .pitchAndTransposition,
                expectedAnswer: written.pitchClassName,
                submittedAnswer: opt,
                deterministicExplanation: "\(instrument.rawValue) sounds lower than written, so the written note must be higher than concert pitch (\(concert.pitchClassName) → \(written.pitchClassName)).",
                socraticPrompt: "Does a \(instrument.rawValue) sound higher or lower than its written pitch?",
                reasoningChips: ["Written is higher", "Count the interval up", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_pitch_trans_\(seed)",
            section: .pitchAndTransposition,
            atomID: "transposing:\(instrument.rawValue)",
            prompt: "A \(instrument.rawValue) plays concert \(concert.pitchClassName). Which written note should be on the stave?",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [concert], duration: 4.0)], instrumentProgram: "clarinet"),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "transposing_instruments_bb_a_f",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 3. Rhythm (10 marks)
    private static func generateIrregularMetreQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(TimeSignature, String, [String])] = [
            (TimeSignature(5, 4), "Irregular quintuple", ["Simple duple", "Compound duple", "Irregular septuple"]),
            (TimeSignature(7, 8), "Irregular septuple", ["Compound triple", "Irregular quintuple", "Simple quadruple"]),
            (TimeSignature(5, 8), "Irregular quintuple", ["Simple triple", "Compound duple", "Irregular septuple"]),
            (TimeSignature(7, 4), "Irregular septuple", ["Simple triple", "Compound quadruple", "Irregular quintuple"]),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .irregularBeaming,
                section: .rhythm,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "\(chosen.0.display) has \(chosen.0.numerator) beats per bar, which cannot be divided into equal groups of 2 or 3 — so it is \(chosen.1.lowercased()).",
                socraticPrompt: "Can \(chosen.0.numerator) beats split into equal groups of 2 or 3?",
                reasoningChips: ["Count beats per bar", "Check 5 vs 7 beats", "Walk me through it"]
            )
        }

        return ExerciseQuestion(
            id: "g5_rhythm_\(seed)",
            section: .rhythm,
            atomID: "irregular_metre:\(chosen.0.display)",
            prompt: "How is the time signature \(chosen.0.display) classified?",
            stave: StaveScore(
                clef: .treble,
                timeSignature: chosen.0,
                notes: [
                    StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0),
                ]
            ),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "simple_compound_irregular",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 4. Intervals (10 marks)
    private static func generateIntervalQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        foundation: Bool,
        reason: String?
    ) -> ExerciseQuestion {
        let keySig = KeySignature(tonic: .f, tonicAccidental: .natural, mode: .major, accidentalsCount: -1)
        let pairs: [(Pitch, Pitch, String, [String])] = [
            (
                Pitch(letter: .b, accidental: .flat, octave: 4),
                Pitch(letter: .e, octave: 5),
                "Augmented 4th",
                ["Perfect 4th", "Major 3rd", "Diminished 5th"]
            ),
            (
                Pitch(letter: .f, octave: 4),
                Pitch(letter: .a, octave: 5),
                "Major 10th",
                ["Minor 10th", "Major 3rd", "Perfect 11th"]
            ),
            (
                Pitch(letter: .d, octave: 4),
                Pitch(letter: .c, octave: 5),
                "Minor 7th",
                ["Major 7th", "Minor 6th", "Diminished 7th"]
            ),
            (
                Pitch(letter: .c, octave: 4),
                Pitch(letter: .e, accidental: .flat, octave: 5),
                "Minor 10th",
                ["Major 10th", "Minor 9th", "Augmented 9th"]
            ),
        ]
        let chosen = rng.pick(pairs)
        let useFKeySig = chosen.0.letter == .b && chosen.0.accidental == .flat
        let (options, correctIndex) = shuffleOptions(correct: chosen.2, distractors: chosen.3, rng: &rng)

        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: useFKeySig ? .keySignatureOmission : .compoundIntervalArithmetic,
                section: .intervals,
                expectedAnswer: chosen.2,
                submittedAnswer: opt,
                deterministicExplanation: useFKeySig
                    ? "The key signature makes B into B♭. From B♭ up to E is 6 semitones (an Augmented 4th, not a Perfect 4th)."
                    : "Count both the letter span and semitones from \(chosen.0.displayName) to \(chosen.1.displayName): \(chosen.2).",
                socraticPrompt: useFKeySig
                    ? "Count carefully from the bottom note—does the key signature alter that B before you measure the distance to E?"
                    : "Check whether the top note sits more than an octave above the bottom note.",
                reasoningChips: useFKeySig
                    ? ["Check the key signature", "Count semitones from B♭", "Walk me through it"]
                    : ["Reduce by an octave", "Check major/minor quality", "Walk me through it"],
                highlightKeySigIndex: useFKeySig ? 0 : nil,
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_interval_\(seed)",
            section: .intervals,
            atomID: "interval:\(chosen.2)",
            prompt: "Name this harmonic interval.",
            stave: StaveScore(
                clef: .treble,
                keySignature: useFKeySig ? keySig : nil,
                notes: [
                    StaveNote(
                        pitches: [chosen.0, chosen.1],
                        duration: 4.0,
                        printedAccidental: (!useFKeySig && chosen.1.accidental != .natural) ? chosen.1.accidental : nil
                    )
                ],
                highlightKeySigIndex: useFKeySig ? 0 : nil
            ),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "compound_intervals",
            isFoundationRepair: foundation,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 5. Chords & Cadences (10 marks)
    private static func generateChordInversionQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, [Pitch], String, [String])] = [
            ("C major", [Pitch(letter: .e, octave: 4), Pitch(letter: .g, octave: 4), Pitch(letter: .c, octave: 5)], "Ib", ["Ia", "Ic", "Vb"]),
            ("C major", [Pitch(letter: .g, octave: 4), Pitch(letter: .c, octave: 5), Pitch(letter: .e, octave: 5)], "Ic", ["Ia", "Ib", "Va"]),
            ("G major", [Pitch(letter: .f, accidental: .sharp, octave: 4), Pitch(letter: .a, octave: 4), Pitch(letter: .d, octave: 5)], "Vb", ["Va", "Vc", "IVb"]),
            ("F major", [Pitch(letter: .f, octave: 4), Pitch(letter: .b, accidental: .flat, octave: 4), Pitch(letter: .d, octave: 5)], "IVc", ["IVa", "IVb", "Ic"]),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.2, distractors: chosen.3, rng: &rng)

        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .chordInversionConfusion,
                section: .chordsAndCadences,
                expectedAnswer: chosen.2,
                submittedAnswer: opt,
                deterministicExplanation: "Stack the triad into 3rds to find the root, then check which chord member is in the bass: root = a, 3rd = b, 5th = c (\(chosen.2)).",
                socraticPrompt: "Look at the lowest note first—is it the root, the 3rd, or the 5th of the triad?",
                reasoningChips: ["Find the root in 3rds", "Check the bass note", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_chord_\(seed)",
            section: .chordsAndCadences,
            atomID: "chord:\(chosen.2)",
            prompt: "In \(chosen.0), identify this chord and its inversion.",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: chosen.1, duration: 4.0)]),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "chord_inversions_abc",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 6. Terms & Signs (10 marks)
    private static func generateTermsQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        foundation: Bool,
        reason: String?
    ) -> ExerciseQuestion {
        let allTerms = CurriculumStore.shared.allTerms
        if !allTerms.isEmpty {
            let pool = foundation
                ? allTerms.filter { $0.grade <= 4 }
                : (allTerms.filter { $0.grade == 5 }.isEmpty ? allTerms : allTerms.filter { $0.grade == 5 })
            let target = rng.pick(pool)
            let distractorPool = allTerms.filter { candidate in
                candidate.meaning.lowercased() != target.meaning.lowercased()
                    && (target.confusableGroupIndex == nil || candidate.confusableGroupIndex != target.confusableGroupIndex)
            }
            var distractors: [String] = []
            var guardCount = 0
            while distractors.count < 3 && guardCount < 40 && !distractorPool.isEmpty {
                guardCount += 1
                let cand = rng.pick(distractorPool).meaning
                if !distractors.contains(cand) {
                    distractors.append(cand)
                }
            }
            let (options, correctIndex) = shuffleOptions(correct: target.meaning, distractors: distractors, rng: &rng)
            var diagnostics: [Int: DiagnosticPayload] = [:]
            for (i, opt) in options.enumerated() where i != correctIndex {
                diagnostics[i] = DiagnosticPayload(
                    errorCategory: .termConfusion,
                    section: .termsAndSigns,
                    expectedAnswer: target.meaning,
                    submittedAnswer: opt,
                    deterministicExplanation: "\"\(target.term)\" (\(target.language), Grade \(target.grade)) means \"\(target.meaning)\".",
                    socraticPrompt: "Think about \(target.language) expression and tempo roots—does \"\(target.term)\" describe speed, dynamics, or character?",
                    reasoningChips: ["Speed vs mood", "Language clue", "Walk me through it"]
                )
            }
            return ExerciseQuestion(
                id: "g5_terms_\(seed)",
                section: .termsAndSigns,
                atomID: "term:\(target.term)",
                prompt: "What does the musical term \"\(target.term)\" mean?",
                stave: nil,
                options: options,
                correctIndex: correctIndex,
                confusableGroupID: target.confusableGroupIndex.map { "terms_group_\($0)" },
                isFoundationRepair: foundation,
                pedagogicalReason: reason,
                diagnosticsByOption: diagnostics
            )
        }

        let bank: [(String, String, [String])] = [
            ("morendo", "dying", ["broadly", "reinforcing, with more emphasis", "at choice, freely"]),
            ("langsam", "slow", ["lively", "fast", "at a moderate speed"]),
            ("schnell", "fast", ["slow", "sad", "tenderly"]),
            ("smorzando", "muffling, damping the tone", ["dying", "with vigour", "suddenly"]),
            ("attacca", "go straight on to the next section", ["at choice, freely", "broadly", "returning to the original speed"]),
            ("ruhig", "peaceful", ["agitated", "lively", "fast"]),
        ]
        let chosen = rng.pick(bank)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)

        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .termConfusion,
                section: .termsAndSigns,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "\"\(chosen.0)\" means \"\(chosen.1)\".",
                socraticPrompt: "Pair the root word of \"\(chosen.0)\" with its character—is it about speed, volume, or mood?",
                reasoningChips: ["Speed vs mood", "Compare German/Italian", "Walk me through it"]
            )
        }

        return ExerciseQuestion(
            id: "g5_terms_\(seed)",
            section: .termsAndSigns,
            atomID: "term:\(chosen.0)",
            prompt: "What does the musical term \"\(chosen.0)\" mean?",
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "grade5_terms_de_it",
            isFoundationRepair: foundation,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 7. Music in Context (10 marks)
    private static func generateMusicInContextQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let questions: [(String, String, [String], Clef, KeySignature, [StaveNote])] = [
            (
                "Which cadence is implied by the final two chords in this Mozart-style phrase?",
                "Perfect (V–I)",
                ["Plagal (IV–I)", "Imperfect (ends on V)", "Interrupted (V–VI)"],
                .treble,
                KeySignature(tonic: .g, tonicAccidental: .natural, mode: .major, accidentalsCount: 1),
                [
                    StaveNote(pitches: [Pitch(letter: .d, octave: 4), Pitch(letter: .f, accidental: .sharp, octave: 4), Pitch(letter: .a, octave: 4)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .g, octave: 4), Pitch(letter: .b, octave: 4), Pitch(letter: .d, octave: 5)], duration: 2.0),
                ]
            ),
            (
                "In this Schubert-style excerpt in B♭ major, which instrument plays at the written pitch shown?",
                "Clarinet in B♭ (sounds a major 2nd lower)",
                ["Horn in F", "Oboe", "Bassoon"],
                .treble,
                KeySignature(tonic: .c, tonicAccidental: .natural, mode: .major, accidentalsCount: 0),
                [
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .d, octave: 5)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .e, octave: 5)], duration: 2.0),
                ]
            ),
        ]
        let chosen = rng.pick(questions)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .cadenceMisidentification,
                section: .musicInContext,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "Check the key signature and harmonic motion in the score excerpt: \(chosen.1).",
                socraticPrompt: "Look at the key signature and the final chord's root before choosing.",
                reasoningChips: ["Check the key signature", "Inspect the final chord", "Walk me through it"],
                highlightNoteIndex: 1
            )
        }

        return ExerciseQuestion(
            id: "g5_context_\(seed)",
            section: .musicInContext,
            atomID: "context:excerpt_\(seed % 2)",
            prompt: chosen.0,
            stave: StaveScore(clef: chosen.3, keySignature: chosen.4, notes: chosen.5),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: nil,
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func shuffleOptions(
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
