import Foundation

/// Cumulative ABRSM Grades 1–4 question generator (dispatched from `Grade5QuestionGenerator` when `grade != .grade5`).
/// Reuses the procedural Grade 5 builders with grade-limited keys, clefs and metres wherever the topic overlaps.
enum Grade1To4QuestionGenerator {
    typealias G5 = Grade5QuestionGenerator

    static func generate(
        section: Grade5Section,
        grade: ExamGrade,
        seed: UInt64,
        includeFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        var rng = SeededRNG(seed: seed)
        let ctx = GenContext(seed: seed, foundation: false, reason: pedagogicalReason)
        let q: ExerciseQuestion = switch section {
        case .keysAndScales: keysAndScales(grade, ctx, &rng)
        case .pitchAndTransposition: pitch(grade, ctx, &rng)
        case .rhythm: rhythm(grade, ctx, &rng)
        case .intervals: intervals(grade, ctx, &rng)
        case .chordsAndCadences: chords(grade, ctx, &rng)
        case .termsAndSigns: terms(grade, ctx, &rng)
        case .musicInContext: context(grade, ctx, &rng)
        }
        return q.retagged(id: "g\(grade.rawValue)_\(q.id)", atomID: "g\(grade.rawValue):\(q.atomID)")
    }

    static func generate(
        forAtomID atomID: String,
        grade: ExamGrade,
        seed: UInt64,
        isFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        var rng = SeededRNG(seed: seed)
        let ctx = GenContext(seed: seed, foundation: isFoundationRepair, reason: pedagogicalReason)
        let rawParts = atomID.split(separator: ":").map(String.init)
        let parts = (rawParts.first.map { $0.count == 2 && $0.hasPrefix("g") } == true) ? Array(rawParts.dropFirst()) : rawParts
        let family = parts.first ?? ""
        let arg = parts.count > 1 ? parts[1] : nil
        let pool = KeySignature.keys(for: grade)
        let staveClefs = clefs(for: grade)
        let simpleBasic: Set<String> = ["2/4", "3/4", "4/4"]
        let simpleAll: Set<String> = simpleBasic.union(["2/2", "3/2", "4/2", "3/8"])
        let compound8: Set<String> = ["6/8", "9/8", "12/8"]
        let allowedMetres: Set<String> = switch grade {
        case .grade1: simpleBasic
        case .grade2: simpleAll
        case .grade3: simpleAll.union(compound8)
        default: Set(G5.metres.filter { $0.kind != "Irregular" }.map(\.ts.display))
        }
        let metrePool = G5.metres.filter { allowedMetres.contains($0.ts.display) }

        let q: ExerciseQuestion
        switch family {
        case "key_sig": q = G5.keySignature(ctx, &rng, target: arg.flatMap(KeySignature.from(id:)).flatMap { pool.contains($0) ? $0 : nil }, pool: pool, clefs: staveClefs)
        case "scale_degree": q = scaleDegreeNumber(ctx, &rng, pool: pool)
        case "major_steps": q = semitonePairs(ctx, &rng, pool: pool)
        case "relative": q = G5.relativeKey(ctx, &rng, pool: pool)
        case "scale": q = G5.minorScale(ctx, &rng, pool: pool)
        case "degree": q = G5.technicalDegree(ctx, &rng, pool: pool)
        case "chromatic": q = grade >= .grade4 ? G5.chromaticScale(ctx, &rng) : keysAndScales(grade, ctx, &rng)
        case "note_read":
            if grade >= .grade4 && arg == "alto" {
                q = G5.clefReading(ctx, &rng, clef: .alto)
            } else {
                let forcedClef: Clef? = arg == "treble" ? .treble : (arg == "bass" ? .bass : nil)
                q = noteName(ctx, &rng, positions: grade == .grade1 ? 0...8 : -4...12, accidentals: grade >= .grade2, clef: forcedClef)
            }
        case "enharmonic": q = grade >= .grade4 ? G5.enharmonic(ctx, &rng) : pitch(grade, ctx, &rng)
        case "transpose": q = G5.clefTransposition(ctx, &rng, clefs: staveClefs)
        case "values": q = noteValueEquivalence(grade, ctx, &rng)
        case "metre": q = grade >= .grade3 ? G5.metreClassification(ctx, &rng, pool: metrePool) : beatsInBar(ctx, &rng, metres: metrePool)
        case "bar_completion": q = G5.barCompletion(ctx, &rng) { allowedMetres.contains($0.display) }
        case "tuplet": q = G5.tuplet(ctx, &rng, target: arg.flatMap(Int.init) ?? (grade == .grade2 ? 3 : 2))
        case "interval_simple": q = intervals(grade, ctx, &rng)
        case "tonic_triad", "chord": q = chords(grade, ctx, &rng)
        case "term": q = G5.termMeaning(ctx, &rng, slug: arg, maxGrade: grade.rawValue)
        case "ornament": q = grade >= .grade4 ? G5.ornament(ctx, &rng, target: arg) : terms(grade, ctx, &rng)
        case "context", "find_bar":
            let kindMap = ["highest_note": 0, "highest": 0, "lowest_note": 1, "lowest": 1, "time_sig": 2, "interval": 3, "key": 4, "longest": 5]
            var scope = G5.ContextScope()
            scope.keys = grade == .grade1 ? KeySignature.majorKeys(for: grade) : KeySignature.keys(for: grade)
            scope.rareClefs = grade >= .grade4 ? [.alto] : []
            scope.metres = metrePool
            if let mapped = arg.flatMap({ kindMap[$0] }) {
                scope.kinds = [mapped]
            } else {
                scope.kinds = switch grade {
                case .grade1, .grade2: [0, 1, 4, 5]
                case .grade3: [0, 1, 2, 4, 5]
                default: [0, 1, 2, 3, 4, 5]
                }
            }
            return G5.musicInContext(ctx, &rng, scope: scope).retagged(id: "g\(grade.rawValue)_\(ctx.seed)", atomID: "g\(grade.rawValue):\(family):\(arg ?? "5")")
        default:
            return generate(section: G5.section(forAtomID: atomID), grade: grade, seed: seed, includeFoundationRepair: isFoundationRepair, pedagogicalReason: pedagogicalReason)
        }
        return q.retagged(id: "g\(grade.rawValue)_\(q.id)", atomID: "g\(grade.rawValue):\(q.atomID)")
    }

