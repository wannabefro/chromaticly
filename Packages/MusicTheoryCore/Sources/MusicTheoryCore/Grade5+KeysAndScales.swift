import Foundation

// MARK: - Keys & scales (15 marks)

extension Grade5QuestionGenerator {
    static func keySignature(_ ctx: GenContext, _ rng: inout SeededRNG, target: KeySignature? = nil, pool keyPool: [KeySignature]? = nil, clefs: [Clef]? = nil) -> ExerciseQuestion {
        let pool = keyPool ?? (ctx.foundation
            ? KeySignature.allGrade5Keys.filter { abs($0.accidentalsCount) <= 3 }
            : KeySignature.allGrade5Keys)
        let key = target ?? rng.pick(pool)
        let clef: Clef = rng.pick(clefs ?? (ctx.foundation ? [.treble, .bass] : Clef.allCases))
        let sameMode = pool.filter { $0.mode == key.mode && $0.id != key.id }
        let inScope = Set(pool.map(\.id))
        let near = [key.sharpFlatTwin, key.neighbour(by: 1), key.neighbour(by: -1), key.neighbour(by: 2), key.neighbour(by: -2)]
            .compactMap { $0 }
            .filter { inScope.contains($0.id) }
        let lookup = Dictionary(uniqueKeysWithValues: KeySignature.allGrade5Keys.map { ($0.displayName, $0) })
        return QuestionFactory.make(
            id: "g5_keys_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "key_sig:\(key.id)",
            prompt: "Which \(key.mode.rawValue) key has this key signature?",
            stave: StaveScore(clef: clef, keySignature: key, notes: []),
            correct: key.displayName,
            distractors: near.map(\.displayName) + sameMode.shuffled(using: &rng).map(\.displayName)
                + KeySignature.allGrade5Keys.filter { $0.mode == key.mode && $0.id != key.id }.sorted { abs($0.accidentalsCount - key.accidentalsCount) < abs($1.accidentalsCount - key.accidentalsCount) }.map(\.displayName),
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "This key signature has \(key.accidentalSummary), which is \(key.displayName).",
                socratic: "Count the accidentals from left to right, and check whether they are sharps or flats.",
                chips: ["Count the accidentals", "Sharps or flats?", "Walk me through it"],
                perOption: { opt in
                    guard let chosen = lookup[opt] else { return nil }
                    if chosen.accidentalsCount == -key.accidentalsCount {
                        return "\(opt) also has \(abs(chosen.accidentalsCount)) \(abs(chosen.accidentalsCount) == 1 ? "accidental" : "accidentals"), but they are \(chosen.accidentalsCount > 0 ? "sharps" : "flats"). This signature has \(key.accidentalSummary): \(key.displayName)."
                    }
                    return "\(opt) has \(chosen.accidentalSummary). This signature has \(key.accidentalSummary): \(key.displayName)."
                },
                highlightKeySigIndex: key.accidentalsCount == 0 ? nil : abs(key.accidentalsCount) - 1
            ),
            confusableGroupID: "key_signature_counts",
            foundation: ctx.foundation,
            reason: ctx.reason
        )
    }

    static func relativeKey(_ ctx: GenContext, _ rng: inout SeededRNG, pool: [KeySignature]? = nil) -> ExerciseQuestion {
        let scope = pool ?? KeySignature.allGrade5Keys
        let key = rng.pick(scope.filter { k in k.relativePair.map { r in scope.contains(r) } ?? false }.nilIfEmpty ?? scope)
        guard let answer = key.relativePair else { return keySignature(ctx, &rng, pool: pool) }
        let parallel = KeySignature.allGrade5Keys.first {
            $0.mode == answer.mode && $0.tonic == key.tonic && $0.tonicAccidental == key.tonicAccidental
        }
        // At six accidentals the sharp/flat twin is an enharmonic respelling (F♯/G♭), too harsh as a distractor.
        let twin = abs(answer.accidentalsCount) == 6 ? nil : answer.sharpFlatTwin
        let candidates = [parallel, twin, answer.neighbour(by: 1), answer.neighbour(by: -1), answer.neighbour(by: 2), answer.neighbour(by: -2), answer.neighbour(by: 3), answer.neighbour(by: -3)]
            .compactMap { $0?.displayName }
        let direction = key.mode == .major
            ? "The relative minor starts on the 6th degree of the major scale (a minor 3rd below its tonic)"
            : "The relative major starts on the 3rd degree of the minor scale (a minor 3rd above its tonic)"
        return QuestionFactory.make(
            id: "g5_relative_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "relative:\(key.id)",
            prompt: "What is the relative \(answer.mode.rawValue) of \(key.displayName)?",
            stave: nil,
            correct: answer.displayName,
            distractors: candidates,
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "\(direction). Both \(key.displayName) and \(answer.displayName) have \(key.accidentalSummary).",
                socratic: "Relative keys share a key signature. How many sharps or flats does \(key.displayName) have?",
                chips: ["Same key signature", "Minor 3rd apart", "Walk me through it"],
                perOption: { opt in
                    if opt == parallel?.displayName {
                        return "\(opt) has the same tonic but a different key signature, so it's the tonic \(answer.mode.rawValue), not the relative. \(direction): \(answer.displayName)."
                    }
                    return nil
                }
            ),
            confusableGroupID: "relative_major_minor",
            reason: ctx.reason
        )
    }

    static func minorScale(_ ctx: GenContext, _ rng: inout SeededRNG, target: KeySignature? = nil, melodic: Bool? = nil, pool: [KeySignature]? = nil) -> ExerciseQuestion {
        let key = target.flatMap { $0.mode == .minor ? $0 : nil } ?? rng.pick((pool ?? KeySignature.allGrade5Keys).filter { $0.mode == .minor }.nilIfEmpty ?? KeySignature.allGrade5MinorKeys)
        enum Form { case harmonic, melodicUp, melodicDown }
        let form: Form = switch melodic {
        case .some(true): rng.pick([.melodicUp, .melodicDown])
        case .some(false): .harmonic
        case .none: rng.pick([.harmonic, .melodicUp, .melodicDown])
        }
        let six = key.pitch(ofDegree: 6, tonicOctave: 4).explicitName
        let sixUp = key.pitch(ofDegree: 6, tonicOctave: 4, raised: true).explicitName
        let seven = key.pitch(ofDegree: 7, tonicOctave: 4).explicitName
        let sevenUp = key.pitch(ofDegree: 7, tonicOctave: 4, raised: true).explicitName
        let raisedSeventh = key.pitch(ofDegree: 7, tonicOctave: 4, raised: true)
        let wrongLetterSeventh = Pitch.spelled(midi: raisedSeventh.midiNumber, onDiatonicStep: raisedSeventh.diatonicStep + 1, allowDouble: false)

        let prompt: String
        let correct: String
        let distractors: [String]
        let explanation: String
        var perOptionHint: ((String) -> String?)? = nil
        switch form {
        case .harmonic:
            prompt = "In \(key.tonicName) harmonic minor, how is the 7th degree (leading note) written?"
            correct = sevenUp
            let loweredSeven = key.pitch(ofDegree: 7, tonicOctave: 4).accidental.lowered.map { "\(raisedSeventh.letter.rawValue)\($0.symbol)" }
            distractors = [seven, wrongLetterSeventh?.explicitName, sixUp, loweredSeven].compactMap { $0 }
            explanation = "1. Start from \(key.displayName) (\(key.accidentalSummary)), where the 7th is \(seven). 2. Harmonic minor raises the 7th by a semitone while keeping the letter name \(raisedSeventh.letter.rawValue). 3. That gives \(sevenUp)."
            perOptionHint = { opt in
                if opt == seven { return "\(opt) leaves the 7th unraised (natural minor). Harmonic minor raises the 7th to \(sevenUp)." }
                if opt == wrongLetterSeventh?.explicitName {
                    return "\(opt) sounds the same as the leading note but uses the wrong letter. The 7th degree of \(key.tonicName) minor must be \(indefiniteArticle(for: raisedSeventh.letter.rawValue)) \(raisedSeventh.letter.rawValue): \(sevenUp)."
                }
                if opt == sixUp { return "\(opt) is the raised 6th degree (used in melodic minor ascending), not the 7th leading note (\(sevenUp))." }
                return nil
            }
        case .melodicUp:
            prompt = "In \(key.tonicName) melodic minor ascending, how are the 6th and 7th degrees written?"
            correct = "\(sixUp) and \(sevenUp)"
            distractors = ["\(six) and \(sevenUp)", "\(six) and \(seven)", "\(sixUp) and \(seven)"]
            explanation = "1. Start from \(key.displayName) (\(key.accidentalSummary)): 6th = \(six), 7th = \(seven). 2. Melodic minor ascending raises BOTH degrees by a semitone. 3. That gives \(sixUp) and \(sevenUp)."
            perOptionHint = { opt in
                if opt == "\(six) and \(sevenUp)" { return "Raising only the 7th produces harmonic minor, not melodic minor ascending. Raise both 6th and 7th: \(sixUp) and \(sevenUp)." }
                if opt == "\(six) and \(seven)" { return "That leaves both degrees at the key signature (melodic minor descending). Going up, raise both to \(sixUp) and \(sevenUp)." }
                if opt == "\(sixUp) and \(seven)" { return "That raises the 6th but leaves the 7th lowered. Melodic minor ascending raises both: \(sixUp) and \(sevenUp)." }
                return nil
            }
        case .melodicDown:
            prompt = "In \(key.tonicName) melodic minor descending, how are the 7th and 6th degrees written?"
            correct = "\(seven) and \(six)"
            distractors = ["\(sevenUp) and \(sixUp)", "\(sevenUp) and \(six)", "\(seven) and \(sixUp)"]
            explanation = "1. Check the key signature of \(key.displayName) (\(key.accidentalSummary)). 2. Melodic minor descending reverts to the key signature (cancelling raised accidentals). 3. That gives \(seven) and \(six)."
            perOptionHint = { opt in
                if opt == "\(sevenUp) and \(sixUp)" { return "Those are the raised ascending degrees. Coming down, melodic minor follows the key signature: \(seven) and \(six)." }
                if opt == "\(sevenUp) and \(six)" { return "That keeps the 7th raised (harmonic minor). Melodic minor descending cancels both to \(seven) and \(six)." }
                if opt == "\(seven) and \(sixUp)" { return "That leaves the 6th raised. Melodic minor descending follows the key signature on both: \(seven) and \(six)." }
                return nil
            }
        }
        let clef: Clef = rng.pick([.treble, .bass])
        return QuestionFactory.make(
            id: "g5_minor_scale_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "scale:\(key.id)_\(form == .harmonic ? "harmonic" : "melodic")",
            prompt: prompt,
            stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: [key.pitch(ofDegree: 1, tonicOctave: clef == .bass ? 3 : 4)], duration: 4.0)]),
            correct: correct,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: explanation,
                socratic: "Start from the key signature of \(key.displayName), then decide which degrees this form of the minor scale raises.",
                chips: ["Harmonic = raised 7th", "Melodic up vs down", "Walk me through it"],
                perOption: perOptionHint,
                highlightNoteIndex: 0
            ),
            confusableGroupID: "harmonic_vs_melodic_minor",
            reason: ctx.reason,
            interactionMode: form == .harmonic ? .pitchProduction : .multipleChoice,
            expectedPitchName: form == .harmonic ? sevenUp : nil
        )
    }

    static func technicalDegree(_ ctx: GenContext, _ rng: inout SeededRNG, target: KeySignature? = nil, pool: [KeySignature]? = nil) -> ExerciseQuestion {
        let key = target ?? rng.pick(pool ?? KeySignature.allGrade5Keys)
        let names = KeySignature.degreeNames
        // Degree 1 is excluded: the key name already gives the tonic away.
        let degree = rng.int(in: 2...7)
        let raiseSeventh = key.mode == .minor
        func note(_ d: Int) -> String {
            key.pitch(ofDegree: d, tonicOctave: 4, raised: raiseSeventh && d == 7).pitchClassName
        }
        let atomID = key.mode == .major ? "major_steps:\(key.tonicASCII)" : "degree:\(key.id)"
        let explanation = "1. Recall \(key.displayName) has \(key.accidentalSummary). 2. Count from the tonic (\(note(1))) to degree \(degree): \(note(degree)). 3. Degree \(degree) is called the \(names[degree - 1].lowercased())."
            + (raiseSeventh && degree == 7 ? " In a minor key the leading note uses the raised 7th." : "")
        let nameToDegree = Dictionary(uniqueKeysWithValues: names.enumerated().map { ($0.element, $0.offset + 1) })
        let feedback = QuestionFactory.Feedback(
            category: .keySignatureOmission,
            explanation: explanation,
            socratic: "Count up from the tonic (\(note(1))) using the key signature of \(key.displayName).",
            chips: ["Count from the tonic", "Check the key signature", "Walk me through it"],
            perOption: { opt in
                if let wrongDeg = nameToDegree[opt] {
                    return "\(opt) is degree \(wrongDeg) (\(note(wrongDeg))) in \(key.displayName). \(explanation)"
                }
                if degree == 7 && raiseSeventh && opt == key.pitch(ofDegree: 7, tonicOctave: 4).pitchClassName {
                    return "\(opt) omits the raised 7th. In minor keys, the leading note is raised a semitone to \(note(7))."
                }
                return nil
            }
        )

        if rng.chance(0.5) {
            let unraised = key.pitch(ofDegree: 7, tonicOctave: 4).pitchClassName
            let letterOnly = key.letter(ofDegree: degree).rawValue
            let distractors = [
                degree == 7 && raiseSeventh ? unraised : nil,
                letterOnly,
                note(degree == 7 ? 1 : degree + 1),
                note(degree == 1 ? 7 : degree - 1),
                note(((degree + 1) % 7) + 1),
            ].compactMap { $0 }
            return QuestionFactory.make(
                id: "g5_degree_\(ctx.seed)",
                section: .keysAndScales,
                atomID: atomID,
                prompt: "What is the \(names[degree - 1].lowercased()) of \(key.displayName)?",
                stave: nil,
                correct: note(degree),
                distractors: distractors,
                rng: &rng,
                feedback: feedback,
                confusableGroupID: "technical_degree_names",
                reason: ctx.reason,
                interactionMode: .pitchProduction,
                expectedPitchName: note(degree)
            )
        }
        let distractors = [
            names[degree % 7],
            names[(degree + 5) % 7],
            names[(degree + 1) % 7],
            names[(degree + 4) % 7],
        ]
        return QuestionFactory.make(
            id: "g5_degree_name_\(ctx.seed)",
            section: .keysAndScales,
            atomID: atomID,
            prompt: "In \(key.displayName), which degree of the scale is \(note(degree))?",
            stave: nil,
            correct: names[degree - 1],
            distractors: distractors,
            rng: &rng,
            feedback: feedback,
            confusableGroupID: "technical_degree_names",
            reason: ctx.reason
        )
    }

    /// Ascending chromatic spelling: raise the same letter once (never E♯/B♯), otherwise move to the next letter.
    static func chromaticAscending(from start: Pitch, count: Int) -> [Pitch] {
        var notes = [start]
        while notes.count < count {
            let prev = notes[notes.count - 1]
            let sameLetterRun = notes.reversed().prefix { $0.letter == prev.letter }.count
            let canRaise = prev.accidental.rawValue < 1 && sameLetterRun < 2
                && !(prev.accidental == .natural && (prev.letter == .e || prev.letter == .b))
            if canRaise, let up = prev.accidental.raised {
                notes.append(Pitch(letter: prev.letter, accidental: up, octave: prev.octave))
            } else if let next = Pitch.spelled(midi: prev.midiNumber + 1, onDiatonicStep: prev.diatonicStep + 1, allowDouble: false) {
                notes.append(next)
            } else {
                break
            }
        }
        return notes
    }

    /// Descending chromatic spelling: lower the same letter once (never F♭/C♭), otherwise move to the next letter down.
    static func chromaticDescending(from start: Pitch, count: Int) -> [Pitch] {
        var notes = [start]
        while notes.count < count {
            let prev = notes[notes.count - 1]
            let sameLetterRun = notes.reversed().prefix { $0.letter == prev.letter }.count
            let canLower = prev.accidental.rawValue > -1 && sameLetterRun < 2
                && !(prev.accidental == .natural && (prev.letter == .f || prev.letter == .c))
            if canLower, let down = prev.accidental.lowered {
                notes.append(Pitch(letter: prev.letter, accidental: down, octave: prev.octave))
            } else if let next = Pitch.spelled(midi: prev.midiNumber - 1, onDiatonicStep: prev.diatonicStep - 1, allowDouble: false) {
                notes.append(next)
            } else {
                break
            }
        }
        return notes
    }

    static func chromaticScale(_ ctx: GenContext, _ rng: inout SeededRNG, clefs: [Clef] = Clef.allCases) -> ExerciseQuestion {
        let starts: [Pitch] = [
            Pitch(letter: .c, octave: 4), Pitch(letter: .d, octave: 4), Pitch(letter: .f, octave: 4),
            Pitch(letter: .g, octave: 4), Pitch(letter: .a, octave: 4),
            Pitch(letter: .b, accidental: .flat, octave: 4), Pitch(letter: .e, accidental: .flat, octave: 4),
            Pitch(letter: .a, accidental: .flat, octave: 4), Pitch(letter: .d, accidental: .flat, octave: 4),
        ]
        let start = rng.pick(starts)
        let ascending = rng.chance(0.55)
        let dirWord = ascending ? "ascending" : "descending"
        let correctRun = ascending ? chromaticAscending(from: start, count: 4) : chromaticDescending(from: start, count: 4)
        let feedbackBase = "A chromatic scale moves only in semitones, and no letter name may be used more than twice in a row."
        func label(_ run: [Pitch]) -> String { run.map(\.pitchClassName).joined(separator: " – ") }

        if rng.chance(0.5) {
            let gap = rng.int(in: 1...2)
            let target = correctRun[gap]
            var wrong: [String] = []
            for delta in [-1, 1, 2] {
                for stepOffset in [0, -1, 1] {
                    if let p = Pitch.spelled(midi: target.midiNumber + delta, onDiatonicStep: target.diatonicStep + stepOffset, allowDouble: false) {
                        wrong.append(p.pitchClassName)
                    }
                }
            }
            let shown = correctRun.enumerated().map { $0.offset == gap ? "?" : $0.element.pitchClassName }.joined(separator: " – ")
            let gapClef: Clef = rng.pick(clefs)
            let octShift = switch gapClef {
            case .bass, .tenor: -1
            case .alto, .treble: 0
            }
            let shiftedRun = correctRun.map { Pitch(letter: $0.letter, accidental: $0.accidental, octave: $0.octave + octShift) }
            let staveNotes: [StaveNote] = shiftedRun.enumerated().map { idx, p in
                if idx == gap {
                    return StaveNote(pitches: [], duration: 1.0, isRest: true, annotation: "?")
                }
                return StaveNote(pitches: [p], duration: 1.0, printedAccidental: p.accidental)
            }
            return QuestionFactory.make(
                id: "g5_chromatic_gap_\(ctx.seed)",
                section: .keysAndScales,
                atomID: "chromatic:gap",
                prompt: "Which note fills the gap in this \(dirWord) chromatic scale (\(gapClef.title.lowercased()) clef): \(shown)?",
                stave: StaveScore(clef: gapClef, keySignature: nil, notes: staveNotes),
                correct: target.pitchClassName,
                distractors: wrong.shuffled(using: &rng),
                rng: &rng,
                feedback: .init(
                    category: .enharmonicMisspelling,
                    explanation: "\(feedbackBase) A semitone \(ascending ? "above" : "below") \(correctRun[gap - 1].pitchClassName) is \(target.pitchClassName).",
                    socratic: "Picture the keyboard: which note is exactly one semitone \(ascending ? "above" : "below") \(correctRun[gap - 1].pitchClassName)?",
                    chips: ["One semitone each step", "Max 2 per letter", "Walk me through it"]
                ),
                confusableGroupID: "chromatic_spelling",
                reason: ctx.reason,
                interactionMode: .pitchProduction,
                expectedPitchName: target.pitchClassName
            )
        }

        let base = Pitch(letter: start.letter, accidental: start.accidental == .sharp ? .natural : start.accidental, octave: start.octave)
        let triple: [Pitch] = {
            if ascending {
                guard let up1 = base.accidental.raised, let up2 = up1.raised else { return [] }
                let third = Pitch(letter: base.letter, accidental: up2, octave: base.octave)
                let fourth = Pitch.spelled(midi: third.midiNumber + 1, onDiatonicStep: third.diatonicStep + 1, allowDouble: false)
                return [base, Pitch(letter: base.letter, accidental: up1, octave: base.octave), third] + (fourth.map { [$0] } ?? [])
            } else {
                guard let d1 = base.accidental.lowered, let d2 = d1.lowered else { return [] }
                let third = Pitch(letter: base.letter, accidental: d2, octave: base.octave)
                let fourth = Pitch.spelled(midi: third.midiNumber - 1, onDiatonicStep: third.diatonicStep - 1, allowDouble: false)
                return [base, Pitch(letter: base.letter, accidental: d1, octave: base.octave), third] + (fourth.map { [$0] } ?? [])
            }
        }()
        func toneStep(at idx: Int) -> [Pitch] {
            let prev = correctRun[idx - 1]
            let delta = ascending ? 2 : -2
            let step = ascending ? 1 : -1
            guard let jump = Pitch.spelled(midi: prev.midiNumber + delta, onDiatonicStep: prev.diatonicStep + step, allowDouble: false) else { return [] }
            let tail = ascending ? chromaticAscending(from: jump, count: 4 - idx) : chromaticDescending(from: jump, count: 4 - idx)
            return Array((Array(correctRun.prefix(idx)) + tail).prefix(4))
        }
        let repeated: [Pitch] = {
            for i in 0..<3 {
                let n = correctRun[i]
                if let enh = Pitch.spelled(midi: n.midiNumber, onDiatonicStep: n.diatonicStep + (ascending ? 1 : -1), allowDouble: false) {
                    return Array((Array(correctRun.prefix(i + 1)) + [enh] + correctRun.suffix(from: i + 1)).prefix(4))
                }
            }
            return []
        }()
        let augStep: [Pitch] = {
            let prev = correctRun[1]
            let delta = ascending ? 3 : -3
            let step = ascending ? 1 : -1
            guard let jump = Pitch.spelled(midi: prev.midiNumber + delta, onDiatonicStep: prev.diatonicStep + step, allowDouble: false) else { return [] }
            let tail = ascending ? chromaticAscending(from: jump, count: 2) : chromaticDescending(from: jump, count: 2)
            return Array((Array(correctRun.prefix(2)) + tail).prefix(4))
        }()
        let wrongRuns = [
            triple,
            toneStep(at: 2),
            repeated,
            toneStep(at: 1),
            toneStep(at: 3),
            augStep,
        ].filter { $0.count == 4 }
        let tripleLabel = label(triple)
        let repeatedLabel = label(repeated)
        let augStepLabel = label(augStep)
        let chromaticStave: ([Pitch]) -> StaveScore = { run in
            StaveScore(
                clef: .treble,
                keySignature: nil,
                notes: run.map { StaveNote(pitches: [$0], duration: 1.0) }
            )
        }
        return QuestionFactory.make(
            id: "g5_chromatic_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "chromatic:spelling",
            prompt: "Which of these is a correctly written \(dirWord) chromatic scale, starting on \(start.pitchClassName)?",
            stave: nil,
            correct: label(correctRun),
            distractors: wrongRuns.map(label),
            rng: &rng,
            feedback: .init(
                category: .enharmonicMisspelling,
                explanation: "\(feedbackBase) \(label(correctRun)) follows both rules.",
                socratic: "Check two things in each option: is every step a semitone, and does any letter appear three times in a row?",
                chips: ["Every step a semitone?", "Max 2 per letter", "Walk me through it"],
                perOption: { opt in
                    if opt == tripleLabel { return "\(opt) uses the letter \(base.letter.rawValue) three times in a row. \(feedbackBase)" }
                    if opt == repeatedLabel { return "\(opt) writes the same pitch twice under different letter names, so one step isn't a semitone. \(feedbackBase)" }
                    if opt == augStepLabel { return "\(opt) contains a leap larger than a semitone. \(feedbackBase)" }
                    return "\(opt) contains a whole-tone step. \(feedbackBase)"
                }
            ),
            confusableGroupID: "chromatic_spelling",
            reason: ctx.reason,
            correctStave: chromaticStave(correctRun),
            distractorStaves: wrongRuns.map(chromaticStave)
        )
    }
}
