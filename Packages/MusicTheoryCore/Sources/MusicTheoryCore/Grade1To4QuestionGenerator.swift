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
        let allowedMetres = allowedMetreSet(for: grade)
        let metrePool = G5.metres.filter { allowedMetres.contains($0.ts.display) }

        let q: ExerciseQuestion
        switch family {
        case "key_sig":
            q = G5.keySignature(
                ctx, &rng,
                target: arg.flatMap(KeySignature.from(id:)).flatMap { pool.contains($0) ? $0 : nil },
                pool: pool, clefs: staveClefs
            )
        case "key_sig_layout":
            q = grade >= .grade4
                ? G5.keySignatureLayout(ctx, &rng, targetClef: arg.flatMap(Clef.init(rawValue:)).flatMap { $0 == .tenor ? .alto : $0 })
                : G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
        case "scale_degree":
            q = scaleDegreeNumber(ctx, &rng, pool: pool)
        case "major_steps":
            q = semitonePairs(ctx, &rng, pool: pool)
        case "relative":
            q = G5.relativeKey(ctx, &rng, pool: pool)
        case "scale":
            let melodicFlag: Bool? = grade == .grade2 ? false : arg.map { $0.hasSuffix("_melodic") }
            q = G5.minorScale(ctx, &rng, melodic: melodicFlag, pool: pool)
        case "degree":
            q = G5.technicalDegree(ctx, &rng, pool: pool)
        case "chromatic":
            q = grade >= .grade4 ? G5.chromaticScale(ctx, &rng, clefs: staveClefs) : keysAndScales(grade, ctx, &rng)
        case "note_read":
            if grade >= .grade4 && arg == "alto" {
                q = G5.clefReading(ctx, &rng, clef: .alto)
            } else {
                let forcedClef: Clef? = arg == "treble" ? .treble : (arg == "bass" ? .bass : nil)
                q = noteName(ctx, &rng, positions: grade == .grade1 ? 0...8 : -4...12, accidentals: grade >= .grade2, clef: forcedClef)
            }
        case "enharmonic":
            q = grade >= .grade4 ? G5.enharmonic(ctx, &rng, clefs: staveClefs) : pitch(grade, ctx, &rng)
        case "transpose":
            q = grade == .grade3 && arg == "octave"
                ? octaveTransposition(ctx, &rng)
                : G5.clefTransposition(ctx, &rng, clefs: staveClefs)
        case "values":
            q = noteValueEquivalence(grade, ctx, &rng)
        case "metre":
            q = grade >= .grade3 ? G5.metreClassification(ctx, &rng, pool: metrePool) : beatsInBar(ctx, &rng, metres: metrePool)
        case "bar_completion":
            q = G5.barCompletion(ctx, &rng) { allowedMetres.contains($0.display) }
        case "tuplet":
            q = G5.tuplet(ctx, &rng, target: arg.flatMap(Int.init) ?? (grade == .grade2 ? 3 : 2))
        case "interval_simple":
            q = intervals(grade, ctx, &rng)
        case "tonic_triad", "chord":
            q = chords(grade, ctx, &rng)
        case "term":
            q = G5.termMeaning(ctx, &rng, slug: arg, maxGrade: grade.rawValue)
        case "ornament":
            q = grade >= .grade4 ? G5.ornament(ctx, &rng, target: arg, clefs: staveClefs) : terms(grade, ctx, &rng)
        case "instrument", "instrument_sound", "instrument_clef_upper":
            q = grade >= .grade4 ? G5.instrumentsAndVoices(ctx, &rng, atomFamily: family, target: arg) : terms(grade, ctx, &rng)
        case "context", "find_bar":
            let kindMap = ["highest_note": 0, "highest": 0, "lowest_note": 1, "lowest": 1, "time_sig": 2, "interval": 3, "key": 4, "longest": 5, "dynamic_term": 7, "true_false": 8, "rhythm_compare": 9, "bar_feature": 10, "bar_compare": 11, "count_feature": 12, "shortest_or_tie": 13, "score_marking": 14]
            var scope = G5.contextScope(for: grade)
            scope.metres = metrePool
            if let mapped = arg.flatMap({ kindMap[$0] }) {
                scope.kinds = [mapped]
            }
            return G5.musicInContext(ctx, &rng, scope: scope).retagged(id: "g\(grade.rawValue)_\(ctx.seed)", atomID: "g\(grade.rawValue):\(family):\(arg ?? "5")")
        default:
            return generate(section: G5.section(forAtomID: atomID), grade: grade, seed: seed, includeFoundationRepair: isFoundationRepair, pedagogicalReason: pedagogicalReason)
        }
        return q.retagged(id: "g\(grade.rawValue)_\(q.id)", atomID: "g\(grade.rawValue):\(q.atomID)")
    }

    static func clefs(for grade: ExamGrade) -> [Clef] {
        grade >= .grade4 ? [.treble, .bass, .alto] : [.treble, .bass]
    }

    static func allowedMetreSet(for grade: ExamGrade) -> Set<String> {
        let simpleBasic: Set<String> = ["2/4", "3/4", "4/4"]
        let simpleAll: Set<String> = simpleBasic.union(["2/2", "3/2", "4/2", "3/8"])
        let compound8: Set<String> = ["6/8", "9/8", "12/8"]
        return switch grade {
        case .grade1: simpleBasic
        case .grade2: simpleAll
        case .grade3: simpleAll.union(compound8)
        default: Set(G5.metres.filter { $0.kind != "Irregular" }.map(\.ts.display))
        }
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
        case .grade2:
            // ABRSM Grade 2 covers A, E, and D harmonic minor only (melodic minor begins in Grade 3).
            switch ctx.seed % 4 {
            case 0: return G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
            case 1: return G5.minorScale(ctx, &rng, melodic: false, pool: pool)
            case 2: return G5.relativeKey(ctx, &rng, pool: pool)
            default: return scaleDegreeNumber(ctx, &rng, pool: pool)
            }
        case .grade3:
            switch ctx.seed % 5 {
            case 0: return G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
            case 1: return G5.minorScale(ctx, &rng, melodic: true, pool: pool)
            case 2: return G5.minorScale(ctx, &rng, melodic: false, pool: pool)
            case 3: return G5.relativeKey(ctx, &rng, pool: pool)
            default: return scaleDegreeNumber(ctx, &rng, pool: pool)
            }
        default:
            switch ctx.seed % 5 {
            case 0: return G5.keySignature(ctx, &rng, pool: pool, clefs: staveClefs)
            case 1: return G5.technicalDegree(ctx, &rng, pool: pool)
            case 2: return G5.chromaticScale(ctx, &rng, clefs: staveClefs)
            case 3: return G5.minorScale(ctx, &rng, pool: pool)
            default: return G5.keySignatureLayout(ctx, &rng, targetClef: rng.pick([.alto, .treble, .bass]))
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
        let correct = note(degree)
        let explanation = "1. Start on \(note(1)) as degree 1 in \(key.displayName) (\(key.accidentalSummary)). 2. Count up \(degree) letter names to \(letterOnly). 3. Apply the key signature\(raise ? " and raise the 7th for harmonic minor" : "") to get \(correct)."
        return QuestionFactory.make(
            id: "scale_degree_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "scale_degree:\(key.id)",
            prompt: "Which note is the \(ordinals[degree] ?? "\(degree)th") degree of \(key.displayName)\(raise ? " (harmonic)" : "")?",
            stave: nil,
            correct: correct,
            distractors: [letterOnly, note(degree == 7 ? 1 : degree + 1), note(degree - 1), note(degree <= 5 ? degree + 2 : degree - 2)],
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: explanation,
                socratic: "Count up the scale from the tonic, remembering the key signature of \(key.displayName).",
                chips: ["Count from the tonic", "Check the key signature", "Walk me through it"],
                perOption: { opt in
                    if opt == letterOnly && letterOnly != correct {
                        return "\(opt) has the right letter name, but misses the accidental from \(key.displayName)\(raise ? " or the raised 7th" : ""). \(explanation)"
                    }
                    return nil
                }
            ),
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: correct
        )
    }

    private static func semitonePairs(_ ctx: GenContext, _ rng: inout SeededRNG, pool: [KeySignature]) -> ExerciseQuestion {
        let key = rng.pick(pool.filter { $0.mode == .major })
        func pitch(_ d: Int) -> Pitch { key.pitch(ofDegree: ((d - 1) % 7) + 1, tonicOctave: d == 8 ? 5 : 4) }
        func note(_ d: Int) -> String { pitch(d).pitchClassName }
        let upper = rng.chance(0.5)
        let (a, b) = upper ? (7, 8) : (3, 4)
        let scaleStave = StaveScore(
            clef: .treble,
            keySignature: key,
            notes: (1...8).map { StaveNote(pitches: [pitch($0)], duration: 0.5) }
        )
        let pairs = [(1, 2), (2, 3), (4, 5), (5, 6), (6, 7)].map { "\(note($0.0))–\(note($0.1))" }
        return QuestionFactory.make(
            id: "semitone_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "major_steps:\(key.id)",
            prompt: "In \(key.displayName), which two notes are a semitone apart (degrees \(a)–\(b))?",
            stave: scaleStave,
            correct: "\(note(a))–\(note(b))",
            distractors: pairs.shuffled(using: &rng),
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "1. Every major scale follows T–T–S–T–T–T–S. 2. That places semitones strictly between degrees 3–4 and 7–8. 3. In \(key.displayName) those are \(note(3))–\(note(4)) and \(note(7))–\(note(8)).",
                socratic: "Number the notes of \(key.displayName) from 1 to 8. Where do the two semitones always fall in a major scale?",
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
            // Emphasize ledger lines above and below in treble and bass.
            let useLedger = ctx.seed % 2 == 0
            let positions: ClosedRange<Int> = useLedger ? (rng.chance(0.5) ? -4...(-1) : 9...12) : 0...8
            return noteName(ctx, &rng, positions: positions, accidentals: true)
        case .grade3:
            switch ctx.seed % 3 {
            case 0: return octaveTransposition(ctx, &rng)
            case 1: return G5.clefTransposition(ctx, &rng, clefs: [.treble, .bass])
            default: return noteName(ctx, &rng, positions: -4...12, accidentals: true)
            }
        default:
            switch ctx.seed % 3 {
            case 0: return G5.clefReading(ctx, &rng, clef: .alto)
            case 1: return G5.enharmonic(ctx, &rng, clefs: clefs(for: grade))
            default: return G5.clefTransposition(ctx, &rng, clefs: [.treble, .bass, .alto])
            }
        }
    }

    private static func octaveTransposition(_ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        var (source, target, sourcePos, targetPos, shift) = (Clef.treble, Clef.bass, 2, 10, -1)
        for _ in 0..<24 {
            let s: Clef = rng.pick([.treble, .bass])
            let t: Clef = s == .treble ? .bass : .treble
            let sh = s == .treble ? -1 : 1
            let sp = rng.int(in: -2...8)
            let tp = s.bottomLineDiatonicStep + sp + sh * 7 - t.bottomLineDiatonicStep
            if (-2...10).contains(tp) {
                (source, target, sourcePos, targetPos, shift) = (s, t, sp, tp, sh)
                break
            }
        }
        let pitch = source.pitch(atPosition: sourcePos)
        let moved = target.pitch(atPosition: targetPos)
        let dirWord = shift > 0 ? "higher" : "lower"
        func option(_ pos: Int) -> String { "\(target.title) clef, \(Clef.describe(position: pos))" }
        let unisonPos = source.bottomLineDiatonicStep + sourcePos - target.bottomLineDiatonicStep
        let distractors = [option(unisonPos), option(sourcePos), option(targetPos + 1), option(targetPos - 1), option(targetPos + 2)]
        return QuestionFactory.make(
            id: "g3_octave_trans_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "transpose:octave",
            prompt: "Place a note one octave \(dirWord) than this \(source.title.lowercased())-clef note on the \(target.title.lowercased()) stave.",
            stave: StaveScore(clef: source, notes: [StaveNote(pitches: [pitch], duration: 4.0)]),
            correct: option(targetPos),
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: "1. Read the note with its octave: \(pitch.displayName). 2. Shift one octave \(dirWord) to get \(moved.displayName). 3. In the \(target.title.lowercased()) clef, \(target.anchorDescription), placing \(moved.displayName) on the \(Clef.describe(position: targetPos)).",
                socratic: "Name the exact note and octave (Middle C = C4), shift by one octave \(dirWord), then locate it using the \(target.title.lowercased()) clef's anchor line.",
                chips: ["Name note + octave", "Shift one octave \(dirWord)", "Find target anchor"],
                perOption: { opt in
                    if opt == option(unisonPos) {
                        return "\(opt) is at the same pitch (\(pitch.displayName)), not one octave \(dirWord) (\(moved.displayName))."
                    }
                    if opt == option(sourcePos) {
                        return "That copies the same line or space in a different clef. You need \(moved.displayName): \(option(targetPos))."
                    }
                    return nil
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: "alto_vs_tenor_clef",
            reason: ctx.reason,
            interactionMode: .staveNotePlacement,
            staveNoteTarget: StaveNoteTarget(
                targetClef: target,
                keySignature: nil,
                expectedStaffPosition: targetPos,
                expectedPitch: moved,
                initialStaffPosition: 4,
                sourceStaffPosition: sourcePos
            )
        )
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
        let stepNote = ledger ? " Count each ledger line and space from the edge of the stave." : ""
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
                explanation: "1. Check the clef: \(clef.anchorDescription). 2. Count lines and spaces to the note head (\(Clef.describe(position: pos))).\(stepNote) 3. That gives \(target.pitchClassName).",
                socratic: "Find the clef's anchor line, then count each line and space to the note.",
                chips: ["Find the anchor line", "Count lines and spaces", "Walk me through it"],
                perOption: { opt in
                    if opt == misread {
                        return "\(opt) is what this note would be in the \(other.title.lowercased()) clef. Check which clef is shown."
                    }
                    if acc != .natural && opt == target.letter.rawValue {
                        return "Right letter name, but don't forget the printed \(acc == .sharp ? "sharp" : "flat"): \(target.pitchClassName)."
                    }
                    return nil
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
        let allowed = allowedMetreSet(for: grade)
        let metrePool = G5.metres.filter { allowed.contains($0.ts.display) }
        switch grade {
        case .grade1:
            switch ctx.seed % 3 {
            case 0: return noteValueEquivalence(grade, ctx, &rng)
            case 1: return G5.barCompletion(ctx, &rng) { allowed.contains($0.display) }
            default: return beatsInBar(ctx, &rng, metres: metrePool)
            }
        case .grade2:
            switch ctx.seed % 4 {
            case 0: return noteValueEquivalence(grade, ctx, &rng)
            case 1: return G5.barCompletion(ctx, &rng) { allowed.contains($0.display) }
            case 2: return G5.tuplet(ctx, &rng, target: 3)
            default: return beatsInBar(ctx, &rng, metres: metrePool.filter { ["2/2", "3/2", "4/2", "3/8"].contains($0.ts.display) }.nilIfEmpty ?? metrePool)
            }
        case .grade3:
            switch ctx.seed % 5 {
            case 0: return noteValueEquivalence(grade, ctx, &rng)
            case 1: return G5.barCompletion(ctx, &rng) { ["6/8", "9/8", "12/8", "3/8", "2/4", "3/4", "4/4"].contains($0.display) }
            case 2: return G5.metreClassification(ctx, &rng, pool: metrePool.filter { ["6/8", "9/8", "12/8"].contains($0.ts.display) }.nilIfEmpty ?? metrePool)
            case 3: return G5.visualBeamingGrouping(ctx, &rng, targetTS: rng.pick(["6/8", "3/4", "9/8"]))
            default: return anacrusisQuestion(ctx, &rng)
            }
        default:
            switch ctx.seed % 5 {
            case 0: return noteValueEquivalence(grade, ctx, &rng)
            case 1: return G5.barCompletion(ctx, &rng) { ["6/4", "9/4", "6/16", "9/16", "12/16"].contains($0.display) }
            case 2: return G5.metreClassification(ctx, &rng, pool: metrePool.filter { ["6/4", "9/4", "6/16", "9/16", "12/16"].contains($0.ts.display) }.nilIfEmpty ?? metrePool)
            case 3: return G5.tuplet(ctx, &rng, target: 2)
            default: return G5.visualBeamingGrouping(ctx, &rng, targetTS: rng.pick(["6/4", "6/16"]))
            }
        }
    }

    private static func noteValueEquivalence(_ grade: ExamGrade, _ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        // Lengths in demisemiquavers, paired with crotchet-unit duration for stave engraving.
        var values: [(String, Int, Double)] = [
            ("semibreve", 32, 4.0), ("dotted minim", 24, 3.0), ("minim", 16, 2.0),
            ("dotted crotchet", 12, 1.5), ("crotchet", 8, 1.0), ("quaver", 4, 0.5),
        ]
        if grade >= .grade2 { values += [("dotted quaver", 6, 0.75), ("semiquaver", 2, 0.25)] }
        if grade >= .grade3 { values += [("demisemiquaver", 1, 0.125)] }
        if grade >= .grade4 { values += [("breve", 64, 8.0), ("double-dotted minim", 28, 3.5), ("double-dotted crotchet", 14, 1.75)] }
        let units = values.filter { !$0.0.contains("dotted") }
        var pairs: [((String, Int, Double), (String, Int, Double))] = []
        for big in values {
            for small in units where big.1 > small.1 && big.1 % small.1 == 0 && big.1 / small.1 <= 16 {
                pairs.append((big, small))
            }
        }
        let (big, small) = rng.pick(pairs)
        let n = big.1 / small.1
        let wrong = [n + 1, n - 1, n * 2, n / 2, n + 2].filter { $0 > 0 && $0 != n }
        let plural = small.0 + "s"
        let pitch = Pitch(letter: rng.pick([.g, .a, .b]), octave: 4)
        let dotRule = big.0.contains("double-dotted")
            ? " The first dot adds half the note's value and the second adds a quarter of the original value."
            : (big.0.contains("dotted") ? " A dot adds half the note's value again." : "")
        let explanation = "1. Break the \(big.0) down into smaller equal values.\(dotRule) 2. One \(big.0) lasts as long as \(n) \(n == 1 ? small.0 : plural)."
        return QuestionFactory.make(
            id: "values_\(ctx.seed)",
            section: .rhythm,
            atomID: "values:\(big.0)",
            prompt: "How many \(plural) last as long as one \(big.0)?",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [pitch], duration: big.2)]),
            correct: "\(n)",
            distractors: wrong.map { "\($0)" },
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: explanation,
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
        let explanation = "1. The top number (\(n)) gives the number of beats per bar. 2. The bottom number (\(metre.ts.denominator)) tells you each beat is \(indefiniteArticle(for: unit)) \(unit) beat. 3. That gives \(metre.ts.display)."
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
                ? ["\(n)/4", "\(n)/2", "\(n)/8", "\(n == 4 ? 3 : n + 1)/\(metre.ts.denominator)", "\(max(2, n - 1))/\(metre.ts.denominator)"]
                : ["\(n + 1)", "\(max(1, n - 1))", "\(n * 2)", "\(n + 2)"],
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: explanation,
                socratic: "Which number in the time signature counts how many beats are in a bar, and which shows the beat value?",
                chips: ["Top = how many", "Bottom = what kind", "Walk me through it"],
                perOption: { opt in
                    if askSignature && opt.hasPrefix("\(n)/") {
                        return "Right number of beats (\(n)), but the bottom number in \(opt) stands for a different beat value. \(explanation)"
                    }
                    return nil
                }
            ),
            reason: ctx.reason
        )
    }
}
