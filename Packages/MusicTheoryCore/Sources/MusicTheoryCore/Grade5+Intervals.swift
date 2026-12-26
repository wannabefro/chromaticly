import Foundation

// MARK: - Intervals (10 marks)

extension Grade5QuestionGenerator {
    static func interval(_ ctx: GenContext, _ rng: inout SeededRNG, number requested: Int? = nil, clefs: [Clef]? = nil, maxNumber: Int = 15) -> ExerciseQuestion {
        let clef: Clef = rng.pick(clefs ?? (ctx.foundation ? [.treble] : Clef.allCases))
        let useKeySig = !ctx.foundation && maxNumber >= 9 && rng.chance(0.4)
        let keySig: KeySignature? = useKeySig
            ? rng.pick(KeySignature.allGrade5Keys.filter { $0.accidentalsCount != 0 })
            : nil
        var lower = Pitch(letter: .c, octave: 4), upper = Pitch(letter: .e, octave: 4)
        var number = 3, quality = "Major"
        var found = false
        for _ in 0..<32 where !found {
            number = requested.map { min(15, max(2, $0)) }
                ?? (ctx.foundation || maxNumber <= 8 ? rng.int(in: 2...min(8, maxNumber)) : (rng.chance(0.55) ? rng.int(in: 9...maxNumber) : rng.int(in: 2...8)))
            let perfect = TheoryCalculator.isPerfectFamily(number)
            quality = ctx.foundation
                ? (perfect ? "Perfect" : rng.pick(["Major", "Minor"]))
                : (perfect
                    ? rng.pick(["Perfect", "Perfect", "Augmented", "Diminished"])
                    : rng.pick(["Major", "Major", "Minor", "Minor", "Augmented", "Diminished"]))
            let span = number - 1
            // Keep both notes within two ledger lines of the stave (one for foundation).
            let range = ctx.foundation ? (-2...(10 - span)) : (-4...(12 - span))
            guard range.lowerBound <= range.upperBound else { continue }
            let lowPos = rng.int(in: range)
            let natural = clef.pitch(atPosition: lowPos)
            var acc: Accidental = if let keySig {
                keySig.accidental(for: natural.letter)
            } else {
                ctx.foundation ? .natural : (rng.chance(0.6) ? .natural : rng.pick([.sharp, .flat]))
            }
            if keySig == nil && ((acc == .sharp && [.e, .b].contains(natural.letter)) || (acc == .flat && [.f, .c].contains(natural.letter))) { acc = .natural }
            let candidateLower = Pitch(letter: natural.letter, accidental: acc, octave: natural.octave)
            guard let semis = TheoryCalculator.semitones(quality: quality, number: number),
                  let candidateUpper = Pitch.spelled(midi: candidateLower.midiNumber + semis, onDiatonicStep: candidateLower.diatonicStep + span, allowDouble: false),
                  semis > 0,
                  TheoryCalculator.intervalName(from: candidateLower, to: candidateUpper) == TheoryCalculator.intervalLabel(quality: quality, number: number)
            else { continue }
            lower = candidateLower
            upper = candidateUpper
            found = true
        }
        if !found { (lower, upper, number, quality) = (Pitch(letter: .c, octave: 4), Pitch(letter: .e, octave: 4), 3, "Major") }

        let activeKeySig = found ? keySig : nil
        let expected = TheoryCalculator.intervalLabel(quality: quality, number: number)
        let sameNumber = TheoryCalculator.qualities(forNumber: number).filter { $0 != quality }
            .map { TheoryCalculator.intervalLabel(quality: $0, number: number) }
            .shuffled(using: &rng)
        let simpleEquivalent = number >= 9 ? TheoryCalculator.intervalLabel(quality: quality, number: number - 7) : nil
        let neighbourNumber = number == 2 ? 3 : (number >= min(15, maxNumber) ? number - 1 : (rng.chance(0.5) ? number + 1 : number - 1))
        let neighbourQuality = TheoryCalculator.isPerfectFamily(neighbourNumber) ? "Perfect" : rng.pick(["Major", "Minor"])
        let neighbour = TheoryCalculator.intervalLabel(quality: neighbourQuality, number: neighbourNumber)
        let distractors = [simpleEquivalent].compactMap { $0 } + Array(sameNumber.prefix(2)) + [neighbour] + sameNumber.dropFirst(2)

        let semitones = upper.midiNumber - lower.midiNumber
        let melodic = !ctx.foundation && rng.chance(0.3)
        let keyNote = activeKeySig.map { " Remember the key signature of \($0.displayName)." } ?? ""
        let explanation = "1. Read both notes in the \(clef.title.lowercased()) clef: \(lower.displayName) and \(upper.displayName). 2. Count letter names (including both): \(number)\(number >= 9 ? " (compound \(TheoryCalculator.intervalLabel(quality: quality, number: number - 7).lowercased()))" : ""). 3. Count semitones: \(semitones), giving \(indefiniteArticle(for: expected)) \(expected.lowercased()).\(keyNote)"
        let notes = melodic
            ? [StaveNote(pitches: [lower], duration: 2.0), StaveNote(pitches: [upper], duration: 2.0)]
            : [StaveNote(pitches: [lower, upper], duration: 4.0)]
        return QuestionFactory.make(
            id: "g5_interval_\(ctx.seed)",
            section: .intervals,
            atomID: number >= 9 ? "interval_compound:\(number)" : "interval_simple:\(number)",
            prompt: "Name this \(melodic ? "melodic" : "harmonic") interval in the \(clef.title.lowercased()) clef.",
            stave: StaveScore(clef: clef, keySignature: activeKeySig, notes: notes),
            correct: expected,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .compoundIntervalArithmetic,
                explanation: explanation,
                socratic: activeKeySig != nil
                    ? "Check the key signature first, then count letter names and semitones."
                    : "Read both notes in this clef first. Count the letter names for the number, then count semitones for the quality.",
                chips: activeKeySig != nil
                    ? ["Check the key signature", "Count letter names", "Walk me through it"]
                    : ["Count letter names", "Count semitones", "Walk me through it"],
                perOption: { opt in
                    if opt == simpleEquivalent {
                        return "That's the simple version (within one octave). These notes span more than an octave, so it's \(indefiniteArticle(for: expected)) \(expected.lowercased())."
                    }
                    if opt.hasSuffix(" \(TheoryCalculator.ordinalLabel(number))") {
                        return "Right number (\(TheoryCalculator.ordinalLabel(number))), wrong quality: \(semitones) semitones makes it \(expected.lowercased())."
                    }
                    return "Count letter names again: \(lower.letter.rawValue) up to \(upper.letter.rawValue) spans \(number) letters (\(number == 8 ? "an" : "a") \(TheoryCalculator.ordinalLabel(number))). \(explanation)"
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: number >= 9 ? "compound_intervals" : "interval_quality",
            foundation: ctx.foundation,
            reason: ctx.reason
        )
    }

    /// Interval writing/construction: given one note on the stave, produce the note a specified interval above or below.
    static func intervalConstruction(_ ctx: GenContext, _ rng: inout SeededRNG, number requested: Int? = nil) -> ExerciseQuestion {
        let clef: Clef = rng.pick(Clef.allCases)
        let above = rng.chance(0.55)
        let useKeySig = rng.chance(0.3)
        let keySig: KeySignature? = useKeySig
            ? rng.pick(KeySignature.allGrade5Keys.filter { $0.accidentalsCount != 0 && abs($0.accidentalsCount) <= 4 })
            : nil
        var given = Pitch(letter: .c, octave: 4)
        var target = Pitch(letter: .g, octave: 4)
        var number = requested ?? 5
        var quality = "Perfect"
        var found = false

        for _ in 0..<32 where !found {
            number = requested.map { min(15, max(2, $0)) } ?? rng.pick([2, 3, 4, 5, 6, 7, 9, 10, 11, 12, 13, 14, 15])
            let perfect = TheoryCalculator.isPerfectFamily(number)
            quality = perfect
                ? rng.pick(["Perfect", "Perfect", "Augmented", "Diminished"])
                : rng.pick(["Major", "Major", "Minor", "Minor", "Augmented", "Diminished"])
            let span = number - 1
            let pos = rng.int(in: -1...9)
            let natural = clef.pitch(atPosition: pos)
            let acc: Accidental = if let keySig {
                keySig.accidental(for: natural.letter)
            } else {
                rng.chance(0.65) ? .natural : rng.pick([.sharp, .flat])
            }
            let candGiven = Pitch(letter: natural.letter, accidental: acc, octave: natural.octave)
            guard let semis = TheoryCalculator.semitones(quality: quality, number: number), semis > 0 else { continue }
            let targetStep = candGiven.diatonicStep + (above ? span : -span)
            let targetMidi = candGiven.midiNumber + (above ? semis : -semis)
            guard let candTarget = Pitch.spelled(midi: targetMidi, onDiatonicStep: targetStep, allowDouble: false) else { continue }
            given = candGiven
            target = candTarget
            found = true
        }
        if !found {
            given = Pitch(letter: .c, octave: 4)
            target = Pitch(letter: .g, octave: 4)
            number = 5
            quality = "Perfect"
        }

        let activeKeySig = found ? keySig : nil
        let label = TheoryCalculator.intervalLabel(quality: quality, number: number).lowercased()
        let dirWord = above ? "above" : "below"
        let enharmonic = [1, -1].compactMap { Pitch.spelled(midi: target.midiNumber, onDiatonicStep: target.diatonicStep + $0, allowDouble: false)?.pitchClassName }
        let wrongAcc = [Accidental.natural, .sharp, .flat].filter { $0 != target.accidental }.map { Pitch(letter: target.letter, accidental: $0, octave: target.octave).pitchClassName }
        let neighbours = [1, -1, 2].map {
            Pitch(letter: NoteLetter.from(diatonicIndex: target.letter.diatonicIndex + $0), accidental: target.accidental, octave: target.octave).pitchClassName
        }
        let keyNote = activeKeySig.map { " Remember the key signature of \($0.displayName) applies to \(given.pitchClassName)." } ?? ""
        let explanation = "1. Read \(given.displayName) in the \(clef.title.lowercased()) clef.\(keyNote) 2. Count \(number) letter names \(dirWord) to lock in the letter \(target.letter.rawValue). 3. Adjust with an accidental to match the semitones for a \(label): \(target.pitchClassName)."
        return QuestionFactory.make(
            id: "g5_interval_write_\(ctx.seed)",
            section: .intervals,
            atomID: "interval_write:\(number)",
            prompt: "Which note lies \(indefiniteArticle(for: label)) \(label) \(dirWord) this note in the \(clef.title.lowercased()) clef?",
            stave: StaveScore(clef: clef, keySignature: activeKeySig, notes: [StaveNote(pitches: [given], duration: 4.0, printedAccidental: activeKeySig == nil && given.accidental != .natural ? given.accidental : nil)]),
            correct: target.pitchClassName,
            distractors: enharmonic + wrongAcc + neighbours,
            rng: &rng,
            feedback: .init(
                category: .compoundIntervalArithmetic,
                explanation: explanation,
                socratic: "First count \(number) letter names \(dirWord) from the given note to lock in the letter, then check the semitones.",
                chips: ["Lock the letter name", "Count semitones", "Walk me through it"],
                perOption: { opt in
                    if enharmonic.contains(opt) {
                        return "\(opt) sounds the same as \(target.pitchClassName), but spells the wrong letter count for a \(label). The letter must be \(target.letter.rawValue)."
                    }
                    if wrongAcc.contains(opt) {
                        return "\(opt) uses the right letter (\(target.letter.rawValue)), but the wrong accidental for a \(label). Check the semitones: \(target.pitchClassName)."
                    }
                    return nil
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: number >= 9 ? "compound_intervals" : "interval_quality",
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: target.pitchClassName
        )
    }
}
