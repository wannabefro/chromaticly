import Foundation

/// Cumulative ABRSM Grades 1–4 question generator (dispatched from `Grade5QuestionGenerator` when `grade != .grade5`).
enum Grade1To4QuestionGenerator {
    static func generate(
        section: Grade5Section,
        grade: ExamGrade,
        seed: UInt64,
        includeFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        var rng = SeededRNG(seed: seed)
        switch section {
        case .keysAndScales:
            return generateKeysAndScales(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        case .pitchAndTransposition:
            return generatePitch(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        case .rhythm:
            return generateRhythm(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        case .intervals:
            return generateInterval(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        case .chordsAndCadences:
            return generateChords(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        case .termsAndSigns:
            return generateTermsAndSigns(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        case .musicInContext:
            return generateContext(grade: grade, seed: seed, rng: &rng, reason: pedagogicalReason)
        }
    }

    // MARK: - 1. Keys & Scales

    private static func generateKeysAndScales(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        if grade == .grade1 {
            if seed % 2 == 0 {
                return keySignatureQuestion(grade: .grade1, seed: seed, rng: &rng, reason: reason)
            }
            let items: [(String, String, [String], KeySignature?, [StaveNote])] = [
                (
                    "In any major scale, between which scale degrees do the two semitones fall?",
                    "3–4 and 7–8",
                    ["2–3 and 6–7", "1–2 and 5–6", "4–5 and 7–8"],
                    KeySignature(tonic: .c, mode: .major, accidentalsCount: 0),
                    [
                        StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 1.0),
                        StaveNote(pitches: [Pitch(letter: .d, octave: 4)], duration: 1.0),
                        StaveNote(pitches: [Pitch(letter: .e, octave: 4)], duration: 1.0),
                        StaveNote(pitches: [Pitch(letter: .f, octave: 4)], duration: 1.0),
                    ]
                ),
                (
                    "Which note is the 5th degree of the G major scale?",
                    "D",
                    ["C", "E", "B"],
                    KeySignature(tonic: .g, mode: .major, accidentalsCount: 1),
                    [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 4.0)]
                ),
                (
                    "Which note is the 4th degree of the F major scale?",
                    "B♭",
                    ["B♮", "A", "C"],
                    nil,
                    [StaveNote(pitches: [Pitch(letter: .f, octave: 4)], duration: 4.0)]
                ),
                (
                    "Which note is the 3rd degree of the D major scale?",
                    "F♯",
                    ["F♮", "G", "E"],
                    nil,
                    [StaveNote(pitches: [Pitch(letter: .d, octave: 4)], duration: 4.0)]
                ),
            ]
            let chosen = rng.pick(items)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
            return makeQuestion(
                id: "g1_scale_\(seed)",
                section: .keysAndScales,
                atomID: "g1:scales_major",
                prompt: chosen.0,
                stave: StaveScore(clef: .treble, keySignature: chosen.3, notes: chosen.4),
                options: options,
                correctIndex: correctIndex,
                explanation: "Major scales follow Tone–Tone–Semitone–Tone–Tone–Tone–Semitone; here the answer is \(chosen.1).",
                socratic: "Count up from the tonic using the major scale pattern T–T–S–T–T–T–S.",
                reason: reason
            )
        }

        if grade == .grade2 {
            if seed % 2 == 0 {
                return keySignatureQuestion(grade: .grade2, seed: seed, rng: &rng, reason: reason)
            }
            let items: [(String, String, [String], KeySignature, Pitch)] = [
                ("In A harmonic minor, which note is raised by a semitone?", "G♯ (7th degree)", ["F♯ (6th degree)", "C♯ (3rd degree)", "B♭ (2nd degree)"], KeySignature(tonic: .a, mode: .minor, accidentalsCount: 0), Pitch(letter: .a, octave: 4)),
                ("In E harmonic minor, which note is raised compared with the key signature?", "D♯ (7th degree)", ["C♯ (6th degree)", "F♯ (2nd degree)", "G♯ (3rd degree)"], KeySignature(tonic: .e, mode: .minor, accidentalsCount: 1), Pitch(letter: .e, octave: 4)),
                ("In D harmonic minor, which accidental is added to the 7th degree?", "C♯", ["B♮", "F♯", "G♯"], KeySignature(tonic: .d, mode: .minor, accidentalsCount: -1), Pitch(letter: .d, octave: 4)),
                ("Which major key shares the key signature of E minor (1 sharp)?", "G major", ["D major", "C major", "F major"], KeySignature(tonic: .e, mode: .minor, accidentalsCount: 1), Pitch(letter: .e, octave: 4)),
            ]
            let chosen = rng.pick(items)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
            return makeQuestion(
                id: "g2_scale_\(seed)",
                section: .keysAndScales,
                atomID: "g2:harmonic_minor",
                prompt: chosen.0,
                stave: StaveScore(clef: .treble, keySignature: chosen.3, notes: [StaveNote(pitches: [chosen.4], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "A harmonic minor raises the 7th degree by a semitone; relative major/minor pairs share the same key signature.",
                socratic: "Check the key signature first, then count up to the 7th degree.",
                reason: reason
            )
        }

        if grade == .grade3 {
            if seed % 2 == 0 {
                return keySignatureQuestion(grade: .grade3, seed: seed, rng: &rng, reason: reason)
            }
            let items: [(String, String, [String], KeySignature, Pitch)] = [
                ("In B melodic minor ascending, which two notes are raised compared with the key signature?", "G♯ and A♯", ["G♮ and A♮", "F♯ and G♯", "A♯ only"], KeySignature(tonic: .b, mode: .minor, accidentalsCount: 2), Pitch(letter: .b, octave: 4)),
                ("In G harmonic minor, how is the 7th degree written?", "F♯", ["F♮", "E♮", "E♭"], KeySignature(tonic: .g, mode: .minor, accidentalsCount: -2), Pitch(letter: .g, octave: 4)),
                ("In C melodic minor ascending, which two degrees are raised?", "A♮ and B♮", ["A♭ and B♭", "B♮ only", "G♯ and A♮"], KeySignature(tonic: .c, mode: .minor, accidentalsCount: -3), Pitch(letter: .c, octave: 4)),
                ("Which major key is the relative major of F♯ minor (3 sharps)?", "A major", ["E major", "D major", "B major"], KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 3), Pitch(letter: .f, accidental: .sharp, octave: 4)),
            ]
            let chosen = rng.pick(items)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
            return makeQuestion(
                id: "g3_scale_\(seed)",
                section: .keysAndScales,
                atomID: "g3:melodic_minor",
                prompt: chosen.0,
                stave: StaveScore(clef: .treble, keySignature: chosen.3, notes: [StaveNote(pitches: [chosen.4], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "Harmonic minor raises the 7th; melodic minor ascending raises both the 6th and 7th degrees.",
                socratic: "Remember: harmonic raises 7th; melodic ascending raises 6th and 7th.",
                reason: reason
            )
        }

        // Grade 4: 5 sharps/flats, technical degree names, chromatic scale
        switch seed % 3 {
        case 0:
            return keySignatureQuestion(grade: .grade4, seed: seed, rng: &rng, reason: reason)
        case 1:
            let degrees = [
                ("1st degree", "Tonic"),
                ("2nd degree", "Supertonic"),
                ("3rd degree", "Mediant"),
                ("4th degree", "Subdominant"),
                ("5th degree", "Dominant"),
                ("6th degree", "Submediant"),
                ("7th degree", "Leading note"),
            ]
            let target = rng.pick(degrees)
            let distractors = degrees.filter { $0.1 != target.1 }.shuffled(using: &rng).prefix(3).map(\.1)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: target.1, distractors: Array(distractors), rng: &rng)
            return makeQuestion(
                id: "g4_deg_\(seed)",
                section: .keysAndScales,
                atomID: "g4:technical_degrees",
                prompt: "What is the technical name for the \(target.0) of a diatonic scale?",
                stave: nil,
                options: options,
                correctIndex: correctIndex,
                explanation: "The \(target.0) is called the \(target.1).",
                socratic: "Order the technical names: Tonic, Supertonic, Mediant, Subdominant, Dominant, Submediant, Leading note.",
                reason: reason
            )
        default:
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(
                correct: "Semitones only",
                distractors: ["Tones and semitones", "Whole tones only", "Minor thirds and semitones"],
                rng: &rng
            )
            return makeQuestion(
                id: "g4_chrom_\(seed)",
                section: .keysAndScales,
                atomID: "g4:chromatic_scale",
                prompt: "A chromatic scale moves exclusively by which step size?",
                stave: nil,
                options: options,
                correctIndex: correctIndex,
                explanation: "A chromatic scale ascends or descends entirely in semitones (12 steps to the octave).",
                socratic: "Think about every adjacent key on the piano keyboard.",
                reason: reason
            )
        }
    }

    private static func keySignatureQuestion(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let pool = KeySignature.keys(for: grade)
        let target = rng.pick(pool)
        var distractors: [String] = []
        if let rel = target.relativePair, pool.contains(rel), rel.displayName != target.displayName {
            distractors.append(rel.displayName)
        }
        let sameMode = pool.filter { $0.mode == target.mode && $0.displayName != target.displayName }
        for cand in sameMode.shuffled(using: &rng) where !distractors.contains(cand.displayName) {
            distractors.append(cand.displayName)
            if distractors.count == 3 { break }
        }
        for cand in pool.shuffled(using: &rng) where cand.displayName != target.displayName && !distractors.contains(cand.displayName) {
            distractors.append(cand.displayName)
            if distractors.count == 3 { break }
        }
        let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: target.displayName, distractors: distractors, rng: &rng)
        let clef: Clef = (seed % 2 == 0) ? .treble : .bass
        return makeQuestion(
            id: "g\(grade.rawValue)_keysig_\(seed)",
            section: .keysAndScales,
            atomID: "g\(grade.rawValue):key_signatures",
            prompt: "Which \(target.mode.rawValue) key has this key signature?",
            stave: StaveScore(clef: clef, keySignature: target, notes: []),
            options: options,
            correctIndex: correctIndex,
            explanation: "\(target.displayName) has \(abs(target.accidentalsCount)) \(target.accidentalsCount >= 0 ? "sharp(s)" : "flat(s)").",
            socratic: "Count the sharps or flats carefully, and check whether the question asks for major or minor.",
            reason: reason
        )
    }

    // MARK: - 2. Pitch & Transposition

    private static func generatePitch(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        if grade == .grade1 {
            let trebleNotes = [
                Pitch(letter: .e, octave: 4), Pitch(letter: .f, octave: 4), Pitch(letter: .g, octave: 4),
                Pitch(letter: .a, octave: 4), Pitch(letter: .b, octave: 4), Pitch(letter: .c, octave: 5),
                Pitch(letter: .d, octave: 5), Pitch(letter: .e, octave: 5), Pitch(letter: .f, octave: 5),
            ]
            let bassNotes = [
                Pitch(letter: .g, octave: 2), Pitch(letter: .a, octave: 2), Pitch(letter: .b, octave: 2),
                Pitch(letter: .c, octave: 3), Pitch(letter: .d, octave: 3), Pitch(letter: .e, octave: 3),
                Pitch(letter: .f, octave: 3), Pitch(letter: .g, octave: 3), Pitch(letter: .a, octave: 3),
            ]
            let clef: Clef = seed % 2 == 0 ? .treble : .bass
            let target = rng.pick(clef == .treble ? trebleNotes : bassNotes)
            let distractors = NoteLetter.allCases.map(\.rawValue).filter { $0 != target.letter.rawValue }.shuffled(using: &rng).prefix(3)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: target.letter.rawValue, distractors: Array(distractors), rng: &rng)
            return makeQuestion(
                id: "g1_pitch_\(seed)",
                section: .pitchAndTransposition,
                atomID: "g1:treble_bass",
                prompt: "Name this note in the \(clef.title.lowercased()) clef.",
                stave: StaveScore(clef: clef, notes: [StaveNote(pitches: [target], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "In the \(clef.title.lowercased()) clef, this note is \(target.letter.rawValue).",
                socratic: "Use the clef's anchor line (G4 on treble line 2, F3 on bass line 4) to count to the note.",
                reason: reason
            )
        }

        if grade == .grade2 {
            let ledgerNotes: [(Clef, Pitch)] = [
                (.treble, Pitch(letter: .c, octave: 4)),
                (.treble, Pitch(letter: .a, octave: 3)),
                (.treble, Pitch(letter: .a, octave: 5)),
                (.treble, Pitch(letter: .c, octave: 6)),
                (.bass, Pitch(letter: .c, octave: 4)),
                (.bass, Pitch(letter: .e, octave: 4)),
                (.bass, Pitch(letter: .e, octave: 2)),
                (.bass, Pitch(letter: .c, octave: 2)),
            ]
            let (clef, target) = rng.pick(ledgerNotes)
            let distractors = NoteLetter.allCases.map(\.rawValue).filter { $0 != target.letter.rawValue }.shuffled(using: &rng).prefix(3)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: target.letter.rawValue, distractors: Array(distractors), rng: &rng)
            return makeQuestion(
                id: "g2_pitch_\(seed)",
                section: .pitchAndTransposition,
                atomID: "g2:ledger_lines",
                prompt: "Name this ledger-line note in the \(clef.title.lowercased()) clef.",
                stave: StaveScore(clef: clef, notes: [StaveNote(pitches: [target], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "Counting step by step from the outer stave line gives \(target.letter.rawValue).",
                socratic: "Count each line and space from the top or bottom line of the stave.",
                reason: reason
            )
        }

        if grade == .grade3 {
            let items: [(String, String, [String], Clef, Pitch)] = [
                ("If you rewrite C4 in the bass clef one octave higher in the treble clef, which note is it?", "C5 (third space)", ["C4 (middle C)", "C6 (above stave)", "G4 (second line)"], .bass, Pitch(letter: .c, octave: 4)),
                ("If you rewrite G4 in the treble clef one octave lower in the bass clef, which note is it?", "G3 (top space)", ["G2 (bottom line)", "G4 (above stave)", "F3 (fourth line)"], .treble, Pitch(letter: .g, octave: 4)),
                ("Name this ledger-line note in the treble clef.", "D6", ["B5", "C6", "E6"], .treble, Pitch(letter: .d, octave: 6)),
                ("Name this ledger-line note in the bass clef.", "B1", ["D2", "C2", "A1"], .bass, Pitch(letter: .b, octave: 1)),
            ]
            let chosen = rng.pick(items)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
            return makeQuestion(
                id: "g3_pitch_\(seed)",
                section: .pitchAndTransposition,
                atomID: "g3:octave_transposition",
                prompt: chosen.0,
                stave: StaveScore(clef: chosen.3, notes: [StaveNote(pitches: [chosen.4], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "Track the exact octave number relative to Middle C (C4): \(chosen.1).",
                socratic: "Find Middle C (C4) first, then shift by one octave.",
                reason: reason
            )
        }

        // Grade 4: Alto clef + enharmonic equivalents
        if seed % 2 == 0 {
            let altoNotes = [
                Pitch(letter: .c, octave: 4), Pitch(letter: .d, octave: 4), Pitch(letter: .e, octave: 4),
                Pitch(letter: .f, octave: 4), Pitch(letter: .g, octave: 4), Pitch(letter: .b, octave: 3),
                Pitch(letter: .a, octave: 3),
            ]
            let target = rng.pick(altoNotes)
            let distractors = NoteLetter.allCases.map(\.rawValue).filter { $0 != target.letter.rawValue }.shuffled(using: &rng).prefix(3)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: target.letter.rawValue, distractors: Array(distractors), rng: &rng)
            return makeQuestion(
                id: "g4_alto_\(seed)",
                section: .pitchAndTransposition,
                atomID: "g4:alto_clef",
                prompt: "Name this note in the alto clef.",
                stave: StaveScore(clef: .alto, notes: [StaveNote(pitches: [target], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "In the alto clef, the middle line (line 3) is Middle C (C4). Counting from line 3 gives \(target.letter.rawValue).",
                socratic: "Remember: the alto clef's centre sits on line 3 = Middle C (C4).",
                reason: reason
            )
        } else {
            let pairs: [(Pitch, String, [String])] = [
                (Pitch(letter: .f, accidental: .doubleSharp, octave: 4), "G♮", ["F♯", "G♯", "A♭"]),
                (Pitch(letter: .b, accidental: .doubleFlat, octave: 4), "A♮", ["B♭", "A♭", "G♯"]),
                (Pitch(letter: .e, accidental: .sharp, octave: 4), "F♮", ["E♮", "F♯", "E♭"]),
                (Pitch(letter: .c, accidental: .flat, octave: 5), "B♮", ["C♮", "B♭", "A♯"]),
            ]
            let chosen = rng.pick(pairs)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
            return makeQuestion(
                id: "g4_enharm_\(seed)",
                section: .pitchAndTransposition,
                atomID: "g4:enharmonics",
                prompt: "Which note is enharmonically equivalent to \(chosen.0.pitchClassName)?",
                stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [chosen.0], duration: 4.0, printedAccidental: chosen.0.accidental)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "\(chosen.0.pitchClassName) sounds the same pitch as \(chosen.1).",
                socratic: "Double sharp (𝄪) raises by two semitones; double flat (𝄫) lowers by two semitones.",
                reason: reason
            )
        }
    }

    // MARK: - 3. Rhythm

    private static func generateRhythm(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let items: [(String, String, [String], TimeSignature, [StaveNote])]
        switch grade {
        case .grade1:
            items = [
                ("In 3/4 time, how many crotchet (quarter-note) beats fill one complete bar?", "3 beats", ["2 beats", "4 beats", "6 beats"], TimeSignature(3, 4), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0), StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0)]),
                ("Which single rest completes a 4/4 bar that already contains a minim (half note)?", "Minim rest (2 beats)", ["Crotchet rest (1 beat)", "Semibreve rest (4 beats)", "Quaver rest (1/2 beat)"], TimeSignature(4, 4), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 2.0)]),
                ("How many quavers (eighth notes) equal one dotted crotchet?", "3 quavers", ["2 quavers", "4 quavers", "6 quavers"], TimeSignature(2, 4), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.5)]),
            ]
        case .grade2:
            items = [
                ("In 2/2 (alla breve) time, what is the beat unit?", "2 minim (half-note) beats", ["2 crotchet beats", "4 crotchet beats", "3 minim beats"], TimeSignature(2, 2), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 2.0)]),
                ("Three triplet quavers take the same total time as how many normal quavers?", "2 quavers (1 crotchet)", ["3 quavers", "4 quavers", "1 quaver"], TimeSignature(3, 8), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0)]),
                ("How many semiquavers fill a complete bar of 3/8 time?", "6 semiquavers", ["3 semiquavers", "4 semiquavers", "8 semiquavers"], TimeSignature(3, 8), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.5)]),
            ]
        case .grade3:
            items = [
                ("How is 6/8 time classified?", "Compound duple", ["Simple triple", "Compound triple", "Simple duple"], TimeSignature(6, 8), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.5), StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.5)]),
                ("How many dotted-crotchet beats are in one bar of 9/8?", "3 beats (compound triple)", ["9 beats", "2 beats (compound duple)", "4 beats (compound quadruple)"], TimeSignature(9, 8), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.5)]),
                ("How many demisemiquavers (32nd notes) equal one crotchet?", "8 demisemiquavers", ["4 demisemiquavers", "6 demisemiquavers", "16 demisemiquavers"], TimeSignature(4, 4), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0)]),
            ]
        default: // Grade 4
            items = [
                ("How many crotchet beats equal one breve (double whole note)?", "8 crotchets", ["4 crotchets", "6 crotchets", "16 crotchets"], TimeSignature(4, 2), []),
                ("In 6/8 time, a duplet takes the time of how many quavers?", "3 quavers (1 dotted crotchet)", ["2 quavers", "4 quavers", "6 quavers"], TimeSignature(6, 8), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.5)]),
                ("How many quavers equal one double-dotted minim?", "7 quavers (3.5 crotchets)", ["6 quavers", "5 quavers", "8 quavers"], TimeSignature(4, 4), []),
                ("How is 6/4 time classified?", "Compound duple", ["Simple triple", "Compound triple", "Simple quadruple"], TimeSignature(6, 4), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 3.0)]),
            ]
        }

        let chosen = rng.pick(items)
        let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        return makeQuestion(
            id: "g\(grade.rawValue)_rhythm_\(seed)",
            section: .rhythm,
            atomID: "g\(grade.rawValue):rhythm",
            prompt: chosen.0,
            stave: chosen.4.isEmpty ? nil : StaveScore(clef: .treble, timeSignature: chosen.3, notes: chosen.4),
            options: options,
            correctIndex: correctIndex,
            explanation: "By ABRSM Grade \(grade.rawValue) rhythm rules, the correct answer is \(chosen.1).",
            socratic: "Check the top and bottom numbers of the time signature and group the beats carefully.",
            reason: reason
        )
    }

    // MARK: - 4. Intervals

    private static func generateInterval(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let clef: Clef = grade >= .grade4 && seed % 3 == 2 ? .alto : (seed % 2 == 0 ? .treble : .bass)

        func visibleOctave(for letter: NoteLetter) -> Int {
            switch clef {
            case .treble: return 4
            case .bass:   return (letter == .g || letter == .a || letter == .b) ? 2 : 3
            case .alto:   return 3
            case .tenor:  return 3
            }
        }

        if grade == .grade1 || grade == .grade2 {
            // Number only above the tonic of grade-appropriate major keys (within 1–2 ledger lines)
            let majorPool = KeySignature.majorKeys(for: grade)
            let key = rng.pick(majorPool)
            let stepSpan = Int(rng.next() % 7) + 1 // 1..7 -> 2nd..8ve
            let lower = Pitch(letter: key.tonic, accidental: key.tonicAccidental, octave: visibleOctave(for: key.tonic))
            let upperIdx = lower.letter.diatonicIndex + stepSpan
            let upperLetter = NoteLetter.allCases[upperIdx % 7]
            let upperOct = lower.octave + upperIdx / 7
            let upper = Pitch(letter: upperLetter, accidental: key.accidental(for: upperLetter), octave: upperOct)
            let numberName = stepSpan == 7 ? "Octave (8ve)" : ordinalName(stepSpan + 1)
            let allNumbers = ["2nd", "3rd", "4th", "5th", "6th", "7th", "Octave (8ve)"]
            let distractors = allNumbers.filter { $0 != numberName }.shuffled(using: &rng).prefix(3)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: numberName, distractors: Array(distractors), rng: &rng)
            return makeQuestion(
                id: "g\(grade.rawValue)_int_\(seed)",
                section: .intervals,
                atomID: "g\(grade.rawValue):intervals",
                prompt: "Name the number of this harmonic interval above the tonic of \(key.displayName).",
                stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: [lower, upper], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "Counting letter names from \(lower.letter.rawValue) up to \(upper.letter.rawValue) gives a \(numberName).",
                socratic: "Count both the bottom line/space and every line and space up to the top note.",
                reason: reason
            )
        }

        // Grade 3 (M/m/P above tonic) and Grade 4 (M/m/P/A/D between any two diatonic notes <= octave)
        let allowedQualities: [String] = grade == .grade3 ? ["Major", "Minor", "Perfect"] : ["Major", "Minor", "Perfect", "Augmented", "Diminished"]
        for attempt in 0..<24 {
            var localRNG = SeededRNG(seed: seed &+ UInt64(attempt) &* 31)
            let g3Key = rng.pick(KeySignature.keys(for: .grade3))
            let lowerLetter = grade == .grade3 ? g3Key.tonic : localRNG.pick(NoteLetter.allCases)
            let lowerAcc: Accidental = grade == .grade3 ? g3Key.tonicAccidental : .natural
            let lower = Pitch(letter: lowerLetter, accidental: lowerAcc, octave: visibleOctave(for: lowerLetter))
            let stepSpan = Int(localRNG.next() % 7) + 1
            let upperIdx = lower.letter.diatonicIndex + stepSpan
            let upperLetter = NoteLetter.allCases[upperIdx % 7]
            let upperOct = lower.octave + upperIdx / 7
            let upperAcc: Accidental = grade == .grade3 ? g3Key.accidental(for: upperLetter) : localRNG.pick([.natural, .sharp, .flat])
            let upper = Pitch(letter: upperLetter, accidental: upperAcc, octave: upperOct)
            guard upper.midiNumber > lower.midiNumber else { continue }
            let expected = TheoryCalculator.intervalName(from: lower, to: upper)
            let qualityWord = expected.split(separator: " ").first.map(String.init) ?? ""
            guard allowedQualities.contains(qualityWord) else { continue }

            let intervalNumber = stepSpan + 1
            let numLabel = intervalNumber == 8 ? "octave" : ordinalName(intervalNumber)
            let isPerfectFamily = [1, 4, 5, 8].contains(intervalNumber)
            let rawPool: [String]
            if grade == .grade3 {
                rawPool = isPerfectFamily
                    ? ["Perfect \(numLabel)", "Major 3rd", "Minor 3rd", "Perfect 4th", "Perfect 5th"]
                    : ["Major \(numLabel)", "Minor \(numLabel)", "Perfect 4th", "Perfect 5th"]
            } else {
                rawPool = isPerfectFamily
                    ? ["Perfect \(numLabel)", "Augmented \(numLabel)", "Diminished \(numLabel)", "Augmented 4th", "Perfect 5th", "Perfect 4th"]
                    : ["Major \(numLabel)", "Minor \(numLabel)", "Augmented \(numLabel)", "Diminished \(numLabel)"]
            }
            var distractors: [String] = []
            for cand in rawPool where cand != expected && !distractors.contains(cand) {
                distractors.append(cand)
                if distractors.count == 3 { break }
            }
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: expected, distractors: distractors, rng: &rng)
            return makeQuestion(
                id: "g\(grade.rawValue)_int_\(seed)",
                section: .intervals,
                atomID: "g\(grade.rawValue):intervals",
                prompt: "Name this harmonic interval in the \(clef.title.lowercased()) clef.",
                stave: StaveScore(clef: clef, notes: [StaveNote(pitches: [lower, upper], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "\(lower.displayName) up to \(upper.displayName) spans \(intervalNumber) letter names and \(upper.midiNumber - lower.midiNumber) semitones = \(expected).",
                socratic: "Count the letter-name span first, then count semitones to check quality.",
                reason: reason
            )
        }

        // Deterministic fallback
        let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(
            correct: "Major 3rd",
            distractors: ["Minor 3rd", "Perfect 4th", "Perfect 5th"],
            rng: &rng
        )
        return makeQuestion(
            id: "g\(grade.rawValue)_int_fb_\(seed)",
            section: .intervals,
            atomID: "g\(grade.rawValue):intervals",
            prompt: "Name this harmonic interval in the treble clef.",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [Pitch(letter: .c, octave: 4), Pitch(letter: .e, octave: 4)], duration: 4.0)]),
            options: options,
            correctIndex: correctIndex,
            explanation: "C4 up to E4 is 4 semitones and 3 letter names = Major 3rd.",
            socratic: "Count the letter names from C to E, then count the semitones.",
            reason: reason
        )
    }

    // MARK: - 5. Chords

    private static func generateChords(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        if grade <= .grade3 {
            let keys = KeySignature.majorKeys(for: grade)
            let key = rng.pick(keys)
            let root = Pitch(letter: key.tonic, accidental: key.tonicAccidental, octave: 4)
            let thirdIdx = (root.letter.diatonicIndex + 2) % 7
            let fifthIdx = (root.letter.diatonicIndex + 4) % 7
            let thirdLetter = NoteLetter.allCases[thirdIdx]
            let fifthLetter = NoteLetter.allCases[fifthIdx]
            let thirdOct = root.octave + (root.letter.diatonicIndex + 2) / 7
            let fifthOct = root.octave + (root.letter.diatonicIndex + 4) / 7
            let third = Pitch(letter: thirdLetter, accidental: key.accidental(for: thirdLetter), octave: thirdOct)
            let fifth = Pitch(letter: fifthLetter, accidental: key.accidental(for: fifthLetter), octave: fifthOct)
            let distractors = keys.filter { $0.displayName != key.displayName }.shuffled(using: &rng).prefix(3).map(\.displayName)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: key.displayName, distractors: Array(distractors), rng: &rng)
            return makeQuestion(
                id: "g\(grade.rawValue)_triad_\(seed)",
                section: .chordsAndCadences,
                atomID: "g\(grade.rawValue):tonic_triad",
                prompt: "Which major key has this tonic triad (root position)?",
                stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [root, third, fifth], duration: 4.0)]),
                options: options,
                correctIndex: correctIndex,
                explanation: "The bottom note of a root-position tonic triad is the tonic: \(key.displayName).",
                socratic: "Read the lowest note of the root-position triad — that is the key's tonic.",
                reason: reason
            )
        }

        // Grade 4: Primary triads I, IV, V in root position
        let items: [(String, String, [String], KeySignature, [Pitch])] = [
            ("In C major, which primary triad is shown (root position)?", "IV (F–A–C)", ["I (C–E–G)", "V (G–B–D)", "II (D–F–A)"], KeySignature(tonic: .c, mode: .major, accidentalsCount: 0), [Pitch(letter: .f, octave: 4), Pitch(letter: .a, octave: 4), Pitch(letter: .c, octave: 5)]),
            ("In G major, which primary triad is shown (root position)?", "V (D–F♯–A)", ["I (G–B–D)", "IV (C–E–G)", "II (A–C–E)"], KeySignature(tonic: .g, mode: .major, accidentalsCount: 1), [Pitch(letter: .d, octave: 4), Pitch(letter: .f, accidental: .sharp, octave: 4), Pitch(letter: .a, octave: 4)]),
            ("In F major, which primary triad is shown (root position)?", "IV (B♭–D–F)", ["I (F–A–C)", "V (C–E–G)", "II (G–B♭–D)"], KeySignature(tonic: .f, mode: .major, accidentalsCount: -1), [Pitch(letter: .b, accidental: .flat, octave: 4), Pitch(letter: .d, octave: 5), Pitch(letter: .f, octave: 5)]),
        ]
        let chosen = rng.pick(items)
        let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        return makeQuestion(
            id: "g4_chord_\(seed)",
            section: .chordsAndCadences,
            atomID: "g4:primary_triads",
            prompt: chosen.0,
            stave: StaveScore(clef: .treble, keySignature: chosen.3, notes: [StaveNote(pitches: chosen.4, duration: 4.0)]),
            options: options,
            correctIndex: correctIndex,
            explanation: "Identify the root note and count its scale degree (1 = I, 4 = IV, 5 = V): \(chosen.1).",
            socratic: "Find the lowest note of the root-position triad and count its degree in the key.",
            reason: reason
        )
    }

    // MARK: - 6. Terms & Signs

    private static func generateTermsAndSigns(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        if grade == .grade4 && seed % 3 == 1 {
            let ornaments = [
                ("Which ornament consists of a rapid alternation between the written note and the note above?", "Trill (tr)", ["Lower mordent", "Acciaccatura", "Turn"]),
                ("Which ornament is a crushed grace note played as quickly as possible before the main note?", "Acciaccatura", ["Appoggiatura", "Upper mordent", "Trill"]),
                ("Which ornament winds around the main note: note above, main note, note below, main note?", "Turn", ["Lower mordent", "Acciaccatura", "Trill"]),
            ]
            let chosen = rng.pick(ornaments)
            let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
            return makeQuestion(
                id: "g4_orn_\(seed)",
                section: .termsAndSigns,
                atomID: "g4:ornaments",
                prompt: chosen.0,
                stave: nil,
                options: options,
                correctIndex: correctIndex,
                explanation: "\(chosen.1) matches that melodic pattern.",
                socratic: "Picture the contour of the ornament around the written note.",
                reason: reason
            )
        }

        let deck = CurriculumStore.shared.allTerms.filter { $0.grade <= grade.rawValue }
        let promptableDeck = deck.filter { !["pause", "repeat marks", "accent"].contains($0.term.lowercased()) }
        let target = rng.pick(promptableDeck.isEmpty ? deck : promptableDeck)
        let distractorPool = deck.filter { candidate in
            candidate.meaning.lowercased() != target.meaning.lowercased() &&
            (target.confusableGroupIndex == nil || candidate.confusableGroupIndex != target.confusableGroupIndex)
        }
        let sameCat = distractorPool.filter { $0.category == target.category }
        var distractors: [String] = []
        for c in sameCat.shuffled(using: &rng) where !distractors.contains(c.meaning) {
            distractors.append(c.meaning)
            if distractors.count == 3 { break }
        }
        if distractors.count < 3 {
            for c in distractorPool.shuffled(using: &rng) where !distractors.contains(c.meaning) {
                distractors.append(c.meaning)
                if distractors.count == 3 { break }
            }
        }
        let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: target.meaning, distractors: distractors, rng: &rng)
        let termPrompt = target.category == "signs"
            ? "What does the musical sign \"\(target.term)\" mean?"
            : "What does the \(target.language) musical term \"\(target.term)\" mean?"
        return makeQuestion(
            id: "g\(grade.rawValue)_term_\(seed)",
            section: .termsAndSigns,
            atomID: "g\(grade.rawValue):terms",
            prompt: termPrompt,
            stave: nil,
            options: options,
            correctIndex: correctIndex,
            explanation: "\"\(target.term)\" (\(target.language), Grade \(target.grade)) means: \(target.meaning).",
            socratic: "Think about the root word and musical character of \"\(target.term)\".",
            reason: reason
        )
    }

    // MARK: - 7. Music in Context

    private static func generateContext(
        grade: ExamGrade,
        seed: UInt64,
        rng: inout SeededRNG,
        reason: String?
    ) -> ExerciseQuestion {
        let items: [(String, String, [String], Clef, KeySignature, [StaveNote], TimeSignature?)]
        switch grade {
        case .grade1:
            items = [
                ("Which major key is this melody written in?", "G major", ["C major", "F major", "D major"], .treble, KeySignature(tonic: .g, mode: .major, accidentalsCount: 1), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0), StaveNote(pitches: [Pitch(letter: .b, octave: 4)], duration: 1.0), StaveNote(pitches: [Pitch(letter: .d, octave: 5)], duration: 2.0)], nil),
                ("What is the letter name of the highest note in this excerpt?", "C", ["A", "B", "G"], .treble, KeySignature(tonic: .c, mode: .major, accidentalsCount: 0), [StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0), StaveNote(pitches: [Pitch(letter: .c, octave: 5)], duration: 2.0)], nil),
            ]
        case .grade2:
            items = [
                ("In this E minor excerpt, which note is the raised 7th degree?", "D♯", ["C♯", "F♯", "G♯"], .treble, KeySignature(tonic: .e, mode: .minor, accidentalsCount: 1), [StaveNote(pitches: [Pitch(letter: .e, octave: 4)], duration: 1.0), StaveNote(pitches: [Pitch(letter: .d, accidental: .sharp, octave: 4)], duration: 1.0), StaveNote(pitches: [Pitch(letter: .e, octave: 4)], duration: 2.0)], nil),
                ("Which relative minor shares this 1-flat key signature?", "D minor", ["A minor", "E minor", "G minor"], .bass, KeySignature(tonic: .d, mode: .minor, accidentalsCount: -1), [StaveNote(pitches: [Pitch(letter: .d, octave: 3)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .a, octave: 3)], duration: 2.0)], nil),
            ]
        case .grade3:
            items = [
                ("How is the time signature of this excerpt classified?", "Compound duple (6/8)", ["Simple triple (3/4)", "Compound triple (9/8)", "Simple duple (2/4)"], .treble, KeySignature(tonic: .e, mode: .major, accidentalsCount: 4), [StaveNote(pitches: [Pitch(letter: .e, octave: 4)], duration: 1.5), StaveNote(pitches: [Pitch(letter: .b, octave: 4)], duration: 1.5)], TimeSignature(6, 8)),
                ("If this 4-sharp excerpt is in a minor key, what is the key?", "C♯ minor", ["E major", "F♯ minor", "G♯ minor"], .treble, KeySignature(tonic: .c, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 4), [StaveNote(pitches: [Pitch(letter: .c, accidental: .sharp, octave: 4)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .g, accidental: .sharp, octave: 4)], duration: 2.0)], nil),
            ]
        default: // Grade 4
            items = [
                ("In this viola excerpt written in the alto clef, what is the first note?", "C4 (Middle C)", ["A4", "E4", "G3"], .alto, KeySignature(tonic: .c, mode: .major, accidentalsCount: 0), [StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 2.0)], nil),
                ("In B major (5 sharps), which primary triad is formed by the notes E–G♯–B?", "Subdominant (IV)", ["Tonic (I)", "Dominant (V)", "Supertonic (II)"], .treble, KeySignature(tonic: .b, mode: .major, accidentalsCount: 5), [StaveNote(pitches: [Pitch(letter: .e, octave: 4), Pitch(letter: .g, accidental: .sharp, octave: 4), Pitch(letter: .b, octave: 4)], duration: 4.0)], nil),
            ]
        }
        let chosen = rng.pick(items)
        let (options, correctIndex) = Grade5QuestionGenerator.shuffleOptions(correct: chosen.1, distractors: chosen.2, rng: &rng)
        return makeQuestion(
            id: "g\(grade.rawValue)_ctx_\(seed)",
            section: .musicInContext,
            atomID: "g\(grade.rawValue):context",
            prompt: chosen.0,
            stave: StaveScore(clef: chosen.3, keySignature: chosen.4, timeSignature: chosen.6, notes: chosen.5),
            options: options,
            correctIndex: correctIndex,
            explanation: "Inspecting the clef, key signature, and notes gives \(chosen.1).",
            socratic: "Check the clef and key signature first before reading the notes.",
            reason: reason
        )
    }

    // MARK: - Helpers

    private static func ordinalName(_ n: Int) -> String {
        switch n {
        case 2: "2nd"
        case 3: "3rd"
        default: "\(n)th"
        }
    }

    private static func makeQuestion(
        id: String,
        section: Grade5Section,
        atomID: String,
        prompt: String,
        stave: StaveScore?,
        options: [String],
        correctIndex: Int,
        explanation: String,
        socratic: String,
        reason: String?
    ) -> ExerciseQuestion {
        let errorCategory: ErrorCategory = switch section {
        case .keysAndScales: .keySignatureOmission
        case .pitchAndTransposition: .clefMisread
        case .rhythm: .irregularBeaming
        case .intervals: .compoundIntervalArithmetic
        case .chordsAndCadences: .chordInversionConfusion
        case .termsAndSigns: .termConfusion
        case .musicInContext: .cadenceMisidentification
        }
        var diagnostics: [Int: DiagnosticPayload] = [:]
        for (i, opt) in options.enumerated() where i != correctIndex {
            diagnostics[i] = DiagnosticPayload(
                errorCategory: errorCategory,
                section: section,
                expectedAnswer: options[correctIndex],
                submittedAnswer: opt,
                deterministicExplanation: explanation,
                socraticPrompt: socratic,
                reasoningChips: ["Check the rule", "Verify on stave", "Walk me through it"]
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
            confusableGroupID: nil,
            isFoundationRepair: false,
            pedagogicalReason: reason,
            diagnosticsByOption: diagnostics
        )
    }
}
