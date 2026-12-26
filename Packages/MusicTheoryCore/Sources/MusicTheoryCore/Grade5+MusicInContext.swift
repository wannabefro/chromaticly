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
            if k == 10 && analysis.restBars.isEmpty && analysis.tieBars.isEmpty && analysis.completeTonicTriadBars.isEmpty && analysis.ornamentsByBar.isEmpty { return false }
            if k == 15 && grade < .grade5 { return false }
            return true
        }
        if pool.isEmpty { pool = [0, 1, 4, 5, 8, 12] }
        pool.shuffle(using: &rng)

        // Prioritize a visual bar comparison plus a balanced cross-section of score-reading skills.
        let priority = [11, 8, 14, 12, 4, 3, 10, 13, 0, 7, 2, 15, 6, 9, 1, 5]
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
            let normalized = candidate.retagged(
                id: "mock_g\(grade.rawValue)_ctx_\(seed)_\(questions.count)",
                atomID: grade < .grade5 ? "g\(grade.rawValue):\(candidate.atomID)" : candidate.atomID
            )
            if !usedPrompts.contains(normalized.prompt) {
                usedPrompts.insert(normalized.prompt)
                questions.append(normalized)
            }
            attempt += 1
        }
        return questions
    }

    static func buildContextQuestion(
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
            let chosen = next == kind ? 0 : next
            return buildContextQuestion(
                kind: chosen,
                passage: p,
                ctx: GenContext(seed: ctx.seed &+ 1, foundation: ctx.foundation, reason: ctx.reason),
                rng: &rng,
                scope: scope,
                isSharedExam: isSharedExam
            )
        }

        switch kind {
        case 0, 1:
            let highest = kind == 0
            let sorted = p.pitches.sorted()
            guard let target = highest ? sorted.last : sorted.first else { return fallbackKind() }
            let misread = Pitch(
                letter: (p.clef == .treble ? Clef.bass : Clef.treble).pitch(atPosition: p.clef.staffPosition(for: target)).letter,
                accidental: target.accidental,
                octave: 0
            )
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
            let wrong = scope.metres.filter { $0.label != m.label }.map(\.label)
                + ["Simple duple", "Simple triple", "Simple quadruple"].filter { $0 != m.label }
            let preferred = [
                m.kind == "Simple" ? "Compound \(m.beats)" : "Simple \(m.beats)",
                m.kind == "Irregular" ? "Irregular \(m.beats == "quintuple" ? "septuple" : "quintuple")" : "Irregular quintuple",
            ]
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
            return contextIntervalQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()

        case 4:
            guard a.endsOnTonic else { return fallbackKind() }
            let key = p.key
            let parallel = KeySignature.allGrade5Keys.first { $0.mode != key.mode && $0.tonic == key.tonic && $0.tonicAccidental == key.tonicAccidental }
            let leadingNote = key.mode == .minor
                ? " The raised 7th (\(key.pitch(ofDegree: 7, tonicOctave: 4, raised: true).explicitName)) confirms the minor key."
                : ""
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
            return contextTermQuestion(passage: p, ctx: ctx, rng: &rng, scope: scope, isSharedExam: isSharedExam) ?? fallbackKind()
        case 8:
            return contextTrueFalseQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()
        case 9:
            return contextRhythmCompareQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()
        case 10:
            return contextBarFeatureQuestion(passage: p, ctx: ctx, rng: &rng) ?? fallbackKind()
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
}
