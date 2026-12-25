import Foundation

// MARK: - Music in context (10 marks)

extension Grade5QuestionGenerator {
    private struct Passage {
        let key: KeySignature
        let clef: Clef
        let metre: Metre
        let notes: [StaveNote]
        var pitches: [Pitch] { notes.flatMap(\.pitches) }
    }

    private static let durationNames: [Double: String] = [
        0.5: "Quaver", 0.75: "Dotted quaver", 1: "Crotchet", 1.5: "Dotted crotchet",
        2: "Minim", 3: "Dotted minim", 4: "Semibreve",
    ]

    /// One bar of melody in `key`: mostly stepwise, ending on the tonic; minor keys use the raised leading note.
    private static func passage(_ rng: inout SeededRNG, clef requested: Clef? = nil, scope: ContextScope) -> Passage {
        let key = rng.pick(scope.keys)
        let clef = requested ?? (rng.chance(0.8) || scope.rareClefs.isEmpty ? rng.pick(scope.clefs) : rng.pick(scope.rareClefs))
        let metre = rng.pick(scope.metres.filter { $0.ts.denominator != 16 && $0.ts.denominator != 2 }.nilIfEmpty ?? scope.metres)
        var durations: [Double] = []
        for (i, beat) in metre.bar.enumerated() {
            let splits: [[Double]] = switch beat {
            case 1: [[1], [0.5, 0.5]]
            case 1.5: [[1.5], [1, 0.5], [0.5, 0.5, 0.5]]
            case 2: [[2], [1, 1]]
            case 3: [[3], [2, 1], [1, 1, 1]]
            default: [[beat]]
            }
            // Cap the bar at 8 notes so the stave stays readable.
            let remainingBeats = metre.bar.count - i - 1
            durations += rng.pick(splits.filter { durations.count + $0.count + remainingBeats <= 8 }.nilIfEmpty ?? [[beat]])
        }
        if durations.count < 3 { durations = metre.bar.flatMap { $0 == 3 ? [2, 1] : ($0 == 2 ? [1, 1] : ($0 == 1.5 ? [1, 0.5] : [$0])) } }

        let tonicBase = clef.bottomLineDiatonicStep + 2 + ((key.tonic.diatonicIndex - (clef.bottomLineDiatonicStep + 2)) % 7 + 7) % 7
        let tonicStep = tonicBase - clef.bottomLineDiatonicStep > 5 ? tonicBase - 7 : tonicBase
        func pitch(at step: Int) -> Pitch {
            let degree = (((step - tonicStep) % 7) + 7) % 7 + 1
            return Pitch.fromDiatonicStep(step, accidental: key.accidental(ofDegree: degree, raised: key.mode == .minor && degree == 7))
        }
        let low = clef.bottomLineDiatonicStep - 2, high = clef.bottomLineDiatonicStep + 10
        var step = tonicStep + rng.pick([0, 2, 4])
        var steps: [Int] = []
        for i in durations.indices {
            if i == durations.count - 1 {
                step = [tonicStep, tonicStep + 7].filter { $0 <= high }.min { abs($0 - step) < abs($1 - step) } ?? tonicStep
            } else if i > 0 {
                let move = rng.pick([1, 1, 1, -1, -1, -1, 2, -2, 3, -3, 4])
                step += move
                if step < low || step > high { step -= 2 * move }
            }
            steps.append(min(high, max(low, step)))
        }
        if key.mode == .minor && durations.count >= 3 {
            // Show the raised leading note just before the final tonic.
            steps[durations.count - 2] = steps[durations.count - 1] - 1
        }
        let notes = zip(steps, durations).map { StaveNote(pitches: [pitch(at: $0.0)], duration: $0.1) }
        return Passage(key: key, clef: clef, metre: metre, notes: notes)
    }

    /// Grade-specific limits for the generated passage and which question kinds (0–6) may be asked.
    struct ContextScope {
        var keys = KeySignature.allGrade5Keys
        var clefs: [Clef] = [.treble, .bass]
        var rareClefs: [Clef] = [.alto, .tenor]
        var metres = Grade5QuestionGenerator.metres
        var kinds = Array(0...7)
        var instruments = TheoryCalculator.TransposingInstrument.allCases
    }

