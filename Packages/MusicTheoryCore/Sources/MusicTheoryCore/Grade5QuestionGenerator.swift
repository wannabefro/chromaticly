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
    /// Generates a deterministic question covering the official ABRSM syllabus for `grade` (Grades 1–5).
    public static func generate(
        section: Grade5Section,
        grade: ExamGrade = .grade5,
        seed: UInt64,
        includeFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        if grade != .grade5 {
            return Grade1To4QuestionGenerator.generate(
                section: section,
                grade: grade,
                seed: seed,
                includeFoundationRepair: includeFoundationRepair,
                pedagogicalReason: pedagogicalReason
            )
        }
        var rng = SeededRNG(seed: seed)
        switch section {
        case .keysAndScales:
            switch seed % 4 {
            case 0: return generateKeySignatureQuestion(seed: seed, rng: &rng, foundation: includeFoundationRepair, reason: pedagogicalReason)
            case 1: return generateMinorScaleQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            case 2: return generateTechnicalDegreeQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            default: return generateChromaticScaleQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            }
        case .pitchAndTransposition:
            if includeFoundationRepair {
                return generateTenorClefNoteQuestion(seed: seed, rng: &rng, foundation: true, reason: pedagogicalReason)
            }
            switch seed % 4 {
            case 0: return generateTenorClefNoteQuestion(seed: seed, rng: &rng, foundation: false, reason: pedagogicalReason)
            case 1: return generateTransposingInstrumentQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            case 2: return generateEnharmonicQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            default: return generateClefTranspositionQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            }
        case .rhythm:
            switch seed % 4 {
            case 0: return generateIrregularMetreQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            case 1: return generateTupletEquivalenceQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            case 2: return generateValueRewritingQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            default: return generateBarCompletionQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            }
        case .intervals:
            return generateIntervalQuestion(seed: seed, rng: &rng, foundation: includeFoundationRepair, reason: pedagogicalReason)
        case .chordsAndCadences:
            if seed % 2 == 0 {
                return generateChordInversionQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            } else {
                return generateCadenceQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            }
        case .termsAndSigns:
            if includeFoundationRepair {
                return generateTermsQuestion(seed: seed, rng: &rng, foundation: true, reason: pedagogicalReason)
            }
            switch seed % 3 {
            case 0: return generateTermsQuestion(seed: seed, rng: &rng, foundation: false, reason: pedagogicalReason)
            case 1: return generateOrnamentQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            default: return generateInstrumentKnowledgeQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
            }
        case .musicInContext:
            return generateMusicInContextQuestion(seed: seed, rng: &rng, reason: pedagogicalReason)
        }
    }

    /// Generates a targeted question for a specific curriculum atom ID (e.g. from `grade5-lessons.json`).
    public static func generate(
        forAtomID atomID: String,
        grade: ExamGrade = .grade5,
        seed: UInt64,
        isFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        let section = CurriculumStore.shared.lesson(containingAtom: atomID)?.section ?? .keysAndScales
        return generate(
            section: section,
            grade: grade,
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

    private static func generateMinorScaleQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, String, [String], KeySignature, [StaveNote])] = [
            (
                "In D♯ harmonic minor, which accidental is needed on the 7th degree (leading note)?",
                "C𝄪 (C double-sharp)",
                ["C♯", "C♮", "D♮"],
                KeySignature(tonic: .d, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 6),
                [StaveNote(pitches: [Pitch(letter: .d, accidental: .sharp, octave: 4)], duration: 4.0)]
            ),
            (
                "In F♯ melodic minor ascending, which two notes are raised compared with the key signature?",
                "D♯ and E♯",
                ["D♮ and E♮", "D♯ and E♮", "C𝄪 and D♯"],
                KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 3),
                [StaveNote(pitches: [Pitch(letter: .f, accidental: .sharp, octave: 4)], duration: 4.0)]
            ),
            (
                "In E♭ harmonic minor, what is the raised 7th degree?",
                "D♮",
                ["D♭", "D♯", "C♮"],
                KeySignature(tonic: .e, tonicAccidental: .flat, mode: .minor, accidentalsCount: -6),
                [StaveNote(pitches: [Pitch(letter: .e, accidental: .flat, octave: 4)], duration: 4.0)]
            ),
            (
                "In C minor melodic descending, how are the 7th and 6th degrees written?",
                "B♭ and A♭",
                ["B♮ and A♮", "B♮ and A♭", "B♭ and A♮"],
                KeySignature(tonic: .c, tonicAccidental: .natural, mode: .minor, accidentalsCount: -3),
                [StaveNote(pitches: [Pitch(letter: .c, accidental: .natural, octave: 5)], duration: 4.0)]
            ),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .keySignatureOmission,
                section: .keysAndScales,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "Harmonic minor raises the 7th by a semitone; melodic minor raises 6th & 7th ascending and restores the key signature descending (\(chosen.1)).",
                socraticPrompt: "Check whether the scale is harmonic or melodic, and whether the key signature already has a sharp or flat on that letter.",
                reasoningChips: ["Harmonic = raised 7th", "Melodic ascending vs descending", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }
        return ExerciseQuestion(
            id: "g5_minor_scale_\(seed)",
            section: .keysAndScales,
            atomID: "minor_scale:\(seed % 4)",
            prompt: chosen.0,
            stave: StaveScore(clef: .treble, keySignature: chosen.3, notes: chosen.4),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "harmonic_vs_melodic_minor",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateTechnicalDegreeQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let degrees = [
            (1, "Tonic"), (2, "Supertonic"), (3, "Mediant"), (4, "Subdominant"),
            (5, "Dominant"), (6, "Submediant"), (7, "Leading note"),
        ]
        let keys: [(String, [String])] = [
            ("F♯ major", ["F♯", "G♯", "A♯", "B", "C♯", "D♯", "E♯"]),
            ("G♭ major", ["G♭", "A♭", "B♭", "C♭", "D♭", "E♭", "F"]),
            ("B major", ["B", "C♯", "D♯", "E", "F♯", "G♯", "A♯"]),
            ("D♭ major", ["D♭", "E♭", "F", "G♭", "A♭", "B♭", "C"]),
        ]
        let chosenKey = rng.pick(keys)
        let degIdx = Int(rng.next() % 7)
        let degreeName = degrees[degIdx].1
        let correctNote = chosenKey.1[degIdx]

        var distractors: [String] = []
        while distractors.count < 3 {
            let cand = rng.pick(chosenKey.1)
            if cand != correctNote && !distractors.contains(cand) {
                distractors.append(cand)
            }
        }
        let (options, correctIndex) = shuffleOptions(correct: correctNote, distractors: distractors, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .keySignatureOmission,
                section: .keysAndScales,
                expectedAnswer: correctNote,
                submittedAnswer: opt,
                deterministicExplanation: "In \(chosenKey.0), degree \(degIdx + 1) (\(degreeName)) is \(correctNote).",
                socraticPrompt: "Count up from the tonic (\(chosenKey.1[0])) using the key signature of \(chosenKey.0) to degree \(degIdx + 1).",
                reasoningChips: ["Count from tonic", "Check key signature", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_degree_\(seed)",
            section: .keysAndScales,
            atomID: "degree:\(degreeName)",
            prompt: "What is the \(degreeName.lowercased()) note of \(chosenKey.0)?",
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "technical_degree_names",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateChromaticScaleQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, String, [String])] = [
            (
                "Which rule must a correctly written chromatic scale always follow?",
                "No letter name may appear more than twice in a row",
                ["Every note must use sharps ascending", "Every note must use flats ascending", "Each letter name appears only once"]
            ),
            (
                "In a chromatic scale starting on C, which note correctly completes F♯ – ? – G♯ without repeating any letter three times?",
                "G♮",
                ["F𝄪", "A𝄫", "G♭"]
            ),
            (
                "Which note correctly fills the chromatic step between A♭ and B♭ without repeating a letter three times?",
                "A♮",
                ["G𝄪", "B𝄫", "A♯"]
            ),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .enharmonicMisspelling,
                section: .keysAndScales,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "A chromatic scale has 12 semitones and never uses the same letter name three times in succession (\(chosen.1)).",
                socraticPrompt: "Check the adjacent letters—does your choice cause the same letter to appear three times in a row?",
                reasoningChips: ["Max 2 per letter", "Check adjacent notes", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_chromatic_\(seed)",
            section: .keysAndScales,
            atomID: "chromatic:spelling",
            prompt: chosen.0,
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "chromatic_spelling",
            isFoundationRepair: false,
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
        let clef: Clef = foundation ? rng.pick([.treble, .bass, .alto]) : rng.pick([.tenor, .alto])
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
        let middleCReference: String
        switch clef {
        case .treble: middleCReference = "In the treble clef, Middle C sits on one ledger line below the stave."
        case .bass:   middleCReference = "In the bass clef, Middle C sits on one ledger line above the stave."
        case .alto:   middleCReference = "In the alto clef, Middle C sits on line 3."
        case .tenor:  middleCReference = "In the tenor clef, Middle C sits on line 4."
        }
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .clefMisread,
                section: .pitchAndTransposition,
                expectedAnswer: target.pitchClassName,
                submittedAnswer: opt,
                deterministicExplanation: "\(middleCReference) Counting from Middle C gives \(target.pitchClassName).",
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

    private static func generateEnharmonicQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let pairs: [(Pitch, String, [String])] = [
            (Pitch(letter: .e, accidental: .sharp, octave: 4), "F♮", ["E♮", "F♯", "E♭"]),
            (Pitch(letter: .c, accidental: .flat, octave: 5), "B♮", ["C♮", "B♭", "A♯"]),
            (Pitch(letter: .c, accidental: .doubleSharp, octave: 4), "D♮", ["C♯", "D♯", "D♭"]),
            (Pitch(letter: .b, accidental: .doubleFlat, octave: 4), "A♮", ["B♭", "A♭", "G♯"]),
            (Pitch(letter: .f, accidental: .doubleSharp, octave: 4), "G♮", ["F♯", "G♯", "A♭"]),
        ]
        let chosen = rng.pick(pairs)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .enharmonicMisspelling,
                section: .pitchAndTransposition,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "\(chosen.0.displayName) has the exact same sounding pitch as \(chosen.1).",
                socraticPrompt: "Picture a piano keyboard—remember E–F and B–C have no black key between them, and double sharps/flats move two semitones.",
                reasoningChips: ["Check semitone steps", "Picture the keyboard", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }
        return ExerciseQuestion(
            id: "g5_enharmonic_\(seed)",
            section: .pitchAndTransposition,
            atomID: "enharmonic:\(chosen.0.pitchClassName)",
            prompt: "Which note is enharmonically equivalent to \(chosen.0.pitchClassName)?",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [chosen.0], duration: 4.0, printedAccidental: chosen.0.accidental)]),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "enharmonics_double_acc",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateClefTranspositionQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(Clef, Pitch, String, [String])] = [
            (.tenor, Pitch(letter: .c, octave: 4), "Treble clef, one ledger line below the stave", ["Treble clef, 3rd space", "Bass clef, 2nd space", "Alto clef, 4th line"]),
            (.alto, Pitch(letter: .c, octave: 4), "Bass clef, one ledger line above the stave", ["Bass clef, 2nd space", "Treble clef, 3rd space", "Tenor clef, 3rd line"]),
            (.treble, Pitch(letter: .g, octave: 4), "Alto clef, top line (5th line)", ["Alto clef, 2nd line", "Bass clef, 4th line", "Tenor clef, 2nd line"]),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.2, distractors: chosen.3, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .clefMisread,
                section: .pitchAndTransposition,
                expectedAnswer: chosen.2,
                submittedAnswer: opt,
                deterministicExplanation: "Track Middle C (C4) across clefs: \(chosen.1.displayName) in \(chosen.0.title.lowercased()) clef sounds at the same pitch as \(chosen.2).",
                socraticPrompt: "Anchor on Middle C (C4) in both clefs—does your chosen position sit on the same octave?",
                reasoningChips: ["Locate Middle C", "Check octave register", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }
        return ExerciseQuestion(
            id: "g5_clef_trans_\(seed)",
            section: .pitchAndTransposition,
            atomID: "clef_trans:\(chosen.0.rawValue)",
            prompt: "Which position sounds at the exact same pitch (not an octave higher or lower) as this \(chosen.0.title.lowercased())-clef note?",
            stave: StaveScore(clef: chosen.0, notes: [StaveNote(pitches: [chosen.1], duration: 4.0)]),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "alto_vs_tenor_clef",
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
                notes: []
            ),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "simple_compound_irregular",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateTupletEquivalenceQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, String, [String])] = [
            ("In 6/8 time, a duplet of two quavers takes the time of how many normal quavers?", "3 quavers (one dotted crotchet)", ["2 quavers", "4 quavers", "6 quavers"]),
            ("In 3/4 time, a quintuplet of five semiquavers takes the time of how many normal semiquavers?", "4 semiquavers (one crotchet)", ["5 semiquavers", "3 semiquavers", "6 semiquavers"]),
            ("In 9/8 time, a quadruplet of four quavers fills one dotted-crotchet beat, equal to how many normal quavers?", "3 quavers", ["4 quavers", "2 quavers", "6 quavers"]),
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
                deterministicExplanation: "Duplets in compound time play 2 in the time of 3; quintuplets in simple time play 5 in the time of 4 (\(chosen.1)).",
                socraticPrompt: "Compare the tuplet number against the normal beat subdivision of the time signature.",
                reasoningChips: ["Compound = 3 per beat", "Simple = 2 or 4 per beat", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_tuplet_\(seed)",
            section: .rhythm,
            atomID: "tuplet:equivalence",
            prompt: chosen.0,
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "duplet_triplet_quintuplet",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateValueRewritingQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, String, [String])] = [
            ("If a passage in 3/4 time is rewritten in notes of half the value, what is the new time signature?", "3/8", ["3/2", "6/8", "3/16"]),
            ("If a passage in 6/8 time is rewritten in notes of twice the value, what is the new time signature?", "6/4", ["6/16", "3/4", "12/8"]),
            ("When rewriting in double note values, what does a dotted crotchet become?", "A dotted minim", ["A dotted quaver", "A minim", "A breve"]),
            ("When rewriting in half note values, what does a semibreve become?", "A minim", ["A crotchet", "A breve", "A dotted minim"]),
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
                deterministicExplanation: "Halving note values doubles the bottom number of the time signature; doubling note values halves the bottom number (\(chosen.1)).",
                socraticPrompt: "Keep the number of beats per bar (top number) the same—only the beat unit changes.",
                reasoningChips: ["Top number stays same", "Half value = double denominator", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_rewrite_\(seed)",
            section: .rhythm,
            atomID: "rhythm:value_rewrite",
            prompt: chosen.0,
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "value_rewriting",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateBarCompletionQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(TimeSignature, String, String, [String], Double)] = [
            (TimeSignature(5, 8), "A bar of 5/8 contains one dotted crotchet. Which single rest completes the bar?", "Crotchet rest (2 quavers)", ["Quaver rest", "Dotted crotchet rest", "Minim rest"], 1.5),
            (TimeSignature(7, 8), "A bar of 7/8 contains a minim. Which rest value is needed to complete the bar?", "Dotted crotchet rest (3 quavers)", ["Crotchet rest", "Quaver rest", "Minim rest"], 2.0),
            (TimeSignature(6, 4), "A bar of 6/4 contains a dotted minim. Which single rest completes the bar?", "Dotted minim rest", ["Minim rest", "Semibreve rest", "Crotchet rest"], 3.0),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.2, distractors: chosen.3, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .irregularBeaming,
                section: .rhythm,
                expectedAnswer: chosen.2,
                submittedAnswer: opt,
                deterministicExplanation: "Subtract the sounding beats from \(chosen.0.display) to find the exact remaining duration: \(chosen.2).",
                socraticPrompt: "Convert everything into the bottom-number unit (e.g. quavers in \(chosen.0.display)) and subtract.",
                reasoningChips: ["Count total beats", "Convert to bottom unit", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_bar_complete_\(seed)",
            section: .rhythm,
            atomID: "rhythm:bar_completion",
            prompt: chosen.1,
            stave: StaveScore(clef: .treble, timeSignature: chosen.0, notes: [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: chosen.4)]),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "rest_completion",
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
        let clef: Clef = foundation ? .treble : rng.pick([.treble, .bass, .alto, .tenor])
        let lowerLetters: [NoteLetter] = [.c, .d, .e, .f, .g, .a, .b]
        let lowerLetter = rng.pick(lowerLetters)
        let lowerAcc: Accidental = rng.pick([.natural, .flat, .sharp])
        let baseOctave: Int
        switch clef {
        case .treble: baseOctave = (lowerLetter == .a || lowerLetter == .b) ? 3 : 4
        case .bass:   baseOctave = 2
        case .alto:   baseOctave = 3
        case .tenor:  baseOctave = 3
        }
        let lower = Pitch(letter: lowerLetter, accidental: lowerAcc, octave: baseOctave)

        // Generate simple (2nd..7th) or compound (9th..14th) intervals with valid Grade 5 qualities
        let maxStepSpan = foundation ? 6 : 13
        let stepSpan = 1 + Int(rng.next() % UInt64(maxStepSpan))
        let upperRaw = lower.diatonicStep + stepSpan
        let upperLetter = NoteLetter.from(diatonicIndex: upperRaw)
        let upperOctave = upperRaw / 7
        var upperAcc: Accidental = rng.pick([.natural, .flat, .sharp])
        var upper = Pitch(letter: upperLetter, accidental: upperAcc, octave: upperOctave)
        var expected = TheoryCalculator.intervalName(from: lower, to: upper)

        let validQualities: Set<String> = ["Major", "Minor", "Perfect", "Augmented", "Diminished"]
        if let firstWord = expected.split(separator: " ").first.map(String.init),
           !validQualities.contains(firstWord) || upper.midiNumber <= lower.midiNumber {
            // Fall back to natural upper accidental or natural lower+upper to guarantee standard Grade 5 quality
            upperAcc = .natural
            upper = Pitch(letter: upperLetter, accidental: .natural, octave: upperOctave)
            expected = TheoryCalculator.intervalName(from: lower, to: upper)
            if let fw = expected.split(separator: " ").first.map(String.init),
               !validQualities.contains(fw) || upper.midiNumber <= lower.midiNumber {
                upper = Pitch(letter: upperLetter, accidental: lower.accidental, octave: upperOctave)
                expected = TheoryCalculator.intervalName(from: lower, to: upper)
            }
        }

        let numberPart = expected.split(separator: " ").last.map(String.init) ?? "4th"
        let qualities = ["Major", "Minor", "Perfect", "Augmented", "Diminished"]
        var distractors: [String] = []
        let isPerfectFamily = ["4th", "5th", "octave", "11th", "12th", "15th"].contains(numberPart)
        for q in qualities where "\(q) \(numberPart)" != expected && distractors.count < 3 {
            if isPerfectFamily {
                if ["Perfect", "Augmented", "Diminished"].contains(q) {
                    distractors.append("\(q) \(numberPart)")
                }
            } else {
                if ["Major", "Minor", "Augmented", "Diminished"].contains(q) {
                    distractors.append("\(q) \(numberPart)")
                }
            }
        }
        let adjacentPerfects = ["Perfect 4th", "Perfect 5th", "Augmented 4th", "Diminished 5th", "Perfect 11th", "Perfect 12th"]
        for cand in adjacentPerfects where distractors.count < 3 && cand != expected && !distractors.contains(cand) {
            distractors.append(cand)
        }

        let (options, correctIndex) = shuffleOptions(correct: expected, distractors: distractors, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .compoundIntervalArithmetic,
                section: .intervals,
                expectedAnswer: expected,
                submittedAnswer: opt,
                deterministicExplanation: "In \(clef.title.lowercased()) clef, \(lower.displayName) up to \(upper.displayName) spans \(stepSpan + 1) letter names and \(upper.midiNumber - lower.midiNumber) semitones = \(expected).",
                socraticPrompt: "First check the clef and letter span (is it compound, over an octave?), then count the semitones carefully.",
                reasoningChips: ["Check the clef", "Reduce by an octave", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_interval_\(seed)",
            section: .intervals,
            atomID: "interval:\(expected)",
            prompt: "Name this harmonic interval in the \(clef.title.lowercased()) clef.",
            stave: StaveScore(
                clef: clef,
                notes: [
                    StaveNote(
                        pitches: [lower, upper],
                        duration: 4.0
                    )
                ]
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
        let cases: [(String, KeySignature?, [Pitch], String, [String])] = [
            ("C major", nil, [Pitch(letter: .e, octave: 4), Pitch(letter: .g, octave: 4), Pitch(letter: .c, octave: 5)], "Ib", ["Ia", "Ic", "Vb"]),
            ("C major", nil, [Pitch(letter: .g, octave: 4), Pitch(letter: .c, octave: 5), Pitch(letter: .e, octave: 5)], "Ic", ["Ia", "Ib", "Va"]),
            ("C major", nil, [Pitch(letter: .f, octave: 4), Pitch(letter: .a, octave: 4), Pitch(letter: .d, octave: 5)], "IIb", ["IIa", "IIc", "IVb"]),
            ("G major", KeySignature(tonic: .g, mode: .major, accidentalsCount: 1), [Pitch(letter: .f, accidental: .sharp, octave: 4), Pitch(letter: .a, octave: 4), Pitch(letter: .d, octave: 5)], "Vb", ["Va", "Vc", "IVb"]),
            ("F major", KeySignature(tonic: .f, mode: .major, accidentalsCount: -1), [Pitch(letter: .f, octave: 4), Pitch(letter: .b, accidental: .flat, octave: 4), Pitch(letter: .d, octave: 5)], "IVc", ["IVa", "IVb", "Ic"]),
            ("A minor", nil, [Pitch(letter: .g, accidental: .sharp, octave: 4), Pitch(letter: .b, octave: 4), Pitch(letter: .e, octave: 5)], "Vb", ["Va", "Vc", "IIb"]),
            ("D minor", KeySignature(tonic: .d, mode: .minor, accidentalsCount: -1), [Pitch(letter: .g, octave: 4), Pitch(letter: .b, accidental: .flat, octave: 4), Pitch(letter: .e, octave: 5)], "IIb", ["IIa", "IIc", "IVb"]),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.3, distractors: chosen.4, rng: &rng)

        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .chordInversionConfusion,
                section: .chordsAndCadences,
                expectedAnswer: chosen.3,
                submittedAnswer: opt,
                deterministicExplanation: "Stack the triad into 3rds to find the root (I, II, IV, or V), then check the bass note: root = a, 3rd = b, 5th = c (\(chosen.3)).",
                socraticPrompt: "Look at the lowest note first—is it the root, the 3rd, or the 5th of the triad?",
                reasoningChips: ["Find the root in 3rds", "Check the bass note", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_chord_\(seed)",
            section: .chordsAndCadences,
            atomID: "chord:\(chosen.3)",
            prompt: "In \(chosen.0), identify this chord and its inversion.",
            stave: StaveScore(clef: .treble, keySignature: chosen.1, notes: [StaveNote(pitches: chosen.2, duration: 4.0)]),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "chord_inversions_abc",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateCadenceQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, KeySignature?, [StaveNote], String, [String])] = [
            (
                "In C major, name the cadence formed by these two chords.",
                nil,
                [
                    StaveNote(pitches: [Pitch(letter: .g, octave: 4), Pitch(letter: .b, octave: 4), Pitch(letter: .d, octave: 5)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 4), Pitch(letter: .e, octave: 4), Pitch(letter: .g, octave: 4)], duration: 2.0),
                ],
                "Perfect cadence (V–I)",
                ["Plagal cadence (IV–I)", "Imperfect cadence (ends on V)", "Interrupted cadence (V–VI)"]
            ),
            (
                "In C major, name the cadence formed by these two chords.",
                nil,
                [
                    StaveNote(pitches: [Pitch(letter: .f, octave: 4), Pitch(letter: .a, octave: 4), Pitch(letter: .c, octave: 5)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 4), Pitch(letter: .e, octave: 4), Pitch(letter: .g, octave: 4)], duration: 2.0),
                ],
                "Plagal cadence (IV–I)",
                ["Perfect cadence (V–I)", "Imperfect cadence (ends on V)", "Interrupted cadence (V–VI)"]
            ),
            (
                "In G major, name the cadence formed by these two chords.",
                KeySignature(tonic: .g, mode: .major, accidentalsCount: 1),
                [
                    StaveNote(pitches: [Pitch(letter: .g, octave: 4), Pitch(letter: .b, octave: 4), Pitch(letter: .d, octave: 5)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .d, octave: 4), Pitch(letter: .f, accidental: .sharp, octave: 4), Pitch(letter: .a, octave: 4)], duration: 2.0),
                ],
                "Imperfect cadence (ends on V)",
                ["Perfect cadence (V–I)", "Plagal cadence (IV–I)", "Interrupted cadence (V–VI)"]
            ),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.3, distractors: chosen.4, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .cadenceMisidentification,
                section: .chordsAndCadences,
                expectedAnswer: chosen.3,
                submittedAnswer: opt,
                deterministicExplanation: "Identify both chord roots relative to the tonic: V–I = Perfect, IV–I = Plagal, anything ending on V = Imperfect (\(chosen.3)).",
                socraticPrompt: "Check the second chord first—does the phrase finish on the tonic (I) or the dominant (V)?",
                reasoningChips: ["Check final chord (I vs V)", "Identify first chord", "Walk me through it"],
                highlightNoteIndex: 1
            )
        }
        return ExerciseQuestion(
            id: "g5_cadence_\(seed)",
            section: .chordsAndCadences,
            atomID: "cadence:\(chosen.3)",
            prompt: chosen.0,
            stave: StaveScore(clef: .treble, keySignature: chosen.1, notes: chosen.2),
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "cadences_perfect_plagal_imperfect",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    // MARK: - 6. Terms, Signs & Instruments (10 marks)

    private static func generateTermsQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        foundation: Bool,
        reason: String?
    ) -> ExerciseQuestion {
        let allTerms = CurriculumStore.shared.allTerms
        if !allTerms.isEmpty {
            let promptable = allTerms.filter { !["pause", "repeat marks", "accent"].contains($0.term.lowercased()) }
            let pool = foundation
                ? promptable.filter { $0.grade <= 4 }
                : (promptable.filter { $0.grade == 5 }.isEmpty ? promptable : promptable.filter { $0.grade == 5 })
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
        ]
        let chosen = rng.pick(bank)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        return ExerciseQuestion(
            id: "g5_terms_\(seed)",
            section: .termsAndSigns,
            atomID: "term:\(chosen.0)",
            prompt: "What does the musical term \"\(chosen.0)\" mean?",
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            isFoundationRepair: foundation,
            pedagogicalReason: reason,
            diagnosticsByOption: [:]
        )
    }

    private static func generateOrnamentQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, String, [String])] = [
            ("Which ornament is written as a small quaver with a diagonal stroke through its stem and played as quickly as possible before the beat?", "Acciaccatura", ["Appoggiatura", "Upper mordent", "Turn"]),
            ("Which ornament takes half the value of the main note (or two-thirds of a dotted note) and leans on the beat?", "Appoggiatura", ["Acciaccatura", "Trill", "Lower mordent"]),
            ("Which ornament alternates rapidly between the written note and the note above it?", "Trill (tr)", ["Turn", "Lower mordent", "Acciaccatura"]),
            ("Which ornament plays: note above → main note → note below → main note?", "Turn", ["Upper mordent", "Lower mordent", "Appoggiatura"]),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .termConfusion,
                section: .termsAndSigns,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "\(chosen.1): \(chosen.0)",
                socraticPrompt: "Distinguish crushed grace notes (acciaccatura) from leaning beat-taking notes (appoggiatura) and 4-note turns.",
                reasoningChips: ["Acciaccatura vs Appoggiatura", "Count notes in ornament", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_ornament_\(seed)",
            section: .termsAndSigns,
            atomID: "ornament:\(chosen.1)",
            prompt: chosen.0,
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "ornaments_grade5",
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }

    private static func generateInstrumentKnowledgeQuestion(
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let cases: [(String, String, [String])] = [
            ("Which woodwind instrument uses a single reed?", "Clarinet", ["Oboe", "Bassoon", "Flute"]),
            ("Which brass instrument normally reads music in the bass clef and is non-transposing?", "Trombone", ["Horn in F", "Trumpet in B♭", "Clarinet in A"]),
            ("Which string instrument reads primarily in the alto clef?", "Viola", ["Violin", "Cello", "Double bass"]),
            ("What does \"con sordino\" instruct an orchestral player to do?", "Play with a mute", ["Play with the bow", "Pluck the strings", "Play an octave higher"]),
            ("Which percussion instrument produces definite pitch?", "Timpani", ["Side drum", "Cymbals", "Triangle"]),
        ]
        let chosen = rng.pick(cases)
        let (options, correctIndex) = shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: .termConfusion,
                section: .termsAndSigns,
                expectedAnswer: chosen.1,
                submittedAnswer: opt,
                deterministicExplanation: "\(chosen.1) is the correct orchestral answer.",
                socraticPrompt: "Group the instrument by family (woodwind reed type, string clef, or definite vs indefinite percussion).",
                reasoningChips: ["Check instrument family", "Check clef / reed", "Walk me through it"]
            )
        }
        return ExerciseQuestion(
            id: "g5_instrument_\(seed)",
            section: .termsAndSigns,
            atomID: "instrument:\(chosen.1)",
            prompt: chosen.0,
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            confusableGroupID: "orchestral_instruments",
            isFoundationRepair: false,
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
                "In this excerpt written for Clarinet in B♭, what is the sounding pitch of the first written note (C5)?",
                "B♭4 (a major 2nd lower)",
                ["D5 (a major 2nd higher)", "C5 (concert pitch)", "A4 (a minor 3rd lower)"],
                .treble,
                KeySignature(tonic: .c, tonicAccidental: .natural, mode: .major, accidentalsCount: 0),
                [
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .d, octave: 5)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .e, octave: 5)], duration: 2.0),
                ]
            ),
            (
                "If this three-sharp passage is in a minor key, what is the key?",
                "F♯ minor",
                ["A major", "C♯ minor", "D minor"],
                .treble,
                KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 3),
                [
                    StaveNote(pitches: [Pitch(letter: .f, accidental: .sharp, octave: 4)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .a, octave: 4)], duration: 1.0),
                    StaveNote(pitches: [Pitch(letter: .c, accidental: .sharp, octave: 5)], duration: 2.0),
                ]
            ),
            (
                "In this cello excerpt written in the tenor clef, what is the name of the first note?",
                "D4",
                ["B4", "G3", "C4"],
                .tenor,
                KeySignature(tonic: .c, tonicAccidental: .natural, mode: .major, accidentalsCount: 0),
                [
                    StaveNote(pitches: [Pitch(letter: .d, octave: 4)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 2.0),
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
                deterministicExplanation: "Check the clef, key signature, and harmonic motion in the score excerpt: \(chosen.1).",
                socraticPrompt: "Look at the clef, key signature, and final notes together before choosing.",
                reasoningChips: ["Check clef & key sig", "Inspect the melody/chords", "Walk me through it"],
                highlightNoteIndex: 0
            )
        }

        return ExerciseQuestion(
            id: "g5_context_\(seed)",
            section: .musicInContext,
            atomID: "context:excerpt_\(seed % 4)",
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
