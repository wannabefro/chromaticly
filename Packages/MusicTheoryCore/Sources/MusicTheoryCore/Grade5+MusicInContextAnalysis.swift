import Foundation

// MARK: - Music in context analysis builders (kinds 11–15)

extension Grade5QuestionGenerator {
    static func barCompareQuestion(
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

        let cleanBar = rawBar.map { note in
            StaveNote(pitches: note.pitches, duration: note.duration, isRest: note.isRest, printedAccidental: note.printedAccidental)
        }
        func withinTwoLedger(_ notes: [StaveNote], clef: Clef) -> Bool {
            notes.flatMap(\.pitches).allSatisfy { (-4...12).contains(clef.staffPosition(for: $0)) }
        }

        let targetClef: Clef
        let targetNotes: [StaveNote]
        let taskPrompt: String
        let explanation: String
        if scope.maxGrade >= 4, let altClef = (scope.clefs + scope.rareClefs).first(where: { $0 != p.clef && withinTwoLedger(cleanBar, clef: $0) }) {
            targetClef = altClef
            targetNotes = cleanBar
            taskPrompt = "Which stave correctly rewrites Bar \(barNumber) at the same pitch in the \(altClef.title.lowercased()) clef?"
            explanation = "Check each notehead against the \(altClef.title.lowercased()) clef anchor (\(altClef.anchorDescription)) and match the exact rhythms from Bar \(barNumber)."
        } else if scope.maxGrade == 3 {
            let downOct = cleanBar.map { n in
                StaveNote(
                    pitches: n.pitches.map { Pitch(letter: $0.letter, accidental: $0.accidental, octave: $0.octave - 1) },
                    duration: n.duration,
                    isRest: n.isRest,
                    printedAccidental: n.printedAccidental
                )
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
            correct: "Version matching Bar \(barNumber)",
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

    static func countFeatureQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        if rng.chance(0.5),
           let (pitchName, count) = a.pitchClassCounts.sorted(by: { $0.value > $1.value }).first(where: { $0.value >= 2 })
               ?? a.pitchClassCounts.sorted(by: { $0.key < $1.key }).first
        {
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

    static func shortestOrTieQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        if let tieBar = a.tieBars.sorted().first, let crotchetUnits = a.tiedPairDuration(inBar: tieBar) {
            let isCompoundEighth = p.metre.kind == "Compound" && p.metre.ts.denominator == 8
            let displayUnits = isCompoundEighth ? crotchetUnits * 2.0 : crotchetUnits
            let unitName = isCompoundEighth ? "quaver" : "crotchet"
            func formatBeats(_ v: Double) -> String {
                if abs(v - 1.0) < 0.01 { return "1 beat" }
                if abs(v - 1.5) < 0.01 { return "1½ beats" }
                if abs(v - 2.5) < 0.01 { return "2½ beats" }
                if abs(v - 3.5) < 0.01 { return "3½ beats" }
                return "\(Int(v.rounded())) beats"
            }
            let correct = formatBeats(displayUnits)
            let pool: [Double] = isCompoundEighth ? [2, 3, 4, 5, 6, 8] : [1, 1.5, 2, 2.5, 3, 4]
            let distractors = pool.filter { abs($0 - displayUnits) > 0.01 }.map(formatBeats)
            return QuestionFactory.make(
                id: "g5_context_\(ctx.seed)",
                section: .musicInContext,
                atomID: "context:shortest_or_tie:5",
                prompt: "How many \(unitName) beats do the tied notes in Bar \(tieBar) last altogether?",
                stave: p.score,
                correct: correct,
                distractors: distractors,
                rng: &rng,
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: "A tie adds the two note values together: in Bar \(tieBar) they last \(correct) (in \(unitName)s).",
                    socratic: "Add the \(unitName) value of the first tied note to the second.",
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

    static func scoreMarkingQuestion(
        passage p: ContextPassage,
        ctx: GenContext,
        rng: inout SeededRNG
    ) -> ExerciseQuestion? {
        let a = p.analysis
        if let orn = a.ornamentsByBar.first, rng.chance(0.45) {
            let label = ContextPassageBuilder.ornamentLabel(orn.ornament)
            let correct = label.prefix(1).uppercased() + label.dropFirst()
            let others: [StaveOrnament] = [.trill, .turn, .upperMordent, .lowerMordent, .acciaccatura, .appoggiatura]
                .filter { $0 != orn.ornament }
            return QuestionFactory.make(
                id: "g5_context_\(ctx.seed)",
                section: .musicInContext,
                atomID: "context:score_marking:5",
                prompt: "Which ornament is written in Bar \(orn.bar) of this excerpt?",
                stave: p.score,
                correct: correct,
                distractors: others.shuffled(using: &rng).map {
                    let l = ContextPassageBuilder.ornamentLabel($0)
                    return l.prefix(1).uppercased() + l.dropFirst()
                },
                rng: &rng,
                feedback: .init(
                    category: .termConfusion,
                    explanation: "The ornament printed in Bar \(orn.bar) is a \(label).",
                    socratic: "Look at the small symbol above or before the note in Bar \(orn.bar): tr, wavy line, vertical slash, or small grace note?",
                    chips: ["Check the ornament shape", "Wavy line vs turn", "Walk me through it"]
                ),
                reason: ctx.reason
            )
        }
        let uniqueRanked = a.dynamicsByBar.compactMap { entry -> (Int, String, Int)? in
            guard let rank = ContextPassageBuilder.dynamicLadder[entry.mark] else { return nil }
            return (entry.bar, entry.mark, rank)
        }
        if Set(uniqueRanked.map(\.1)).count >= 2 {
            let askLoudest = rng.chance(0.5)
            let sorted = uniqueRanked.sorted { askLoudest ? $0.2 > $1.2 : $0.2 < $1.2 }
            let target = sorted[0]
            if uniqueRanked.filter({ $0.2 == target.2 }).count == 1 {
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

    static func instrumentSuitabilityQuestion(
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
        // Concert-pitch orchestral instruments only, keeping clef and range comparison unambiguous.
        let profiles: [Profile] = [
            Profile(name: "Flute", clefs: [.treble], minMIDI: 60, maxMIDI: 96),
            Profile(name: "Oboe", clefs: [.treble], minMIDI: 58, maxMIDI: 91),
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
                socratic: "Match the clef first: treble (flute/oboe/violin), alto (viola), tenor or bass (cello/bassoon).",
                chips: ["Check the clef", "Alto = viola", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }
}
