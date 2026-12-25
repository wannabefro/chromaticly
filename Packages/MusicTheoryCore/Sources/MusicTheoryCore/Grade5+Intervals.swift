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
        let explanation = "\(lower.displayName) up to \(upper.displayName) spans \(number) letter names and \(semitones) semitones, which makes a \(expected.lowercased()).\(keyNote)"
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
                        return "That's the simple version. The notes are more than an octave apart, so it's a compound interval. \(explanation)"
                    }
                    if opt.hasSuffix(" \(TheoryCalculator.ordinalLabel(number))") {
                        return "The number is right, but check the quality: \(semitones) semitones makes it \(expected.lowercased())."
                    }
                    return "Count the letter names again: \(lower.letter.rawValue) up to \(upper.letter.rawValue) spans \(number) letters, so it's \(number == 8 ? "an" : "a") \(TheoryCalculator.ordinalLabel(number)). \(explanation)"
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: number >= 9 ? "compound_intervals" : "interval_quality",
            foundation: ctx.foundation,
            reason: ctx.reason
        )
    }
}
