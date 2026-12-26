import Foundation

// MARK: - Music in context (10 marks)

extension Grade5QuestionGenerator {
    /// Grade-specific limits for the generated passage and which question kinds (0–15) may be asked.
    struct ContextScope {
        var keys = KeySignature.allGrade5Keys
        var clefs: [Clef] = [.treble, .bass]
        var rareClefs: [Clef] = [.alto, .tenor]
        var metres = Grade5QuestionGenerator.metres
        var kinds = Array(0...15)
        var instruments = TheoryCalculator.TransposingInstrument.allCases
        var maxGrade: Int = 5
    }

    static func contextScope(for grade: ExamGrade) -> ContextScope {
        var scope = ContextScope()
        scope.maxGrade = grade.rawValue
        if grade < .grade5 {
            scope.keys = grade == .grade1 ? KeySignature.majorKeys(for: grade) : KeySignature.keys(for: grade)
            scope.rareClefs = grade >= .grade4 ? [.alto] : []
            let simple: Set<String> = grade == .grade1 ? ["2/4", "3/4", "4/4"] : ["2/4", "3/4", "4/4", "3/8"]
            scope.metres = metres.filter { m in
                simple.contains(m.ts.display)
                    || (grade >= .grade3 && m.kind == "Compound" && m.ts.denominator == 8)
                    || (grade >= .grade4 && m.kind == "Compound")
            }
            scope.kinds = switch grade {
            case .grade1, .grade2: [0, 1, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14]
            case .grade3: [0, 1, 2, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14]
            default: [0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14]
            }
        }
        return scope
    }

    static func musicInContext(_ ctx: GenContext, _ rng: inout SeededRNG, scope: ContextScope = ContextScope()) -> ExerciseQuestion {
        let kind = scope.kinds[Int(ctx.seed % UInt64(scope.kinds.count))]
        let requestedClef: Clef? = kind == 6 ? .treble : nil
        let passage = ContextPassageBuilder.build(rng: &rng, clef: requestedClef, scope: scope, barCount: 4, requiredKind: kind)
        return buildContextQuestion(kind: kind, passage: passage, ctx: ctx, rng: &rng, scope: scope, isSharedExam: false)
    }

    /// Generates `count` (10) distinct Section 7 Mock Exam questions all anchored to one shared 8-bar score.
    static func musicInContextExamSet(grade: ExamGrade, seed: UInt64, count: Int = 10) -> [ExerciseQuestion] {
        var rng = SeededRNG(seed: seed &* 10_000 &+ 77)
        let scope = contextScope(for: grade)
        let passage = ContextPassageBuilder.build(rng: &rng, scope: scope, barCount: 8, allowRepertoire: false)
        let analysis = passage.analysis

        var pool = scope.kinds.filter { k in
            if k == 6 && passage.clef != .treble { return false }
            if k == 9 && analysis.repeatedRhythmPairs.isEmpty { return false }
            if k == 10 && analysis.restBars.isEmpty && analysis.tieBars.isEmpty { return false }
            if k == 15 && grade < .grade5 { return false }
            return true
        }
        if pool.isEmpty { pool = [0, 1, 4, 5, 8, 12] }
        pool.shuffle(using: &rng)

        // Prioritize one visual bar comparison (7.1) and core observation types in every mock paper.
        let priority = [11, 8, 14, 12, 4, 0, 10, 13, 2, 7, 3, 6, 15, 9, 1, 5]
        var orderedKinds: [Int] = []
        for k in priority where pool.contains(k) {
            if !orderedKinds.contains(k) { orderedKinds.append(k) }
        }
        for k in pool where !orderedKinds.contains(k) {
            orderedKinds.append(k)
        }

        var questions: [ExerciseQuestion] = []
        var usedPrompts: Set<String> = []
        var attempt = 0
        while questions.count < count && attempt < count * 3 {
            let kind = orderedKinds[attempt % orderedKinds.count]
            let qSeed = seed &* 1000 &+ UInt64(700 + attempt)
            let qCtx = GenContext(seed: qSeed, foundation: false, reason: nil)
            let candidate = buildContextQuestion(kind: kind, passage: passage, ctx: qCtx, rng: &rng, scope: scope, isSharedExam: true)
            let normalized = candidate.retagged(id: "mock_g\(grade.rawValue)_ctx_\(seed)_\(questions.count)", atomID: grade < .grade5 ? "g\(grade.rawValue):\(candidate.atomID)" : candidate.atomID)
            if !usedPrompts.contains(normalized.prompt) {
                usedPrompts.insert(normalized.prompt)
                questions.append(normalized)
            }
            attempt += 1
        }
        return questions
    }

