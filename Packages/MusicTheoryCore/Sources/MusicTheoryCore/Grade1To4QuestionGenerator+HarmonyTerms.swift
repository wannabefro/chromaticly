import Foundation

// MARK: - Grades 1–4 Intervals, Chords, Terms & Context

extension Grade1To4QuestionGenerator {
    static func intervals(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        if grade == .grade4 {
            return G5.interval(ctx, &rng, clefs: clefs(for: grade), maxNumber: 8)
        }
        let pool = grade == .grade3 ? KeySignature.keys(for: grade) : KeySignature.majorKeys(for: grade)
        let key = rng.pick(pool)
        let clef: Clef = rng.pick([.treble, .bass])
        let tonicStep = (clef.bottomLineDiatonicStep - 2...clef.bottomLineDiatonicStep + 4)
            .first { (($0 % 7) + 7) % 7 == key.tonic.diatonicIndex } ?? clef.bottomLineDiatonicStep
        let tonicOctave = Int(floor(Double(tonicStep) / 7.0))
        let degree = rng.int(in: 2...8)
        let lower = key.pitch(ofDegree: 1, tonicOctave: tonicOctave)
        let upper = key.pitch(ofDegree: degree, tonicOctave: tonicOctave, raised: key.mode == .minor && degree == 7)
        let numberLabel = { (n: Int) in n == 8 ? "Octave" : TheoryCalculator.ordinalLabel(n) }
        let melodic = grade == .grade3 && rng.chance(0.45)
        let semitones = upper.midiNumber - lower.midiNumber

        let correct: String
        var distractors: [String]
        if grade == .grade3 {
            correct = TheoryCalculator.intervalName(from: lower, to: upper)
            let neighbours = [degree - 1, degree + 1, degree - 2, degree + 2].filter { (2...8).contains($0) }
            distractors = TheoryCalculator.qualities(forNumber: degree).filter { ["Major", "Minor", "Perfect"].contains($0) }
                .map { TheoryCalculator.intervalLabel(quality: $0, number: degree) }
            for n in neighbours {
                distractors += TheoryCalculator.isPerfectFamily(n)
                    ? ["Perfect \(TheoryCalculator.ordinalLabel(n))"]
                    : ["Major", "Minor"].map { TheoryCalculator.intervalLabel(quality: $0, number: n) }
            }
            distractors = distractors.shuffled(using: &rng)
        } else {
            correct = numberLabel(degree)
            distractors = (2...8).filter { $0 != degree }.sorted { abs($0 - degree) < abs($1 - degree) }.map(numberLabel)
        }

        let notes = melodic
            ? [StaveNote(pitches: [lower], duration: 2.0), StaveNote(pitches: [upper], duration: 2.0)]
            : [StaveNote(pitches: [lower, upper], duration: 4.0)]
        let explanation = grade == .grade3
            ? "1. Count letter names from \(lower.pitchClassName) (1) up to \(upper.pitchClassName): \(degree). 2. Count semitones: \(semitones). 3. That gives \(indefiniteArticle(for: correct)) \(correct.lowercased())."
            : "1. Count the tonic (\(lower.pitchClassName)) as 1. 2. Count every letter name up to \(upper.pitchClassName): \(degree), giving \(degree == 8 ? "an" : "a") \(correct.lowercased())."
        return QuestionFactory.make(
            id: "interval_\(ctx.seed)",
            section: .intervals,
            atomID: "interval_simple:\(degree)",
            prompt: grade == .grade3
                ? "Name this \(melodic ? "melodic" : "harmonic") interval above the tonic of \(key.displayName) (number and quality)."
                : "Give the number of this interval above the tonic of \(key.displayName).",
            stave: StaveScore(clef: clef, keySignature: key, notes: notes),
            correct: correct,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .compoundIntervalArithmetic,
                explanation: explanation,
                socratic: grade == .grade3
                    ? "Count letter names starting on 1 for the number, then check the semitone distance for major, minor, or perfect."
                    : "Count the tonic as 1, then count every letter name up to the top note.",
                chips: grade == .grade3
                    ? ["Tonic = 1", "Count semitones", "Walk me through it"]
                    : ["Tonic = 1", "Count letter names", "Walk me through it"],
                perOption: { opt in
                    if grade == .grade3 && opt.hasSuffix(" \(TheoryCalculator.ordinalLabel(degree))") {
                        return "Right number (\(numberLabel(degree))), but check the quality: \(semitones) semitones makes it \(correct.lowercased())."
                    }
                    return nil
                },
                highlightNoteIndex: 0
            ),
            reason: ctx.reason
        )
    }

    static func chords(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let pool = KeySignature.keys(for: grade)
        let key = rng.pick(pool)
        let clef: Clef = rng.pick([.treble, .bass])
        let anchor = clef.bottomLineDiatonicStep + 2
        let names = { (d: Int) in key.triad(degree: d, inversion: 0, bassNear: 30).map(\.pitchClassName).joined(separator: "–") }

        if grade == .grade4 {
            let functions = [1: "Tonic (I)", 4: "Subdominant (IV)", 5: "Dominant (V)", 2: "Supertonic (II)"]
            let romans = [1: "I", 2: "II", 4: "IV", 5: "V"]
            let degree = rng.pick([1, 4, 5])
            let chord = key.triad(degree: degree, inversion: 0, bassNear: anchor)
            let minorVNote = key.mode == .minor && degree == 5 ? " In a minor key, chord V raises the 7th degree (\(chord[1].pitchClassName))." : ""
            if rng.chance(0.5) {
                return QuestionFactory.make(
                    id: "primary_\(ctx.seed)",
                    section: .chordsAndCadences,
                    atomID: "chord:\(romans[degree] ?? "I"):a",
                    prompt: "In \(key.displayName), which triad is this?",
                    stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: chord, duration: 4.0)]),
                    correct: functions[degree] ?? "",
                    distractors: functions.filter { $0.key != degree }.sorted { $0.key < $1.key }.map(\.value),
                    rng: &rng,
                    feedback: .init(
                        category: .chordInversionConfusion,
                        explanation: "1. Read the root (lowest note) in root position: \(chord[0].pitchClassName). 2. Count from \(key.tonicName) in \(key.displayName): degree \(degree), giving \(functions[degree] ?? "").\(minorVNote)",
                        socratic: "Find the lowest note of this root-position triad and count its degree from \(key.tonicName).",
                        chips: ["Find the root", "Count from the tonic", "Walk me through it"],
                        highlightNoteIndex: 0
                    ),
                    reason: ctx.reason
                )
            }
            let triadLabel = functions[degree]?.lowercased() ?? "tonic (I)"
            let correctNotes = names(degree)
            let otherDegs = [1, 2, 4, 5, 6].filter { $0 != degree }
            let chordStave: (Int) -> StaveScore = { d in
                StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: key.triad(degree: d, inversion: 0, bassNear: anchor), duration: 4.0)])
            }
            return QuestionFactory.make(
                id: "primary_notes_\(ctx.seed)",
                section: .chordsAndCadences,
                atomID: "chord:\(romans[degree] ?? "I"):a",
                prompt: "Which triad is the \(triadLabel) triad of \(key.displayName)?",
                stave: nil,
                correct: correctNotes,
                distractors: otherDegs.map(names),
                rng: &rng,
                feedback: .init(
                    category: .chordInversionConfusion,
                    explanation: "1. Start on degree \(degree) of \(key.displayName): \(chord[0].pitchClassName). 2. Stack a 3rd and a 5th above using the key signature (\(key.accidentalSummary)).\(minorVNote) 3. That gives \(correctNotes).",
                    socratic: "Find the root by counting up from the tonic, then add the 3rd and 5th above it using the key signature.",
                    chips: ["Find the root", "Add 3rd and 5th", "Walk me through it"]
                ),
                reason: ctx.reason,
                correctStave: chordStave(degree),
                distractorStaves: otherDegs.map(chordStave)
            )
        }

        let triad = key.triad(degree: 1, inversion: 0, bassNear: anchor)
        let parallel = KeySignature.allGrade5Keys.first { $0.mode != key.mode && $0.tonic == key.tonic && $0.tonicAccidental == key.tonicAccidental }
        let keyDistractors = ((grade == .grade1 ? [] : [parallel, key.relativePair]) + pool.shuffled(using: &rng)).compactMap { $0?.displayName }
        // Grade 1 has only major keys, so a key signature would reveal the answer.
        let showKeySignature = grade != .grade1 && rng.chance(0.5)
        if rng.chance(0.6) {
            return QuestionFactory.make(
                id: "tonic_triad_\(ctx.seed)",
                section: .chordsAndCadences,
                atomID: "tonic_triad:\(key.id)",
                prompt: "This is a tonic triad in root position. Which key is it from?",
                stave: StaveScore(clef: clef, keySignature: showKeySignature ? key : nil, notes: [StaveNote(pitches: triad, duration: 4.0)]),
                correct: key.displayName,
                distractors: keyDistractors,
                rng: &rng,
                feedback: .init(
                    category: .chordInversionConfusion,
                    explanation: "1. The lowest note is the tonic: \(key.tonicName). 2. Check the 3rd (\(triad[1].pitchClassName)): it forms a \(key.mode.rawValue) 3rd above \(key.tonicName). 3. Therefore this is \(key.displayName).",
                    socratic: "Read the lowest note, then check whether the 3rd above it is major or minor.",
                    chips: ["Lowest note = tonic", "Major or minor 3rd?", "Walk me through it"],
                    perOption: { opt in
                        if opt == parallel?.displayName {
                            return "\(opt) has the same tonic (\(key.tonicName)), but the 3rd \(triad[1].pitchClassName) makes this triad \(key.mode.rawValue): \(key.displayName)."
                        }
                        return nil
                    },
                    highlightNoteIndex: 0
                ),
                reason: ctx.reason
            )
        }
        let others = KeySignature.allGrade5Keys.filter { $0.id != key.id && abs($0.accidentalsCount) <= abs(key.accidentalsCount) + 2 }
            .shuffled(using: &rng)
            .map { $0.triad(degree: 1, inversion: 0, bassNear: 30).map(\.pitchClassName).joined(separator: "–") }
        let wrongThird = Pitch(letter: triad[1].letter, accidental: key.mode == .major ? (triad[1].accidental.lowered ?? .flat) : (triad[1].accidental.raised ?? .sharp), octave: 4)
        let wrongThirdLabel = "\(triad[0].pitchClassName)–\(wrongThird.pitchClassName)–\(triad[2].pitchClassName)"
        return QuestionFactory.make(
            id: "tonic_triad_notes_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "tonic_triad:\(key.id)",
            prompt: "Which notes make the tonic triad of \(key.displayName)?",
            stave: nil,
            correct: names(1),
            distractors: [wrongThirdLabel] + others,
            rng: &rng,
            feedback: .init(
                category: .chordInversionConfusion,
                explanation: "1. Take degrees 1, 3, and 5 of \(key.displayName). 2. Apply the key signature (\(key.accidentalSummary)). 3. That gives \(names(1)).",
                socratic: "Take the 1st, 3rd and 5th notes of the scale, using the key signature.",
                chips: ["Degrees 1, 3, 5", "Check the key signature", "Walk me through it"],
                perOption: { opt in
                    opt == wrongThirdLabel
                        ? "\(opt) has the wrong quality of 3rd for a \(key.mode.rawValue) triad. Check the key signature of \(key.displayName): \(names(1))."
                        : nil
                }
            ),
            reason: ctx.reason
        )
    }

    static func terms(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        if grade == .grade4 {
            switch ctx.seed % 4 {
            case 0: return G5.termMeaning(ctx, &rng, maxGrade: 4)
            case 1: return G5.termFromMeaning(ctx, &rng, maxGrade: 4)
            case 2: return G5.ornament(ctx, &rng, clefs: clefs(for: grade))
            default:
                let g4Families = ["instrument_sound", "instrument", "instrument_clef_upper"]
                return G5.instrumentsAndVoices(ctx, &rng, atomFamily: rng.pick(g4Families))
            }
        }
        return ctx.seed % 2 == 0
            ? G5.termMeaning(ctx, &rng, maxGrade: grade.rawValue)
            : G5.termFromMeaning(ctx, &rng, maxGrade: grade.rawValue)
    }

    static func anacrusisQuestion(_ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let g4 = Pitch(letter: .g, octave: 4)
        let c5 = Pitch(letter: .c, octave: 5)
        let cases: [(TimeSignature, Double, String, [String], String)] = [
            (TimeSignature(3, 4), 1.0, "2 crotchets (a minim)", ["3 crotchets (a dotted minim)", "1 crotchet", "4 crotchets (a semibreve)"], "3 − 1 = 2 crotchets (a minim)."),
            (TimeSignature(4, 4), 1.0, "3 crotchets (a dotted minim)", ["4 crotchets (a semibreve)", "2 crotchets (a minim)", "1 crotchet"], "4 − 1 = 3 crotchets (a dotted minim)."),
            (TimeSignature(4, 4), 0.5, "3½ crotchets", ["4 crotchets", "3 crotchets", "2½ crotchets"], "4 − ½ = 3½ crotchets."),
            (TimeSignature(6, 8), 0.5, "5 quavers", ["6 quavers", "4 quavers", "3 quavers"], "6 − 1 = 5 quavers."),
            (TimeSignature(3, 4), 0.5, "5 quavers", ["6 quavers", "4 quavers", "2 quavers"], "6 − 1 = 5 quavers."),
        ]
        let (ts, upbeat, answer, distractors, arithmetic) = rng.pick(cases)
        let notes = [
            StaveNote(pitches: [g4], duration: upbeat),
            StaveNote(pitches: [c5], duration: Double(ts.numerator) * 4.0 / Double(ts.denominator), barlineBefore: true),
        ]
        let explanation = "1. An upbeat (anacrusis) bar starts before the first full bar. 2. By convention, the upbeat plus the final bar add up to one complete bar of \(ts.display). 3. Subtracting the upbeat leaves: \(arithmetic)"
        return QuestionFactory.make(
            id: "g3_anacrusis_\(ctx.seed)",
            section: .rhythm,
            atomID: "bar_completion:\(ts.display)",
            prompt: "This piece in \(ts.display) begins with an upbeat (anacrusis). How long should the final bar last?",
            stave: StaveScore(clef: .treble, timeSignature: ts, notes: notes),
            correct: answer,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: explanation,
                socratic: "Remember that the upbeat and the final bar together must equal one complete bar of \(ts.display).",
                chips: ["Upbeat + final = 1 bar", "Subtract the upbeat", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    static func context(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        G5.musicInContext(ctx, &rng, scope: G5.contextScope(for: grade))
    }
}
