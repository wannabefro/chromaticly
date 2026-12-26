import Foundation

// MARK: - Music in context (10 marks)

extension Grade5QuestionGenerator {
    private struct Passage {
        let key: KeySignature
        let clef: Clef
        let metre: Metre
        let notes: [StaveNote]
        let tempoText: String?
        let dynamicMark: String?
        let attribution: String?
        let restBar: Int?
        let tieBar: Int?
        let tonicTriadBar: Int?
        let repeatedRhythmPair: (Int, Int)?
        let hasFermataEnd: Bool
        var pitches: [Pitch] { notes.filter { !$0.isRest }.flatMap(\.pitches) }
    }

    private static let durationNames: [Double: String] = [
        0.5: "Quaver", 0.75: "Dotted quaver", 1: "Crotchet", 1.5: "Dotted crotchet",
        2: "Minim", 3: "Dotted minim", 4: "Semibreve",
    ]

    /// 4-bar numbered excerpt: 60% curated public-domain classical repertoire when scope matches,
    /// falling back seamlessly to a procedural 4-bar excerpt.
    private static func passage(_ rng: inout SeededRNG, clef requested: Clef? = nil, scope: ContextScope, requiredKind: Int? = nil) -> Passage {
        if requested == nil && rng.chance(0.6) {
            let keyIDs = Set(scope.keys.map(\.id))
            let clefSet = Set(scope.clefs + scope.rareClefs)
            let metreSet = Set(scope.metres.map(\.ts.display))
            let candidates = ClassicalRepertoire.excerpts.filter { ex in
                guard keyIDs.contains(ex.key.id),
                      clefSet.contains(ex.clef),
                      metreSet.contains(ex.timeSignature.display) else { return false }
                switch requiredKind {
                case 8: return ex.tonicTriadBar != nil || ex.tieBar != nil || ex.restBar != nil || ex.hasFermataEnd
                case 9: return ex.repeatedRhythmPair != nil
                case 10: return ex.tieBar != nil || ex.restBar != nil
                default: return true
                }
            }
            if let ex = candidates.isEmpty ? nil : rng.pick(candidates) {
                let metre = Grade5QuestionGenerator.metres.first { $0.ts == ex.timeSignature }
                    ?? Metre(ts: ex.timeSignature, kind: ex.metreKind, beats: ex.metreBeats, bar: [1])
                return Passage(
                    key: ex.key,
                    clef: ex.clef,
                    metre: metre,
                    notes: ex.notes,
                    tempoText: "\(ex.tempoText) — \(ex.composer)",
                    dynamicMark: ex.dynamicMark,
                    attribution: ex.attribution,
                    restBar: ex.restBar,
                    tieBar: ex.tieBar,
                    tonicTriadBar: ex.tonicTriadBar,
                    repeatedRhythmPair: ex.repeatedRhythmPair,
                    hasFermataEnd: ex.hasFermataEnd
                )
            }
        }
        let key = rng.pick(scope.keys)
        let clef = requested ?? (rng.chance(0.8) || scope.rareClefs.isEmpty ? rng.pick(scope.clefs) : rng.pick(scope.rareClefs))
        let metre = rng.pick(scope.metres.filter { $0.ts.denominator != 16 && $0.ts.denominator != 2 }.nilIfEmpty ?? scope.metres)
        let tonicBase = clef.bottomLineDiatonicStep + 2 + ((key.tonic.diatonicIndex - (clef.bottomLineDiatonicStep + 2)) % 7 + 7) % 7
        let tonicStep = tonicBase - clef.bottomLineDiatonicStep > 5 ? tonicBase - 7 : tonicBase
        let low = clef.bottomLineDiatonicStep - 2, high = clef.bottomLineDiatonicStep + 10
        func pitch(at step: Int) -> Pitch {
            let clamped = min(high, max(low, step))
            let degree = (((clamped - tonicStep) % 7) + 7) % 7 + 1
            return Pitch.fromDiatonicStep(clamped, accidental: key.accidental(ofDegree: degree, raised: key.mode == .minor && degree == 7))
        }

        let barDuration = metre.bar.reduce(0, +)
        let halfBar = max(0.5, barDuration / 2.0)
        // Bar 1: tonic triad arpeggio (1, 3, 5)
        let bar1: [StaveNote] = [
            StaveNote(pitches: [pitch(at: tonicStep)], duration: halfBar),
            StaveNote(pitches: [pitch(at: tonicStep + 2)], duration: max(0.5, halfBar / 2.0)),
            StaveNote(pitches: [pitch(at: tonicStep + 4)], duration: max(0.5, halfBar / 2.0)),
        ]
        // Bar 2: includes a rest on the final beat
        let bar2: [StaveNote] = [
            StaveNote(pitches: [pitch(at: tonicStep + 3)], duration: max(0.5, halfBar), barlineBefore: true),
            StaveNote(pitches: [pitch(at: tonicStep + 2)], duration: max(0.5, halfBar / 2.0)),
            StaveNote(pitches: [], duration: max(0.5, halfBar / 2.0), isRest: true),
        ]
        // Bar 3: echoes Bar 1's rhythm, starting on degree 5 with a tied repeat
        let bar3: [StaveNote] = [
            StaveNote(pitches: [pitch(at: tonicStep + 4)], duration: halfBar, barlineBefore: true),
            StaveNote(pitches: [pitch(at: tonicStep + 2)], duration: max(0.5, halfBar / 2.0), tiedToNext: true),
            StaveNote(pitches: [pitch(at: tonicStep + 2)], duration: max(0.5, halfBar / 2.0)),
        ]
        // Bar 4: cadence to tonic (raised 7th in minor)
        let leadingStep = key.mode == .minor ? tonicStep + 6 : tonicStep + 1
        let bar4: [StaveNote] = [
            StaveNote(pitches: [pitch(at: leadingStep)], duration: halfBar, barlineBefore: true),
            StaveNote(pitches: [pitch(at: tonicStep + (key.mode == .minor ? 7 : 0))], duration: halfBar, articulation: .fermata),
        ]

        let tempoText = rng.pick(["Allegro", "Andante", "Moderato", "Adagio"])
        let dynamicMark = rng.pick(["p", "mf", "f", "pp"])
        return Passage(
            key: key,
            clef: clef,
            metre: metre,
            notes: bar1 + bar2 + bar3 + bar4,
            tempoText: tempoText,
            dynamicMark: dynamicMark,
            attribution: nil,
            restBar: 2,
            tieBar: 3,
            tonicTriadBar: 1,
            repeatedRhythmPair: (1, 3),
            hasFermataEnd: true
        )
    }