    private static func buildContextQuestion(
        kind: Int,
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG,
        scope: ContextScope,
        isSharedExam: Bool
    ) -> ExerciseQuestion {
        let a = p.analysis
        let score = p.score
        let readingFeedback = { (answer: String, how: String) in
            QuestionFactory.Feedback(
                category: .clefMisread,
                explanation: "\(how) In the \(p.clef.title.lowercased()) clef, \(p.clef.anchorDescription). Check the key signature and any accidentals: the answer is \(answer).",
                socratic: "Check the clef and key signature before reading any notes.",
                chips: ["Check clef & key", "Read each note", "Walk me through it"]
            )
        }
        func make(
            _ atom: String,
            prompt: String,
            correct: String,
            distractors: [String],
            feedback: QuestionFactory.Feedback,
            staveOverride: StaveScore? = nil,
            correctStave: StaveScore? = nil,
            distractorStaves: [StaveScore]? = nil,
            interactionMode: QuestionInteractionMode = .multipleChoice,
            expectedPitchName: String? = nil
        ) -> ExerciseQuestion {
            QuestionFactory.make(
                id: "g5_context_\(ctx.seed)",
                section: .musicInContext,
                atomID: atom,
                prompt: prompt,
                stave: staveOverride ?? score,
                correct: correct,
                distractors: distractors,
                rng: &rng,
                feedback: feedback,
                reason: ctx.reason,
                correctStave: correctStave,
                distractorStaves: distractorStaves,
                interactionMode: interactionMode,
                expectedPitchName: expectedPitchName
            )
        }

        func fallbackKind() -> ExerciseQuestion {
            let safeKinds = [0, 1, 4, 5, 12]
            let next = safeKinds[Int(ctx.seed % UInt64(safeKinds.count))]
            if next == kind {
                return buildContextQuestion(kind: 0, passage: p, ctx: GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason), rng: &rng, scope: scope, isSharedExam: isSharedExam)
            }
            return buildContextQuestion(kind: next, passage: p, ctx: GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason), rng: &rng, scope: scope, isSharedExam: isSharedExam)
        }

        switch kind {
        case 0, 1:
            let highest = kind == 0
            let sorted = p.pitches.sorted()
            guard let target = highest ? sorted.last : sorted.first else { return fallbackKind() }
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
                return fallbackKind()
            }
            let n1 = pitches[pairIndex], n2 = pitches[pairIndex + 1]
            let (lo, hi) = n1 < n2 ? (n1, n2) : (n2, n1)
            let name = TheoryCalculator.intervalName(from: lo, to: hi)
            let number = hi.diatonicStep - lo.diatonicStep + 1
            let others = TheoryCalculator.qualities(forNumber: number).map { TheoryCalculator.intervalLabel(quality: $0, number: number) }
            let neighbourNumber = number >= 15 ? 14 : number + 1
            let neighbour = TheoryCalculator.intervalLabel(quality: TheoryCalculator.isPerfectFamily(neighbourNumber) ? "Perfect" : "Major", number: neighbourNumber)
            let ordinals = ["first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth"]
            return make(
                "context:interval:5",
                prompt: "Name the melodic interval between the \(ordinals[min(pairIndex, 6)]) and \(ordinals[min(pairIndex + 1, 7)]) notes of this passage.",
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
            let candidates = [key.relativePair, parallel, key.sharpFlatTwin, key.neighbour(by: 1), key.neighbour(by: -1)].compactMap { $0 }
            let inScope = candidates.filter { scope.keys.contains($0) } + scope.keys.filter { $0 != key }.shuffled(using: &rng)
            return make(
                "context:key:5",
                prompt: "This passage ends on the tonic. Which key is it in?",
                correct: key.displayName,
                distractors: (inScope + candidates).map(\.displayName),
                feedback: .init(
                    category: .keySignatureOmission,
                    explanation: "The key signature has \(key.accidentalSummary), so it's \(key.displayName) or its relative. It ends on \(key.tonicName), so it's \(key.displayName).\(leadingNote)",
                    socratic: "Which two keys share this key signature? Then look at the last note and any accidentals.",
                    chips: ["Read the key signature", "Check the final note", "Walk me through it"]
                )
            )

        case 5:
            let value = a.longestSoundingDuration
            let name = ContextPassageBuilder.durationName(value)
            let pool: [Double] = [0.25, 0.5, 0.75, 1, 1.5, 2, 3, 4]
            let wrong = pool.filter { abs($0 - value) > 0.01 }
                .sorted { (abs($0 - value), $0) < (abs($1 - value), $1) }
                .map { ContextPassageBuilder.durationName($0) }
            return make(
                "find_bar:longest:5",
                prompt: "What is the value of the longest note in this passage?",
                correct: name,
                distractors: wrong,
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "The longest note is a \(name.lowercased()).",
                    socratic: "Compare the noteheads, stems and dots. Which sounding note lasts the longest?",
                    chips: ["Open or filled head?", "Look for dots", "Walk me through it"]
                )
            )

        case 6:
            guard p.clef == .treble, let first = p.pitches.first else { return fallbackKind() }
            let instrument = rng.pick(scope.instruments)
            let concert = instrument.concertFromWritten(first)
            let wrongWay = instrument.writtenFromConcert(first)
            let others = TheoryCalculator.TransposingInstrument.allCases
                .filter { $0.writtenAboveConcert.semitones != instrument.writtenAboveConcert.semitones }
                .map { $0.concertFromWritten(first).pitchClassName }
            let overrideStave = isSharedExam ? score : StaveScore(
                clef: .treble,
                keySignature: p.key,
                timeSignature: p.metre.ts,
                notes: p.notes,
                instrumentProgram: instrument.audioProgram,
                tempoText: p.tempoText,
                dynamicMark: p.dynamicMark,
                systemBreakBar: p.systemBreakBar
            )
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
                staveOverride: overrideStave,
                interactionMode: .pitchProduction,
                expectedPitchName: concert.pitchClassName
            )

        case 7:
            let deck = CurriculumStore.shared.allTerms.filter { $0.category != "signs" && $0.grade <= scope.maxGrade }
            guard !deck.isEmpty else { return fallbackKind() }
            let term: DeckTerm
            if isSharedExam, let existing = p.tempoTerm {
                term = existing
            } else {
                let pool = deck.filter { $0.grade == scope.maxGrade }.nilIfEmpty ?? deck
                term = rng.pick(pool)
            }
            let staveForTerm = isSharedExam ? score : StaveScore(
                clef: p.clef,
                keySignature: p.key,
                timeSignature: p.metre.ts,
                notes: p.notes,
                tempoText: term.term,
                dynamicMark: p.dynamicMark,
                systemBreakBar: p.systemBreakBar
            )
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
                staveOverride: staveForTerm
            )

        case 8:
            let totalBars = a.bars.count
            var trueStatements: [String] = []
            for b in a.tonicTriadBars.sorted() { trueStatements.append("All notes in bar \(b) belong to the tonic triad") }
            for b in a.tieBars.sorted() { trueStatements.append("Bar \(b) contains two tied notes of the same pitch") }
            for b in a.restBars.sorted() { trueStatements.append("Bar \(b) contains a rest") }
            if a.hasFermataEnd { trueStatements.append("Bar \(totalBars) ends with a fermata on the tonic") }
            guard !trueStatements.isEmpty else { return fallbackKind() }

            var falseStatements: [String] = []
            for b in 1...totalBars where !a.restBars.contains(b) {
                falseStatements.append("Bar \(b) contains a rest")
                if falseStatements.count >= 2 { break }
            }
            for b in 1...totalBars where !a.tieBars.contains(b) {
                falseStatements.append("Bar \(b) contains a tied note")
                break
            }
            if !a.hasFermataEnd { falseStatements.append("Bar \(totalBars) ends with a fermata") }
            falseStatements.append("All \(totalBars) bars have identical rhythms")
            let answer = rng.pick(trueStatements)
            return make(
                "context:true_false:5",
                prompt: "Which statement is TRUE about this \(totalBars)-bar excerpt?",
                correct: answer,
                distractors: falseStatements,
                feedback: .init(
                    category: .clefMisread,
                    explanation: "Checking the score bar by bar confirms: \(answer.lowercased())." + (p.attribution.map { " (\($0).)" } ?? ""),
                    socratic: "Inspect each named bar directly on the score — look for rests, ties, chord tones, and the final bar.",
                    chips: ["Check bar numbers", "Look for ties & rests", "Walk me through it"]
                )
            )

        case 9:
            guard let pair = a.repeatedRhythmPairs.first else { return fallbackKind() }
            let barCount = a.bars.count
            let others = (1...barCount).filter { $0 != pair.0 && $0 != pair.1 }.map { "Bar \($0)" }.shuffled(using: &rng)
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
            let canTie = !a.tieBars.isEmpty
            let canRest = !a.restBars.isEmpty
            guard canTie || canRest else { return fallbackKind() }
            let askTie: Bool = (canTie && canRest) ? rng.chance(0.5) : canTie
            let targetSet = askTie ? a.tieBars : a.restBars
            let targetBar = targetSet.sorted().first!
            let distractors = (1...a.bars.count).filter { !targetSet.contains($0) }.map { "Bar \($0)" }.shuffled(using: &rng)
            guard distractors.count >= 3 else { return fallbackKind() }
            let feature = askTie ? "two tied notes" : "a rest"
            let prompt = askTie
                ? "In which bar of this excerpt do two tied notes appear?"
                : "In which bar of this excerpt does a rest appear?"
            return make(
                "context:bar_feature:5",
                prompt: prompt,
                correct: "Bar \(targetBar)",
                distractors: distractors,
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "You can see \(feature) printed in Bar \(targetBar)." + (p.attribution.map { " (\($0).)" } ?? ""),
                    socratic: "Scan each bar using the small italic bar numbers above the top line.",
                    chips: ["Follow bar numbers", "Scan left to right", "Walk me through it"]
                )
            )

        case 11:
            return barCompareQuestion(passage: p, ctx: ctx, rng: &rng, scope: scope) ?? fallbackKind()

        case 12:
            return countFeatureQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()

        case 13:
            return shortestOrTieQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()

        case 14:
            return scoreMarkingQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()

        case 15:
            return instrumentSuitabilityQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()

        default:
            return fallbackKind()
        }
    }

    // MARK: - New ABRSM Section 7 question builders (11–15)

    private static func barCompareQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG,
        scope: ContextScope
    ) -> ExerciseQuestion? {
        let a = p.analysis
        let candidates = a.bars.enumerated().compactMap { offset, barNotes -> (Int, [StaveNote])? in
            let sounding = barNotes.filter { !$0.isRest && !$0.pitches.isEmpty }
            guard sounding.count >= 2, sounding.count <= 4, !barNotes.contains(where: \.tiedToNext) else { return nil }
            return (offset + 1, barNotes)
        }
        guard let (barNumber, rawBar) = candidates.isEmpty ? nil : rng.pick(candidates) else { return nil }

        // Strip barlineBefore / dynamics / articulations for clean single-bar comparison.
        let cleanBar = rawBar.map { note in
            StaveNote(pitches: note.pitches, duration: note.duration, isRest: note.isRest, printedAccidental: note.printedAccidental)
        }
        let targetClef: Clef
        let targetNotes: [StaveNote]
        let taskPrompt: String
        let explanation: String

        func withinTwoLedger(_ notes: [StaveNote], clef: Clef) -> Bool {
            notes.flatMap(\.pitches).allSatisfy { (-4...12).contains(clef.staffPosition(for: $0)) }
        }

        if scope.maxGrade >= 4, let altClef = (scope.clefs + scope.rareClefs).first(where: { $0 != p.clef && withinTwoLedger(cleanBar, clef: $0) }) {
            targetClef = altClef
            targetNotes = cleanBar
            taskPrompt = "Which stave correctly rewrites Bar \(barNumber) at the same pitch in the \(altClef.title.lowercased()) clef?"
            explanation = "Check each notehead against the \(altClef.title.lowercased()) clef anchor (\(altClef.anchorDescription)) and match the exact rhythms from Bar \(barNumber)."
        } else if scope.maxGrade == 3 {
            let downOct = cleanBar.map { n in
                StaveNote(pitches: n.pitches.map { Pitch(letter: $0.letter, accidental: $0.accidental, octave: $0.octave - 1) }, duration: n.duration, isRest: n.isRest, printedAccidental: n.printedAccidental)
            }
            if withinTwoLedger(downOct, clef: p.clef) {
                targetClef = p.clef
                targetNotes = downOct
                taskPrompt = "Which stave correctly rewrites Bar \(barNumber) one octave lower?"
                explanation = "Every pitch in Bar \(barNumber) moves down exactly one octave, keeping the same letter names and rhythms."
            } else {
                targetClef = p.clef
                targetNotes = cleanBar
                taskPrompt = "Compare these staves with Bar \(barNumber). Which one is copied accurately?"
                explanation = "Match every notehead, accidental, and rhythm from left to right against Bar \(barNumber)."
            }
        } else {
            targetClef = p.clef
            targetNotes = cleanBar
            taskPrompt = "Compare these staves with Bar \(barNumber). Which one is copied accurately?"
            explanation = "Match every notehead, accidental, and rhythm from left to right against Bar \(barNumber)."
        }

        func shiftedNote(_ note: StaveNote, steps: Int) -> StaveNote {
            guard !note.isRest, let first = note.pitches.first else { return note }
            let targetStep = first.diatonicStep + steps
            let degree = (((targetStep - p.key.tonic.diatonicIndex) % 7) + 7) % 7 + 1
            let moved = Pitch.fromDiatonicStep(targetStep, accidental: p.key.accidental(ofDegree: degree))
            return StaveNote(pitches: [moved], duration: note.duration, isRest: false)
        }

        guard let firstSoundIdx = targetNotes.firstIndex(where: { !$0.isRest }),
              let secondSoundIdx = targetNotes.indices.first(where: { $0 != firstSoundIdx && !targetNotes[$0].isRest }) else {
            return nil
        }

        var d1 = targetNotes
        d1[firstSoundIdx] = shiftedNote(d1[firstSoundIdx], steps: 1)
        var d2 = targetNotes
        d2[secondSoundIdx] = shiftedNote(d2[secondSoundIdx], steps: -1)
        var d3 = targetNotes
        let mutatedDur: Double = d3[firstSoundIdx].duration >= 1.0 ? 0.5 : 1.0
        d3[firstSoundIdx] = StaveNote(pitches: d3[firstSoundIdx].pitches, duration: mutatedDur, isRest: false, printedAccidental: d3[firstSoundIdx].printedAccidental)

        let makeBarStave = { (notes: [StaveNote]) in
            StaveScore(clef: targetClef, keySignature: p.key, timeSignature: p.metre.ts, notes: notes)
        }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:bar_compare:5",
            prompt: taskPrompt,
            stave: p.score,
            correct: "Accurate rewrite of Bar \(barNumber)",
            distractors: [
                "First note shifted a step higher",
                "Second note shifted a step lower",
                "Altered rhythm in Bar \(barNumber)",
            ],
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: explanation,
                socratic: "Check the clef and first note, then scan note by note for pitch and rhythm differences.",
                chips: ["Check first note", "Compare note values", "Walk me through it"]
            ),
            reason: ctx.reason,
            correctStave: makeBarStave(targetNotes),
            distractorStaves: [makeBarStave(d1), makeBarStave(d2), makeBarStave(d3)]
        )
    }

    private static func countFeatureQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        let askPitch = rng.chance(0.5)
        if askPitch, let (pitchName, count) = a.pitchClassCounts.sorted(by: { $0.value > $1.value }).first(where: { $0.value >= 2 }) ?? a.pitchClassCounts.sorted(by: { $0.key < $1.key }).first {
            let candidates = [count - 1, count + 1, count + 2, count - 2, count + 3].filter { $0 >= 0 && $0 != count }.map { "\($0)" }
            return QuestionFactory.make(
                id: "g5_context_\(ctx.seed)",
                section: .musicInContext,
                atomID: "context:count_feature:5",
                prompt: "How many times does the note \(pitchName) (in any octave) appear in this passage?",
                stave: p.score,
                correct: "\(count)",
                distractors: candidates,
                rng: &rng,
                feedback: .init(
                    category: .clefMisread,
                    explanation: "Scanning every bar in the \(p.clef.title.lowercased()) clef with the key signature gives \(count) \(count == 1 ? "occurrence" : "occurrences") of \(pitchName).",
                    socratic: "Count bar by bar and remember to apply the key signature.",
                    chips: ["Scan bar by bar", "Apply the key signature", "Walk me through it"]
                ),
                reason: ctx.reason
            )
        }
        guard let (dur, count) = a.durationCounts.sorted(by: { ($0.value, -$0.key) > ($1.value, -$1.key) }).first else { return nil }
        let label = ContextPassageBuilder.pluralDurationName(dur)
        let candidates = [count - 1, count + 1, count + 2, count - 2, count + 3].filter { $0 >= 0 && $0 != count }.map { "\($0)" }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:count_feature:5",
            prompt: "How many \(label) (sounding notes, excluding rests) appear in this passage?",
            stave: p.score,
            correct: "\(count)",
            distractors: candidates,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "Counting each sounding \(ContextPassageBuilder.durationName(dur).lowercased()) across all \(a.bars.count) bars gives \(count).",
                socratic: "Ignore rests and tally each notehead matching that duration bar by bar.",
                chips: ["Exclude rests", "Tally bar by bar", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    private static func shortestOrTieQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        if p.metre.kind == "Simple", let tieBar = a.tieBars.sorted().first, let totalBeats = a.tiedPairDuration(inBar: tieBar) {
            func formatBeats(_ v: Double) -> String {
                if abs(v - 1.0) < 0.01 { return "1 beat" }
                if abs(v - 1.5) < 0.01 { return "1½ beats" }
                if abs(v - 2.5) < 0.01 { return "2½ beats" }
                if abs(v - 3.5) < 0.01 { return "3½ beats" }
                return "\(Int(v.rounded())) beats"
            }
            let correct = formatBeats(totalBeats)
            let distractors = [1.0, 1.5, 2.0, 2.5, 3.0, 4.0].filter { abs($0 - totalBeats) > 0.01 }.map(formatBeats)
            return QuestionFactory.make(
                id: "g5_context_\(ctx.seed)",
                section: .musicInContext,
                atomID: "context:shortest_or_tie:5",
                prompt: "How many crotchet beats do the tied notes in Bar \(tieBar) last altogether?",
                stave: p.score,
                correct: correct,
                distractors: distractors,
                rng: &rng,
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "A tie adds the two note values together: in Bar \(tieBar) they last \(correct).",
                    socratic: "Add the crotchet value of the first tied note to the second.",
                    chips: ["Add both note values", "Hold across the tie", "Walk me through it"]
                ),
                reason: ctx.reason
            )
        }
        let shortest = a.shortestSoundingDuration
        let name = ContextPassageBuilder.durationName(shortest)
        let pool: [Double] = [0.25, 0.5, 0.75, 1, 1.5, 2, 3, 4]
        let wrong = pool.filter { abs($0 - shortest) > 0.01 }
            .sorted { (abs($0 - shortest), $0) < (abs($1 - shortest), $1) }
            .map { ContextPassageBuilder.durationName($0) }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:shortest_or_tie:5",
            prompt: "What is the value of the shortest sounding note in this passage?",
            stave: p.score,
            correct: name,
            distractors: wrong,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "The shortest sounding note in the passage is a \(name.lowercased()).",
                socratic: "Look for the note with the most beams/flags and no dot.",
                chips: ["Check beams & flags", "Exclude rests", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    private static func scoreMarkingQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        let uniqueRanked = a.dynamicsByBar.compactMap { entry -> (Int, String, Int)? in
            guard let rank = ContextPassageBuilder.dynamicLadder[entry.mark] else { return nil }
            return (entry.bar, entry.mark, rank)
        }
        let distinctMarks = Set(uniqueRanked.map(\.1))
        if distinctMarks.count >= 2 {
            let askLoudest = rng.chance(0.5)
            let sorted = uniqueRanked.sorted { askLoudest ? $0.2 > $1.2 : $0.2 < $1.2 }
            let target = sorted[0]
            let tied = uniqueRanked.filter { $0.2 == target.2 }
            if tied.count == 1 {
                let distractors = (1...a.bars.count).filter { $0 != target.0 }.map { "Bar \($0)" }.shuffled(using: &rng)
                if distractors.count >= 3 {
                    return QuestionFactory.make(
                        id: "g5_context_\(ctx.seed)",
                        section: .musicInContext,
                        atomID: "context:score_marking:5",
                        prompt: "Which bar is marked to be played the \(askLoudest ? "loudest" : "quietest")?",
                        stave: p.score,
                        correct: "Bar \(target.0)",
                        distractors: distractors,
                        rng: &rng,
                        feedback: .init(
                            category: .termConfusion,
                            explanation: "Bar \(target.0) is marked \"\(target.1)\" (\(ContextPassageBuilder.dynamicDescription(target.1))), which is the \(askLoudest ? "loudest" : "quietest") dynamic marking in the excerpt.",
                            socratic: "Compare the italic dynamic letters printed underneath the stave (pp, p, mp, mf, f, ff).",
                            chips: ["Scan under the stave", "Order pp → ff", "Walk me through it"]
                        ),
                        reason: ctx.reason
                    )
                }
            }
        }
        guard let (barNo, art) = a.articulationsByBar.first else { return nil }
        let meaning: (StaveArticulation) -> String = {
            switch $0 {
            case .staccato: "Play short and detached"
            case .accent: "Play with strong emphasis"
            case .marcato: "Play strongly accented (marcato)"
            case .tenuto: "Hold for its full value"
            case .fermata: "Pause and hold longer than written"
            }
        }
        let others: [StaveArticulation] = [.staccato, .accent, .marcato, .tenuto, .fermata].filter { $0 != art }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:score_marking:5",
            prompt: "What does the articulation sign on the note in Bar \(barNo) tell the performer to do?",
            stave: p.score,
            correct: meaning(art),
            distractors: others.map(meaning),
            rng: &rng,
            feedback: .init(
                category: .termConfusion,
                explanation: "The \(art.rawValue) mark in Bar \(barNo) means: \(meaning(art).lowercased()).",
                socratic: "Look directly above or below the notehead in Bar \(barNo) — dot, wedge/arrow, line, or arch-and-dot?",
                chips: ["Dot = detached", "Arch + dot = pause", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    private static func instrumentSuitabilityQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        struct Profile {
            let name: String
            let clefs: Set<Clef>
            let minMIDI: Int
            let maxMIDI: Int
        }
        let profiles: [Profile] = [
            Profile(name: "Flute", clefs: [.treble], minMIDI: 60, maxMIDI: 96),
            Profile(name: "Violin", clefs: [.treble], minMIDI: 55, maxMIDI: 96),
            Profile(name: "Viola", clefs: [.alto], minMIDI: 48, maxMIDI: 84),
            Profile(name: "Cello", clefs: [.bass, .tenor], minMIDI: 36, maxMIDI: 72),
            Profile(name: "Bassoon", clefs: [.bass, .tenor], minMIDI: 34, maxMIDI: 70),
            Profile(name: "Double bass", clefs: [.bass], minMIDI: 28, maxMIDI: 60),
        ]
        let midis = p.pitches.map(\.midiNumber)
        guard let lo = midis.min(), let hi = midis.max() else { return nil }
        let matching = profiles.filter { $0.clefs.contains(p.clef) && lo >= $0.minMIDI && hi <= $0.maxMIDI }
        let nonMatching = profiles.filter { !$0.clefs.contains(p.clef) }
        guard let correct = matching.isEmpty ? nil : rng.pick(matching), nonMatching.count >= 3 else { return nil }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:instrument_range:5",
            prompt: "Based on the clef and pitch range, which instrument is best suited to play this excerpt?",
            stave: p.score,
            correct: correct.name,
            distractors: nonMatching.shuffled(using: &rng).map(\.name),
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: "This excerpt is written in the \(p.clef.title.lowercased()) clef, which matches the standard clef and range of the \(correct.name).",
                socratic: "Match the clef first: treble (violin/flute), alto (viola), tenor or bass (cello/bassoon).",
                chips: ["Check the clef", "Alto = viola", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }
}
