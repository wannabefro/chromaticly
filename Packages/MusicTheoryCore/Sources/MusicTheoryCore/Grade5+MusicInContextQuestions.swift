import Foundation

// MARK: - Music in context question builders (kinds 3 and 7–10)

extension Grade5QuestionGenerator {
    static func contextIntervalQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        // Locate non-unison consecutive sounding notes within a single bar for an unambiguous reference.
        var candidates: [(bar: Int, firstNote: Int, secondNote: Int, lo: Pitch, hi: Pitch, scoreWeight: Int)] = []
        for (barOffset, barNotes) in p.analysis.bars.enumerated() {
            var soundingIndex = 0
            var previous: (idx: Int, pitch: Pitch)?
            for note in barNotes where !note.isRest {
                guard let pitch = note.pitches.first else { continue }
                soundingIndex += 1
                if let prev = previous, prev.pitch.diatonicStep != pitch.diatonicStep {
                    let (lo, hi) = prev.pitch < pitch ? (prev.pitch, pitch) : (pitch, prev.pitch)
                    let span = hi.diatonicStep - lo.diatonicStep + 1
                    let altered = (lo.accidental != .natural || hi.accidental != .natural) ? 2 : 0
                    let wide = span >= 4 ? 2 : (span >= 3 ? 1 : 0)
                    candidates.append((barOffset + 1, prev.idx, soundingIndex, lo, hi, altered + wide))
                }
                previous = (soundingIndex, pitch)
            }
        }
        guard !candidates.isEmpty else { return nil }
        let topWeight = candidates.map(\.scoreWeight).max() ?? 0
        let preferred = candidates.filter { $0.scoreWeight == topWeight }
        let chosen = rng.pick(preferred)
        let name = TheoryCalculator.intervalName(from: chosen.lo, to: chosen.hi)
        let number = chosen.hi.diatonicStep - chosen.lo.diatonicStep + 1
        let semitones = chosen.hi.midiNumber - chosen.lo.midiNumber
        let others = TheoryCalculator.qualities(forNumber: number).map { TheoryCalculator.intervalLabel(quality: $0, number: number) }
        let neighbourNumber = number >= 15 ? 14 : number + 1
        let neighbour = TheoryCalculator.intervalLabel(
            quality: TheoryCalculator.isPerfectFamily(neighbourNumber) ? "Perfect" : "Major",
            number: neighbourNumber
        )
        let ordinals = ["1st", "2nd", "3rd", "4th", "5th", "6th", "7th", "8th"]
        let o1 = ordinals.indices.contains(chosen.firstNote - 1) ? ordinals[chosen.firstNote - 1] : "\(chosen.firstNote)th"
        let o2 = ordinals.indices.contains(chosen.secondNote - 1) ? ordinals[chosen.secondNote - 1] : "\(chosen.secondNote)th"
        let prompt = "Name the melodic interval between the \(o1) and \(o2) notes in Bar \(chosen.bar)."
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:interval:5",
            prompt: prompt,
            stave: p.score,
            correct: name,
            distractors: others.shuffled(using: &rng) + [neighbour],
            rng: &rng,
            feedback: .init(
                category: .compoundIntervalArithmetic,
                explanation: "\(chosen.lo.displayName) to \(chosen.hi.displayName) spans \(number) letter names and \(semitones) \(semitones == 1 ? "semitone" : "semitones"): \(name.lowercased()). Remember to apply the key signature.",
                socratic: "Read both notes in Bar \(chosen.bar) (with the key signature), count letter names, then count semitones.",
                chips: ["Apply the key signature", "Count letters, then semitones", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    static func contextTermQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG,
        scope: ContextScope,
        isSharedExam: Bool
    ) -> ExerciseQuestion? {
        let deck = CurriculumStore.shared.allTerms.filter { $0.category != "signs" && $0.grade <= scope.maxGrade }
        guard !deck.isEmpty else { return nil }
        let term: DeckTerm
        if isSharedExam, let existing = p.tempoTerm {
            term = existing
        } else {
            let pool = deck.filter { $0.grade == scope.maxGrade }.nilIfEmpty ?? deck
            term = rng.pick(pool)
        }
        let staveForTerm = isSharedExam ? p.score : StaveScore(
            clef: p.clef,
            keySignature: p.key,
            timeSignature: p.metre.ts,
            notes: p.notes,
            tempoText: term.term,
            dynamicMark: p.dynamicMark,
            systemBreakBar: p.systemBreakBar
        )
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:dynamic_term:5",
            prompt: "This passage is marked \"\(term.term)\". What does that tell the performer?",
            stave: staveForTerm,
            correct: term.meaning,
            distractors: termDistractors(for: term, in: deck, rng: &rng, key: \.meaning),
            rng: &rng,
            feedback: .init(
                category: .termConfusion,
                explanation: "\"\(term.term)\"\(term.languageNote) means \"\(term.meaning)\".",
                socratic: "Does \"\(term.term)\" describe speed, volume, or character?",
                chips: ["Speed, volume or mood?", "Look for a root word", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    static func contextTrueFalseQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        let totalBars = a.bars.count
        var trueStatements: [String] = []
        for b in a.completeTonicTriadBars.sorted() {
            trueStatements.append("All three notes of the tonic triad appear in Bar \(b)")
        }
        for b in a.tieBars.sorted() {
            trueStatements.append("Bar \(b) contains two tied notes of the same pitch")
        }
        for b in a.restBars.sorted() {
            trueStatements.append("Bar \(b) contains a rest")
        }
        if let orn = a.ornamentsByBar.first {
            let label = ContextPassageBuilder.ornamentLabel(orn.ornament)
            trueStatements.append("Bar \(orn.bar) includes a \(label) ornament")
        }
        if p.key.mode == .minor, let leadBar = a.raisedLeadingNoteBars.sorted().first {
            trueStatements.append("Bar \(leadBar) includes the raised leading note")
        }
        if a.hasFermataEnd {
            trueStatements.append(a.endsOnTonic ? "Bar \(totalBars) ends with a fermata on the tonic" : "Bar \(totalBars) ends with a fermata")
        }
        let rankedDyns = a.dynamicsByBar.compactMap { entry -> (bar: Int, mark: String, rank: Int)? in
            ContextPassageBuilder.dynamicLadder[entry.mark].map { (entry.bar, entry.mark, $0) }
        }
        if Set(rankedDyns.map(\.mark)).count >= 2 {
            let sortedHigh = rankedDyns.sorted { $0.rank > $1.rank }
            if sortedHigh.count >= 2 && sortedHigh[0].rank > sortedHigh[1].rank {
                trueStatements.append("Bar \(sortedHigh[0].bar) is marked louder than Bar \(sortedHigh[1].bar)")
            }
        }
        guard !trueStatements.isEmpty else { return nil }

        var falseStatements: [String] = []
        for b in 1...totalBars where !a.restBars.contains(b) {
            falseStatements.append("Bar \(b) contains a rest")
            if falseStatements.count >= 2 { break }
        }
        for b in 1...totalBars where !a.tieBars.contains(b) {
            falseStatements.append("Bar \(b) contains two tied notes")
            break
        }
        if !a.hasFermataEnd {
            falseStatements.append("Bar \(totalBars) ends with a fermata")
        }
        let allSameRhythm = totalBars >= 2 && (2...totalBars).allSatisfy { a.barsShareRhythm(1, $0) }
        if !allSameRhythm {
            falseStatements.append("All \(totalBars) bars share the exact same rhythm")
        }
        if a.ornamentsByBar.isEmpty {
            falseStatements.append("Bar 1 includes a trill ornament")
        }
        guard falseStatements.count >= 3 else { return nil }

        let answer = rng.pick(trueStatements)
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:true_false:5",
            prompt: "Which statement is TRUE about this \(totalBars)-bar excerpt?",
            stave: p.score,
            correct: answer,
            distractors: falseStatements.shuffled(using: &rng),
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: "Checking the score bar by bar confirms: \(answer.lowercased())." + (p.attribution.map { " (\($0).)" } ?? ""),
                socratic: "Inspect each named bar directly on the score — check rests, ties, ornaments, dynamics, and the final bar.",
                chips: ["Check bar numbers", "Look for ties & rests", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    static func contextRhythmCompareQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        guard let pair = a.repeatedRhythmPairs.first else { return nil }
        let barCount = a.bars.count
        let others = (1...barCount)
            .filter { $0 != pair.0 && !a.barsShareRhythm(pair.0, $0) }
            .map { "Bar \($0)" }
            .shuffled(using: &rng)
        guard others.count >= 2 else { return nil }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:rhythm_compare:5",
            prompt: "Which bar has the exact same rhythm as Bar \(pair.0)?",
            stave: p.score,
            correct: "Bar \(pair.1)",
            distractors: others + ["None of them"],
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "Bars \(pair.0) and \(pair.1) share the exact same rhythmic pattern." + (p.attribution.map { " (\($0).)" } ?? ""),
                socratic: "Compare the note values and rests of each bar from left to right, ignoring pitch.",
                chips: ["Ignore the pitches", "Compare durations", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    static func contextBarFeatureQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        struct Feature {
            let targetBars: Set<Int>
            let prompt: String
            let description: String
        }
        var features: [Feature] = []
        if !a.tieBars.isEmpty && a.tieBars.count < a.bars.count - 2 {
            features.append(Feature(
                targetBars: a.tieBars,
                prompt: "In which bar of this excerpt do two tied notes appear?",
                description: "two tied notes"
            ))
        }
        if !a.restBars.isEmpty && a.restBars.count < a.bars.count - 2 {
            features.append(Feature(
                targetBars: a.restBars,
                prompt: "In which bar of this excerpt does a rest appear?",
                description: "a rest"
            ))
        }
        if !a.completeTonicTriadBars.isEmpty && a.completeTonicTriadBars.count < a.bars.count - 2 {
            features.append(Feature(
                targetBars: a.completeTonicTriadBars,
                prompt: "In which bar do all three notes of the tonic triad appear?",
                description: "all three notes of the tonic triad"
            ))
        }
        if !a.ornamentsByBar.isEmpty {
            let ornBarSet = Set(a.ornamentsByBar.map(\.bar))
            if ornBarSet.count < a.bars.count - 2 {
                let firstOrn = a.ornamentsByBar[0]
                let ornLabel = ContextPassageBuilder.ornamentLabel(firstOrn.ornament)
                features.append(Feature(
                    targetBars: ornBarSet,
                    prompt: "In which bar of this excerpt does an ornament (\(ornLabel)) appear?",
                    description: "a \(ornLabel)"
                ))
            }
        }
        guard !features.isEmpty else { return nil }
        let chosen = rng.pick(features)
        let targetBar = chosen.targetBars.sorted().first!
        let distractors = (1...a.bars.count)
            .filter { !chosen.targetBars.contains($0) }
            .map { "Bar \($0)" }
            .shuffled(using: &rng)
        guard distractors.count >= 3 else { return nil }
        return QuestionFactory.make(
            id: "g5_context_\(ctx.seed)",
            section: .musicInContext,
            atomID: "context:bar_feature:5",
            prompt: chosen.prompt,
            stave: p.score,
            correct: "Bar \(targetBar)",
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "You can see \(chosen.description) printed in Bar \(targetBar)." + (p.attribution.map { " (\($0).)" } ?? ""),
                socratic: "Scan each bar using the small italic bar numbers above the top line.",
                chips: ["Follow bar numbers", "Scan left to right", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }
}