    static func musicInContext(_ ctx: GenContext, _ rng: inout SeededRNG, scope: ContextScope = ContextScope()) -> ExerciseQuestion {
        var p = passage(&rng, scope: scope)
        let stave = { (p: Passage) in StaveScore(clef: p.clef, keySignature: p.key, timeSignature: p.metre.ts, notes: p.notes) }
        let readingFeedback = { (answer: String, how: String) in
            QuestionFactory.Feedback(
                category: .clefMisread,
                explanation: "\(how) In the \(p.clef.title.lowercased()) clef, \(p.clef.anchorDescription). Check the key signature and any accidentals: the answer is \(answer).",
                socratic: "Check the clef and key signature before reading any notes.",
                chips: ["Check clef & key", "Read each note", "Walk me through it"]
            )
        }
        func make(_ kind: String, prompt: String, correct: String, distractors: [String], feedback: QuestionFactory.Feedback, staveOverride: StaveScore? = nil, interactionMode: QuestionInteractionMode = .multipleChoice, expectedPitchName: String? = nil) -> ExerciseQuestion {
            QuestionFactory.make(
                id: "g5_context_\(ctx.seed)",
                section: .musicInContext,
                atomID: kind,
                prompt: prompt,
                stave: staveOverride ?? stave(p),
                correct: correct,
                distractors: distractors,
                rng: &rng,
                feedback: feedback,
                reason: ctx.reason,
                interactionMode: interactionMode,
                expectedPitchName: expectedPitchName
            )
        }

        let kind = scope.kinds[Int(ctx.seed % UInt64(scope.kinds.count))]
        switch kind {
        case 0, 1:
            let highest = kind == 0
            let sorted = p.pitches.sorted()
            let target = highest ? sorted.last! : sorted.first!
            let misread = Pitch(letter: (p.clef == .treble ? Clef.bass : Clef.treble).pitch(atPosition: p.clef.staffPosition(for: target)).letter, accidental: target.accidental, octave: 0)
            let others = Set(p.pitches.map(\.pitchClassName)).subtracting([target.pitchClassName])
            let neighbour = TheoryCalculator.transpose(target, diatonicSteps: highest ? 1 : -1, semitones: highest ? 2 : -2)
            return make(
                highest ? "context:highest_note:5" : "context:lowest_note:5",
                prompt: "What is the \(highest ? "highest" : "lowest") note in this passage?",
                correct: target.pitchClassName,
                distractors: others.sorted().shuffled(using: &rng) + [misread.pitchClassName, target.letter.rawValue, neighbour.pitchClassName]
                    + (1...7).map { p.key.pitch(ofDegree: $0, tonicOctave: 4).pitchClassName }.shuffled(using: &rng),
                feedback: readingFeedback(target.pitchClassName, "Find the \(highest ? "highest" : "lowest") notehead on the stave first."),
                interactionMode: .pitchProduction,
                expectedPitchName: target.pitchClassName
            )
        case 2:
            let m = p.metre
            let wrong = scope.metres.filter { $0.label != m.label }.map(\.label) + ["Simple duple", "Simple triple", "Simple quadruple"].filter { $0 != m.label }
            let preferred = [m.kind == "Simple" ? "Compound \(m.beats)" : "Simple \(m.beats)", m.kind == "Irregular" ? "Irregular \(m.beats == "quintuple" ? "septuple" : "quintuple")" : "Irregular quintuple"]
            return make(
                "context:time_sig:5",
                prompt: "How would you describe the time signature of this passage?",
                correct: m.label,
                distractors: preferred.filter { wrong.contains($0) } + Array(Set(wrong)).sorted().shuffled(using: &rng),
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "\(m.ts.display) is \(m.label.lowercased()) time.",
                    socratic: "Is the top number 2, 3 or 4 (simple), 6, 9 or 12 (compound), or 5 or 7 (irregular)?",
                    chips: ["Read the top number", "Simple, compound or irregular?", "Walk me through it"]
                )
            )
        case 3:
            let pitches = p.pitches
            guard let pairIndex = pitches.indices.dropLast().first(where: { pitches[$0].diatonicStep != pitches[$0 + 1].diatonicStep }) else {
                return musicInContext(GenContext(seed: ctx.seed &+ UInt64(scope.kinds.count), foundation: ctx.foundation, reason: ctx.reason), &rng, scope: scope)
            }
            let a = pitches[pairIndex], b = pitches[pairIndex + 1]
            let (lo, hi) = a < b ? (a, b) : (b, a)
            let name = TheoryCalculator.intervalName(from: lo, to: hi)
            let number = hi.diatonicStep - lo.diatonicStep + 1
            let others = TheoryCalculator.qualities(forNumber: number).map { TheoryCalculator.intervalLabel(quality: $0, number: number) }
            let neighbourNumber = number >= 15 ? 14 : number + 1
            let neighbour = TheoryCalculator.intervalLabel(quality: TheoryCalculator.isPerfectFamily(neighbourNumber) ? "Perfect" : "Major", number: neighbourNumber)
            let ordinal = ["first", "second", "third", "fourth", "fifth", "sixth", "seventh"][min(pairIndex, 6)]
            return make(
                "context:interval:5",
                prompt: "Name the melodic interval between the \(ordinal) and \(["second", "third", "fourth", "fifth", "sixth", "seventh", "eighth"][min(pairIndex, 6)]) notes of this passage.",
                correct: name,
                distractors: others.shuffled(using: &rng) + [neighbour],
                feedback: .init(
                    category: .compoundIntervalArithmetic,
                    explanation: "\(lo.displayName) to \(hi.displayName) spans \(number) letter names and \(hi.midiNumber - lo.midiNumber) \(hi.midiNumber - lo.midiNumber == 1 ? "semitone" : "semitones"): \(name.lowercased()). Don't forget the key signature.",
                    socratic: "Read both notes (with the key signature), count the letter names, then the semitones.",
                    chips: ["Apply the key signature", "Count letters, then semitones", "Walk me through it"]
                )
            )
        case 4:
            let key = p.key
            let parallel = KeySignature.allGrade5Keys.first { $0.mode != key.mode && $0.tonic == key.tonic && $0.tonicAccidental == key.tonicAccidental }
            let leadingNote = key.mode == .minor ? " The raised 7th (\(key.pitch(ofDegree: 7, tonicOctave: 4, raised: true).explicitName)) confirms the minor key." : ""
            return make(
                "context:key:5",
                prompt: "This passage ends on the tonic. Which key is it in?",
                correct: key.displayName,
                distractors: { () -> [String] in
                    let candidates = [key.relativePair, parallel, key.sharpFlatTwin, key.neighbour(by: 1), key.neighbour(by: -1)].compactMap { $0 }
                    let inScope = candidates.filter { scope.keys.contains($0) } + scope.keys.filter { $0 != key }.shuffled(using: &rng)
                    return (inScope + candidates).map(\.displayName)
                }(),
                feedback: .init(
                    category: .keySignatureOmission,
                    explanation: "The key signature has \(key.accidentalSummary), so it's \(key.displayName) or its relative. It ends on \(key.tonicName), so it's \(key.displayName).\(leadingNote)",
                    socratic: "Which two keys share this key signature? Then look at the last note and any accidentals.",
                    chips: ["Read the key signature", "Check the final note", "Walk me through it"]
                )
            )
        case 5:
            let value = p.notes.map(\.duration).max() ?? 1
            let name = durationNames[value] ?? "Crotchet"
            let wrong = durationNames.filter { $0.key != value }
                .sorted { (abs($0.key - value), $0.key) < (abs($1.key - value), $1.key) }
                .map(\.value)
            return make(
                "find_bar:longest:5",
                prompt: "What is the value of the longest note in this passage?",
                correct: name,
                distractors: wrong,
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "The longest note is a \(name.lowercased()) (\(Int(value * 2)) \(Int(value * 2) == 1 ? "quaver" : "quavers") long).",
                    socratic: "Compare the noteheads, stems and dots. Which note lasts the longest?",
                    chips: ["Open or filled head?", "Look for dots", "Walk me through it"]
                )
            )
        case 7:
            let deck = CurriculumStore.shared.allTerms.filter { $0.category != "signs" }
            guard !deck.isEmpty else { return musicInContext(GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason), &rng, scope: scope) }
            let pool = deck.filter { $0.grade == 5 }.nilIfEmpty ?? deck
            let term = rng.pick(pool)
            return make(
                "context:dynamic_term:5",
                prompt: "This passage is marked \"\(term.term)\". What does that tell the performer?",
                correct: term.meaning,
                distractors: termDistractors(for: term, in: deck, rng: &rng, key: \.meaning),
                feedback: .init(
                    category: .termConfusion,
                    explanation: "\"\(term.term)\" (\(term.language)) means \"\(term.meaning)\".",
                    socratic: "Does \"\(term.term)\" describe speed, volume, or character?",
                    chips: ["Speed, volume or mood?", "Look for a root word", "Walk me through it"]
                )
            )
        default:
            p = passage(&rng, clef: .treble, scope: scope)
            let instrument = rng.pick(scope.instruments)
            guard let first = p.pitches.first else { return musicInContext(GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason), &rng, scope: scope) }
            let concert = instrument.concertFromWritten(first)
            let wrongWay = instrument.writtenFromConcert(first)
            let others = TheoryCalculator.TransposingInstrument.allCases
                .filter { $0.writtenAboveConcert.semitones != instrument.writtenAboveConcert.semitones }
                .map { $0.concertFromWritten(first).pitchClassName }
            return make(
                "context:transposition:5",
                prompt: "This passage is written for \(instrument.rawValue). What is the concert pitch of its first note?",
                correct: concert.pitchClassName,
                distractors: [wrongWay.pitchClassName, first.pitchClassName] + others,
                feedback: .init(
                    category: .transpositionDirection,
                    explanation: "The \(instrument.rawValue) sounds lower than written, so written \(first.pitchClassName) sounds as \(concert.pitchClassName).",
                    socratic: "Does a \(instrument.rawValue) sound higher or lower than written, and by what interval?",
                    chips: ["Sounds lower than written", "Count the interval", "Walk me through it"],
                    highlightNoteIndex: 0
                ),
                staveOverride: StaveScore(clef: .treble, keySignature: p.key, timeSignature: p.metre.ts, notes: p.notes, instrumentProgram: instrument.audioProgram),
                interactionMode: .pitchProduction,
                expectedPitchName: concert.pitchClassName
            )
        }
    }
}