    private static func clefs(for grade: ExamGrade) -> [Clef] {
        grade >= .grade4 ? [.treble, .bass, .alto] : [.treble, .bass]
    }

    // MARK: - Keys & scales

    private static func keysAndScales(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let pool = KeySignature.keys(for: grade)
        let staveClefs = clefs(for: grade)
        switch grade {
        case .grade1:
            switch ctx.seed % 3 {
            case 0: return G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
            case 1: return scaleDegreeNumber(ctx, &rng, pool: pool)
            default: return semitonePairs(ctx, &rng, pool: pool)
            }
        case .grade2, .grade3:
            switch ctx.seed % 4 {
            case 0: return G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
            case 1: return G5.minorScale(ctx, &rng, pool: pool)
            case 2: return G5.relativeKey(ctx, &rng, pool: pool)
            default: return scaleDegreeNumber(ctx, &rng, pool: pool)
            }
        default:
            switch ctx.seed % 4 {
            case 0: return G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
            case 1: return G5.technicalDegree(ctx, &rng, pool: pool)
            case 2: return G5.chromaticScale(ctx, &rng)
            default: return G5.minorScale(ctx, &rng, pool: pool)
            }
        }
    }

    private static func scaleDegreeNumber(_ ctx: GenContext, _ rng: inout SeededRNG, pool: [KeySignature]) -> ExerciseQuestion {
        let key = rng.pick(pool)
        let degree = rng.int(in: 2...7)
        let raise = key.mode == .minor && degree == 7
        func note(_ d: Int) -> String { key.pitch(ofDegree: d, tonicOctave: 4, raised: key.mode == .minor && d == 7).pitchClassName }
        let ordinals = [2: "2nd", 3: "3rd", 4: "4th", 5: "5th", 6: "6th", 7: "7th"]
        let letterOnly = key.letter(ofDegree: degree).rawValue
        return QuestionFactory.make(
            id: "scale_degree_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "scale_degree:\(key.id)",
            prompt: "Which note is the \(ordinals[degree] ?? "\(degree)th") degree of \(key.displayName)\(raise ? " (harmonic)" : "")?",
            stave: nil,
            correct: note(degree),
            distractors: [letterOnly, note(degree == 7 ? 1 : degree + 1), note(degree - 1), note(degree <= 5 ? degree + 2 : degree - 2)],
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "Counting up from \(note(1)) in \(key.displayName) (\(key.accidentalSummary)), degree \(degree) is \(note(degree)).",
                socratic: "Count up the scale from the tonic, remembering the key signature of \(key.displayName).",
                chips: ["Count from the tonic", "Check the key signature", "Walk me through it"]
            ),
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: note(degree)
        )
    }

    private static func semitonePairs(_ ctx: GenContext, _ rng: inout SeededRNG, pool: [KeySignature]) -> ExerciseQuestion {
        let key = rng.pick(pool.filter { $0.mode == .major })
        func note(_ d: Int) -> String { key.pitch(ofDegree: ((d - 1) % 7) + 1, tonicOctave: 4).pitchClassName }
        let upper = rng.chance(0.5)
        let (a, b) = upper ? (7, 8) : (3, 4)
        let pairs = [(1, 2), (2, 3), (4, 5), (5, 6), (6, 7)].map { "\(note($0.0))–\(note($0.1))" }
        return QuestionFactory.make(
            id: "semitone_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "major_steps:\(key.id)",
            prompt: "In \(key.displayName), which two notes are a semitone apart (degrees \(a)–\(b))?",
            stave: nil,
            correct: "\(note(a))–\(note(b))",
            distractors: pairs.shuffled(using: &rng),
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "A major scale goes tone–tone–semitone–tone–tone–tone–semitone, so the semitones fall between degrees 3–4 and 7–8. In \(key.displayName) those are \(note(3))–\(note(4)) and \(note(7))–\(note(8)).",
                socratic: "Write out \(key.displayName) and number the notes. Where do the semitones fall?",
                chips: ["T–T–S–T–T–T–S", "Number the degrees", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    // MARK: - Pitch

    private static func pitch(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        switch grade {
        case .grade1:
            return noteName(ctx, &rng, positions: 0...8, accidentals: false)
        case .grade2:
            return noteName(ctx, &rng, positions: -4...12, accidentals: true)
        case .grade3:
            return ctx.seed % 2 == 0
                ? G5.clefTransposition(ctx, &rng, clefs: [.treble, .bass])
                : noteName(ctx, &rng, positions: -4...12, accidentals: true)
        default:
            switch ctx.seed % 3 {
            case 0: return G5.clefReading(ctx, &rng, clef: .alto)
            case 1: return G5.enharmonic(ctx, &rng)
            default: return G5.clefTransposition(ctx, &rng, clefs: [.treble, .bass, .alto])
            }
        }
    }

    private static func noteName(_ ctx: GenContext, _ rng: inout SeededRNG, positions: ClosedRange<Int>, accidentals: Bool, clef forcedClef: Clef? = nil) -> ExerciseQuestion {
        let clef: Clef = forcedClef ?? rng.pick([.treble, .bass])
        let pos = rng.int(in: positions)
        let natural = clef.pitch(atPosition: pos)
        let acc: Accidental = accidentals && rng.chance(0.35) ? rng.pick([.sharp, .flat]) : .natural
        let target = Pitch(letter: natural.letter, accidental: acc, octave: natural.octave)
        let other: Clef = clef == .treble ? .bass : .treble
        let misread = Pitch(letter: other.pitch(atPosition: pos).letter, accidental: acc, octave: 0).pitchClassName
        let neighbours = [1, -1, 2].map { Pitch(letter: NoteLetter.from(diatonicIndex: target.letter.diatonicIndex + $0), accidental: acc, octave: 0).pitchClassName }
        let ledger = pos < -1 || pos > 9
        return QuestionFactory.make(
            id: "note_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "note_read:\(clef.rawValue):\(target.letter.rawValue)\(target.octave)",
            prompt: "Name this \(ledger ? "ledger-line " : "")note in the \(clef.title.lowercased()) clef.",
            stave: StaveScore(clef: clef, notes: [StaveNote(pitches: [target], duration: 4.0, printedAccidental: acc == .natural ? nil : acc)]),
            correct: target.pitchClassName,
            distractors: [misread] + (acc == .natural ? [] : [target.letter.rawValue]) + neighbours,
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: "In the \(clef.title.lowercased()) clef, \(clef.anchorDescription). Counting lines and spaces from there gives \(target.pitchClassName).",
                socratic: "Find the clef's anchor line, then count each line and space to the note.",
                chips: ["Find the anchor line", "Count lines and spaces", "Walk me through it"],
                perOption: { opt in
                    opt == misread ? "\(opt) is what this note would be in the \(other.title.lowercased()) clef. Check which clef is shown." : nil
                },
                highlightNoteIndex: 0
            ),
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: target.pitchClassName
        )
    }

    // MARK: - Rhythm

    private static func rhythm(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let simpleBasic: Set<String> = ["2/4", "3/4", "4/4"]
        let simpleAll: Set<String> = simpleBasic.union(["2/2", "3/2", "4/2", "3/8"])
        let compound8: Set<String> = ["6/8", "9/8", "12/8"]
        let allowed: Set<String> = switch grade {
        case .grade1: simpleBasic
        case .grade2: simpleAll
        case .grade3: simpleAll.union(compound8)
        default: Set(G5.metres.filter { $0.kind != "Irregular" }.map(\.ts.display))
        }
        let metrePool = G5.metres.filter { allowed.contains($0.ts.display) }
        switch (grade, ctx.seed % 3) {
        case (_, 0): return noteValueEquivalence(grade, ctx, &rng)
        case (_, 1): return G5.barCompletion(ctx, &rng) { allowed.contains($0.display) }
        case (.grade1, _): return beatsInBar(ctx, &rng, metres: metrePool)
        case (.grade2, _): return G5.tuplet(ctx, &rng, target: 3)
        case (.grade3, _): return G5.metreClassification(ctx, &rng, pool: metrePool)
        default: return ctx.seed % 2 == 0 ? G5.metreClassification(ctx, &rng, pool: metrePool) : G5.tuplet(ctx, &rng, target: 2)
        }
    }

    private static func noteValueEquivalence(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        // Lengths in demisemiquavers.
        var values: [(String, Int)] = [("semibreve", 32), ("dotted minim", 24), ("minim", 16), ("dotted crotchet", 12), ("crotchet", 8), ("quaver", 4)]
        if grade >= .grade2 { values += [("dotted quaver", 6), ("semiquaver", 2)] }
        if grade >= .grade3 { values += [("demisemiquaver", 1)] }
        if grade >= .grade4 { values += [("breve", 64), ("double-dotted minim", 28), ("double-dotted crotchet", 14)] }
        let units = values.filter { !$0.0.contains("dotted") }
        var pairs: [((String, Int), (String, Int))] = []
        for big in values {
            for small in units where big.1 > small.1 && big.1 % small.1 == 0 && big.1 / small.1 <= 16 {
                pairs.append((big, small))
            }
        }
        let (big, small) = rng.pick(pairs)
        let n = big.1 / small.1
        let wrong = [n + 1, n - 1, n * 2, n / 2, n + 2].filter { $0 > 0 && $0 != n }
        let plural = small.0 + "s"
        return QuestionFactory.make(
            id: "values_\(ctx.seed)",
            section: .rhythm,
            atomID: "values:\(big.0)",
            prompt: "How many \(plural) last as long as one \(big.0)?",
            stave: nil,
            correct: "\(n)",
            distractors: wrong.map { "\($0)" },
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "One \(big.0) lasts as long as \(n) \(n == 1 ? small.0 : plural)." + (big.0.contains("double-dotted")
                    ? " The first dot adds half the note's value and the second adds a quarter."
                    : (big.0.contains("dotted") ? " A dot adds half the note's value again." : "")),
                socratic: "Break the \(big.0) down step by step into smaller values. Remember what a dot adds.",
                chips: ["Halve step by step", "A dot adds half", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    private static func beatsInBar(_ ctx: GenContext, _ rng: inout SeededRNG, metres: [G5.Metre]) -> ExerciseQuestion {
        let metre = rng.pick(metres)
        let unit = ["4": "crotchet", "2": "minim", "8": "quaver"]["\(metre.ts.denominator)"] ?? "crotchet"
        let n = metre.ts.numerator
        let askSignature = rng.chance(0.4)
        return QuestionFactory.make(
            id: "beats_\(ctx.seed)",
            section: .rhythm,
            atomID: "metre:\(metre.ts.display)",
            prompt: askSignature
                ? "Which time signature has \(n) \(unit) beats in each bar?"
                : "How many \(unit) beats are there in each bar of this time signature?",
            stave: askSignature ? nil : StaveScore(clef: .treble, timeSignature: metre.ts, notes: G5.barNotes(metre.bar, rng: &rng)),
            correct: askSignature ? metre.ts.display : "\(n)",
            distractors: askSignature
                ? ["\(n)/2", "\(n)/8", "\(n == 4 ? 3 : n + 1)/\(metre.ts.denominator)", "\(max(2, n - 1))/\(metre.ts.denominator)"]
                : ["\(n + 1)", "\(max(1, n - 1))", "\(n * 2)", "\(n + 2)"],
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "The top number (\(n)) gives the number of beats, and the bottom number (\(metre.ts.denominator)) shows they are \(unit) beats.",
                socratic: "Which number in the time signature counts the beats?",
                chips: ["Top = how many", "Bottom = what kind", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    // MARK: - Intervals

    private static func intervals(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        if grade == .grade4 {
            return G5.interval(ctx, &rng, clefs: clefs(for: grade), maxNumber: 8)
        }
        let pool = grade == .grade3 ? KeySignature.keys(for: grade) : KeySignature.majorKeys(for: grade)
        let key = rng.pick(pool)
        let clef: Clef = rng.pick([.treble, .bass])
        // Tonic sits low on the stave so an octave above stays within one ledger line.
        let tonicStep = (clef.bottomLineDiatonicStep - 2...clef.bottomLineDiatonicStep + 4).first { (($0 % 7) + 7) % 7 == key.tonic.diatonicIndex } ?? clef.bottomLineDiatonicStep
        let tonicOctave = Int(floor(Double(tonicStep) / 7.0))
        let degree = rng.int(in: 2...8)
        let lower = key.pitch(ofDegree: 1, tonicOctave: tonicOctave)
        let upper = key.pitch(ofDegree: degree, tonicOctave: tonicOctave, raised: key.mode == .minor && degree == 7)
        let numberLabel = { (n: Int) in n == 8 ? "Octave" : TheoryCalculator.ordinalLabel(n) }
        let correct: String
        var distractors: [String]
        if grade == .grade3 {
            correct = TheoryCalculator.intervalName(from: lower, to: upper)
            let neighbours = [degree - 1, degree + 1, degree - 2, degree + 2].filter { (2...8).contains($0) }
            distractors = TheoryCalculator.qualities(forNumber: degree).filter { ["Major", "Minor", "Perfect"].contains($0) }
                .map { TheoryCalculator.intervalLabel(quality: $0, number: degree) }
            for n in neighbours {
                distractors += TheoryCalculator.isPerfectFamily(n) ? ["Perfect \(TheoryCalculator.ordinalLabel(n))"] : ["Major", "Minor"].map { TheoryCalculator.intervalLabel(quality: $0, number: n) }
            }
            distractors = distractors.shuffled(using: &rng)
        } else {
            correct = numberLabel(degree)
            distractors = (2...8).filter { $0 != degree }.sorted { abs($0 - degree) < abs($1 - degree) }.map(numberLabel)
        }
        return QuestionFactory.make(
            id: "interval_\(ctx.seed)",
            section: .intervals,
            atomID: "interval_simple:\(degree)",
            prompt: grade == .grade3
                ? "Name this interval above the tonic of \(key.displayName) (number and quality)."
                : "Give the number of this interval above the tonic of \(key.displayName).",
            stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: [lower, upper], duration: 4.0)]),
            correct: correct,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .compoundIntervalArithmetic,
                explanation: "\(lower.pitchClassName) up to \(upper.pitchClassName) spans \(degree) letter names" + (grade == .grade3 ? " and \(upper.midiNumber - lower.midiNumber) semitones: \(correct.lowercased())." : ", so it's \(degree == 8 ? "an" : "a") \(correct.lowercased())."),
                socratic: "Count the tonic as 1, then count every letter name up to the top note.",
                chips: ["Tonic = 1", "Count letter names", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    // MARK: - Chords

    private static func chords(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let pool = KeySignature.keys(for: grade)
        let key = rng.pick(pool)
        let clef: Clef = rng.pick([.treble, .bass])
        let anchor = clef.bottomLineDiatonicStep + 2
        let names = { (d: Int) in key.triad(degree: d, inversion: 0, bassNear: 30).map(\.pitchClassName).joined(separator: "–") }

        if grade == .grade4 {
            let functions = [1: "Tonic (I)", 4: "Subdominant (IV)", 5: "Dominant (V)", 2: "Supertonic (II)"]
            let degree = rng.pick([1, 4, 5])
            let chord = key.triad(degree: degree, inversion: 0, bassNear: anchor)
            if rng.chance(0.5) {
                return QuestionFactory.make(
                    id: "primary_\(ctx.seed)",
                    section: .chordsAndCadences,
                    atomID: "chord:\(["I", "", "", "IV", "V"][degree - 1]):a",
                    prompt: "In \(key.displayName), which triad is this?",
                    stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: chord, duration: 4.0)]),
                    correct: functions[degree] ?? "",
                    distractors: functions.filter { $0.key != degree }.sorted { $0.key < $1.key }.map(\.value),
                    rng: &rng,
                    feedback: .init(
                        category: .chordInversionConfusion,
                        explanation: "The lowest note of this root-position triad is \(chord[0].pitchClassName), degree \(degree) of \(key.displayName): \(functions[degree] ?? "")." + (key.mode == .minor && degree == 5 ? " In a minor key, V uses the raised 7th." : ""),
                        socratic: "Find the root (the lowest note in root position) and count its degree from the tonic.",
                        chips: ["Find the root", "Count from the tonic", "Walk me through it"]
                    ),
                    reason: ctx.reason
                )
            }
            return QuestionFactory.make(
                id: "primary_notes_\(ctx.seed)",
                section: .chordsAndCadences,
                atomID: "chord:\(["I", "", "", "IV", "V"][degree - 1]):a",
                prompt: "Which notes make the \([1: "tonic (I)", 4: "subdominant (IV)", 5: "dominant (V)"][degree] ?? "") triad of \(key.displayName)?",
                stave: nil,
                correct: names(degree),
                distractors: [1, 2, 4, 5, 6].filter { $0 != degree }.map(names),
                rng: &rng,
                feedback: .init(
                    category: .chordInversionConfusion,
                    explanation: "Chord \(["I", "", "", "IV", "V"][degree - 1]) in \(key.displayName) is \(names(degree)).",
                    socratic: "Find the root by counting up from the tonic, then add the 3rd and 5th above it using the key signature.",
                    chips: ["Find the root", "Add 3rd and 5th", "Walk me through it"]
                ),
                reason: ctx.reason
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
                    explanation: "The lowest note of a root-position tonic triad is the tonic (\(key.tonicName)), and its 3rd (\(triad[1].pitchClassName)) makes it \(key.mode.rawValue): \(key.displayName).",
                    socratic: "Read the lowest note, then check whether the 3rd above it is major or minor.",
                    chips: ["Lowest note = tonic", "Major or minor 3rd?", "Walk me through it"]
                ),
                reason: ctx.reason
            )
        }
        let others = KeySignature.allGrade5Keys.filter { $0.id != key.id && abs($0.accidentalsCount) <= abs(key.accidentalsCount) + 2 }
            .shuffled(using: &rng)
            .map { $0.triad(degree: 1, inversion: 0, bassNear: 30).map(\.pitchClassName).joined(separator: "–") }
        let wrongThird = Pitch(letter: triad[1].letter, accidental: key.mode == .major ? (triad[1].accidental.lowered ?? .flat) : (triad[1].accidental.raised ?? .sharp), octave: 4)
        return QuestionFactory.make(
            id: "tonic_triad_notes_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "tonic_triad:\(key.id)",
            prompt: "Which notes make the tonic triad of \(key.displayName)?",
            stave: nil,
            correct: names(1),
            distractors: ["\(triad[0].pitchClassName)–\(wrongThird.pitchClassName)–\(triad[2].pitchClassName)"] + others,
            rng: &rng,
            feedback: .init(
                category: .chordInversionConfusion,
                explanation: "The tonic triad of \(key.displayName) is the 1st, 3rd and 5th notes of the scale: \(names(1)).",
                socratic: "Take the 1st, 3rd and 5th notes of the scale, using the key signature.",
                chips: ["Degrees 1, 3, 5", "Check the key signature", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    // MARK: - Terms & signs

    private static func terms(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        if grade == .grade4 && ctx.seed % 3 == 2 { return G5.ornament(ctx, &rng) }
        return ctx.seed % 2 == 0
            ? G5.termMeaning(ctx, &rng, maxGrade: grade.rawValue)
            : G5.termFromMeaning(ctx, &rng, maxGrade: grade.rawValue)
    }

    // MARK: - Music in context

    private static func context(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        var scope = G5.ContextScope()
        scope.keys = grade == .grade1 ? KeySignature.majorKeys(for: grade) : KeySignature.keys(for: grade)
        scope.rareClefs = grade >= .grade4 ? [.alto] : []
        let simple: Set<String> = grade == .grade1 ? ["2/4", "3/4", "4/4"] : ["2/4", "3/4", "4/4", "3/8"]
        scope.metres = G5.metres.filter { m in
            simple.contains(m.ts.display) || (grade >= .grade3 && m.kind == "Compound" && m.ts.denominator == 8)
                || (grade >= .grade4 && m.kind == "Compound")
        }
        scope.kinds = switch grade {
        case .grade1, .grade2: [0, 1, 4, 5]
        case .grade3: [0, 1, 2, 4, 5]
        default: [0, 1, 2, 3, 4, 5]
        }
        return G5.musicInContext(ctx, &rng, scope: scope)
    }
}