    /// Grade-specific limits for the generated passage and which question kinds (0–10) may be asked.
    struct ContextScope {
        var keys = KeySignature.allGrade5Keys
        var clefs: [Clef] = [.treble, .bass]
        var rareClefs: [Clef] = [.alto, .tenor]
        var metres = Grade5QuestionGenerator.metres
        var kinds = Array(0...10)
        var instruments = TheoryCalculator.TransposingInstrument.allCases
    }

    static func musicInContext(_ ctx: GenContext, _ rng: inout SeededRNG, scope: ContextScope = ContextScope()) -> ExerciseQuestion {
        let kind = scope.kinds[Int(ctx.seed % UInt64(scope.kinds.count))]
        var p = passage(&rng, scope: scope, requiredKind: kind)
        let stave = { (p: Passage) in
            StaveScore(
                clef: p.clef,
                keySignature: p.key,
                timeSignature: p.metre.ts,
                notes: p.notes,
                tempoText: p.tempoText,
                dynamicMark: p.dynamicMark
            )
        }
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
                ),
                staveOverride: StaveScore(
                    clef: p.clef,
                    keySignature: p.key,
                    timeSignature: p.metre.ts,
                    notes: p.notes,
                    tempoText: term.term,
                    dynamicMark: p.dynamicMark
                )
            )
        case 8:
            var trueStatements: [String] = []
            if let tb = p.tonicTriadBar { trueStatements.append("All notes in bar \(tb) belong to the tonic triad") }
            if let tie = p.tieBar { trueStatements.append("Bar \(tie) contains two tied notes of the same pitch") }
            if let rb = p.restBar { trueStatements.append("Bar \(rb) contains a rest") }
            if p.hasFermataEnd { trueStatements.append("Bar 4 ends with a fermata on the tonic") }
            guard !trueStatements.isEmpty else {
                return musicInContext(GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason), &rng, scope: scope)
            }
            var falseStatements: [String] = []
            if p.restBar != 1 { falseStatements.append("Bar 1 contains a rest") }
            if p.tieBar != 4 { falseStatements.append("Bar 4 contains a tied note") }
            if p.hasFermataEnd == false { falseStatements.append("Bar 4 ends with a fermata") }
            if p.restBar != 2 { falseStatements.append("Bar 2 contains a rest") }
            falseStatements.append("All four bars have identical rhythms")
            let answer = rng.pick(trueStatements)
            return make(
                "context:true_false:5",
                prompt: "Which statement is TRUE about this 4-bar excerpt?",
                correct: answer,
                distractors: falseStatements,
                feedback: .init(
                    category: .clefMisread,
                    explanation: "Checking the score bar by bar confirms: \(answer.lowercased())." + (p.attribution.map { " (\($0).)" } ?? ""),
                    socratic: "Inspect each named bar directly on the score — look for rests, ties, chord tones, and the fermata.",
                    chips: ["Check bar numbers", "Look for ties & rests", "Walk me through it"]
                )
            )
        case 9:
            let pair = p.repeatedRhythmPair ?? (1, 3)
            let others = [1, 2, 3, 4].filter { $0 != pair.0 && $0 != pair.1 }.map { "Bar \($0)" }
            return make(
                "context:rhythm_compare:5",
                prompt: "Which bar has the exact same rhythm as Bar \(pair.0)?",
                correct: "Bar \(pair.1)",
                distractors: others + ["None of them"],
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "Bars \(pair.0) and \(pair.1) share the exact same rhythmic pattern." + (p.attribution.map { " (\($0).)" } ?? ""),
                    socratic: "Compare the note values and rests of each bar from left to right, ignoring pitch.",
                    chips: ["Ignore the pitches", "Compare durations", "Walk me through it"]
                )
            )
        case 10:
            let askTie: Bool = if p.tieBar != nil && p.restBar != nil { rng.chance(0.5) } else { p.tieBar != nil }
            guard let correctBar = askTie ? p.tieBar : p.restBar else {
                return musicInContext(GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason), &rng, scope: scope)
            }
            let feature = askTie ? "two tied notes" : "a rest"
            let prompt = askTie
                ? "In which bar of this excerpt do two tied notes appear?"
                : "In which bar of this excerpt does a rest appear?"
            return make(
                "context:bar_feature:5",
                prompt: prompt,
                correct: "Bar \(correctBar)",
                distractors: (1...4).filter { $0 != correctBar }.map { "Bar \($0)" },
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "You can see \(feature) printed in Bar \(correctBar)." + (p.attribution.map { " (\($0).)" } ?? ""),
                    socratic: "Scan each bar using the small italic bar numbers above the top line.",
                    chips: ["Follow bar numbers", "Scan left to right", "Walk me through it"]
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
