import Foundation

extension Grade5QuestionGenerator {
    /// Visual key-signature layout check testing canonical sharp/flat placement across clefs (especially Tenor clef).
    static func keySignatureLayout(_ ctx: GenContext, _ rng: inout SeededRNG, targetClef: Clef? = nil) -> ExerciseQuestion {
        let clef = targetClef ?? rng.pick([.tenor, .tenor, .alto, .treble, .bass])
        let count = rng.int(in: 3...6)
        let isSharp = rng.chance(0.55)
        let signedCount = isSharp ? count : -count
        guard let key = KeySignature.allGrade5MajorKeys.first(where: { $0.accidentalsCount == signedCount }) else {
            return keySignature(ctx, &rng)
        }

        // Canonical ABRSM positions mirror StaveLayout.keySignatureStaffPositions (up to 6 sharps/flats).
        let canonical: [Int] = switch (clef, isSharp) {
        case (.treble, true):  Array([8, 5, 9, 6, 3, 7].prefix(count))
        case (.treble, false): Array([4, 7, 3, 6, 2, 5].prefix(count))
        case (.bass, true):    Array([6, 3, 7, 4, 1, 5].prefix(count))
        case (.bass, false):   Array([2, 5, 1, 4, 0, 3].prefix(count))
        case (.alto, true):    Array([7, 4, 8, 5, 2, 6].prefix(count))
        case (.alto, false):   Array([3, 6, 2, 5, 1, 4].prefix(count))
        case (.tenor, true):   Array([2, 6, 3, 7, 4, 8].prefix(count))
        case (.tenor, false):  Array([5, 8, 4, 7, 3, 6].prefix(count))
        }

        let trapOctaveShift = canonical.enumerated().map { idx, p in
            idx == 0 ? (clef == .tenor && isSharp ? 9 : min(9, p + (p >= 6 ? -2 : 2))) : p
        }
        let trapWrongOrder: [Int] = {
            var swapped = canonical
            if swapped.count >= 2 { swapped.swapAt(0, 1) }
            return swapped
        }()
        let trapWrongEnd: [Int] = {
            var shifted = canonical
            shifted[shifted.count - 1] = min(9, max(0, shifted[shifted.count - 1] + (shifted[shifted.count - 1] > 5 ? -3 : 3)))
            return shifted
        }()

        let correctStave = StaveScore(clef: clef, keySignature: key, notes: [], customKeySignaturePositions: canonical)
        let wrongStaves = [
            StaveScore(clef: clef, keySignature: key, notes: [], customKeySignaturePositions: trapOctaveShift),
            StaveScore(clef: clef, keySignature: key, notes: [], customKeySignaturePositions: trapWrongOrder),
            StaveScore(clef: clef, keySignature: key, notes: [], customKeySignaturePositions: trapWrongEnd),
        ]
        let extra = clef == .tenor && isSharp ? " In the tenor clef, F♯ always starts low on the 2nd line (never the top)." : ""
        return QuestionFactory.make(
            id: "g5_keysig_layout_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "key_sig_layout:\(clef.rawValue)",
            prompt: "Which key signature for \(key.displayName) is engraved correctly in the \(clef.title.lowercased()) clef?",
            stave: nil,
            correct: "\(key.displayName) in \(clef.title.lowercased()) clef",
            distractors: ["Shifted opening octave", "Altered accidental order", "Altered final accidental"],
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "The correct order of \(isSharp ? "sharps is F–C–G–D–A–E–B" : "flats is B–E–A–D–G–C–F").\(extra)",
                socratic: "Check both the left-to-right order of accidentals and the octave where the very first accidental sits in the \(clef.title.lowercased()) clef.",
                chips: ["Check accidental order", "Check first accidental", "Walk me through it"]
            ),
            confusableGroupID: "key_signature_counts",
            reason: ctx.reason,
            correctStave: correctStave,
            distractorStaves: wrongStaves
        )
    }

    /// Deducing a key from a short melody written without a key signature (explicit accidentals).
    static func keyFromUnkeyedMelody(_ ctx: GenContext, _ rng: inout SeededRNG, target: KeySignature? = nil) -> ExerciseQuestion {
        let pool = KeySignature.allGrade5Keys.filter { abs($0.accidentalsCount) >= 1 && abs($0.accidentalsCount) <= 4 }
        let key = target ?? rng.pick(pool)
        let clef: Clef = rng.pick([.treble, .bass])
        let tonicStep = (clef.bottomLineDiatonicStep - 2...clef.bottomLineDiatonicStep + 4)
            .first { (($0 % 7) + 7) % 7 == key.tonic.diatonicIndex } ?? clef.bottomLineDiatonicStep
        let tonicOctave = Int(floor(Double(tonicStep) / 7.0))
        let degrees = key.mode == .minor ? [1, 3, 5, 6, 7, 1] : [1, 3, 4, 5, 7, 1]
        let notes: [StaveNote] = degrees.enumerated().map { idx, deg in
            let oct = (idx == degrees.count - 1) ? tonicOctave + 1 : tonicOctave
            let raised = key.mode == .minor && deg == 7
            let p = key.pitch(ofDegree: deg, tonicOctave: oct, raised: raised)
            return StaveNote(pitches: [p], duration: idx == degrees.count - 1 ? 2.0 : 1.0)
        }
        let parallel = KeySignature.allGrade5Keys.first { $0.mode != key.mode && $0.tonic == key.tonic && $0.tonicAccidental == key.tonicAccidental }
        let candidates = [key.relativePair, parallel, key.neighbour(by: 1), key.neighbour(by: -1)].compactMap { $0?.displayName }
            + KeySignature.allGrade5Keys.filter { $0.id != key.id }.shuffled(using: &rng).map(\.displayName)
        return QuestionFactory.make(
            id: "g5_key_deduce_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "key_deduce:\(key.id)",
            prompt: "This melody is written without a key signature. Which key is it in?",
            stave: StaveScore(clef: clef, keySignature: nil, timeSignature: nil, notes: notes),
            correct: key.displayName,
            distractors: candidates,
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "1. The printed accidentals give \(key.accidentalSummary). 2. Both \(key.displayName) and \(key.relativePair?.displayName ?? "its relative") share this signature. 3. Ending on \(key.tonicName)\(key.mode == .minor ? " with the raised 7th leading note" : "") confirms \(key.displayName).",
                socratic: "List every sharp or flat printed on the stave, then check the tonic and any raised 7th.",
                chips: ["Count the accidentals", "Check the final note", "Walk me through it"],
                perOption: { opt in
                    if opt == key.relativePair?.displayName {
                        return "\(opt) shares the same key signature (\(key.accidentalSummary)), but the melody centres on \(key.tonicName)\(key.mode == .minor ? " with its raised leading note" : ""), confirming \(key.displayName)."
                    }
                    if opt == parallel?.displayName {
                        return "\(opt) starts on the same tonic (\(key.tonicName)) but uses a different key signature."
                    }
                    return nil
                }
            ),
            confusableGroupID: "relative_major_minor",
            reason: ctx.reason
        )
    }

    /// 1-octave written scale on the stave with one note replaced by a '?' rest, answered via PitchNotePickerPad.
    static func writtenScaleCheck(_ ctx: GenContext, _ rng: inout SeededRNG, target: KeySignature? = nil) -> ExerciseQuestion {
        let minorPool = KeySignature.allGrade5MinorKeys.filter { abs($0.accidentalsCount) <= 4 }
        let key = target ?? rng.pick(minorPool)
        let isMelodic = rng.chance(0.5)
        let ascending = isMelodic ? rng.chance(0.5) : rng.chance(0.7)
        let clef: Clef = rng.pick([.treble, .bass, .alto])
        let tonicStep = (clef.bottomLineDiatonicStep - 2...clef.bottomLineDiatonicStep + 4)
            .first { (($0 % 7) + 7) % 7 == key.tonic.diatonicIndex } ?? clef.bottomLineDiatonicStep
        let baseOct = Int(floor(Double(tonicStep) / 7.0))
        let degreeSeq = ascending ? [1, 2, 3, 4, 5, 6, 7, 8] : [8, 7, 6, 5, 4, 3, 2, 1]
        let missingIdx = ascending ? (isMelodic ? rng.pick([5, 6]) : 6) : (isMelodic ? rng.pick([1, 2]) : 2)
        let raise6 = isMelodic && ascending
        let raise7 = !isMelodic || ascending

        var missingPitch = key.pitch(ofDegree: 1, tonicOctave: baseOct)
        let notes: [StaveNote] = degreeSeq.enumerated().map { idx, d in
            let norm = d == 8 ? 1 : d
            let oct = d == 8 ? baseOct + 1 : baseOct
            let raised = key.mode == .minor && ((norm == 6 && raise6) || (norm == 7 && raise7))
            let p = key.pitch(ofDegree: norm, tonicOctave: oct, raised: raised)
            if idx == missingIdx {
                missingPitch = p
                return StaveNote(pitches: [], duration: 1.0, isRest: true, annotation: "?")
            }
            return StaveNote(pitches: [p], duration: 1.0)
        }

        let scaleLabel = key.mode == .major
            ? "major"
            : (isMelodic ? "melodic minor" : "harmonic minor")
        let dirLabel = ascending ? "ascending" : "descending"
        let wrongAcc = missingPitch.accidental.lowered.map { Pitch(letter: missingPitch.letter, accidental: $0, octave: missingPitch.octave).pitchClassName }
        let distractors = [
            wrongAcc,
            missingPitch.letter.rawValue,
            TheoryCalculator.transpose(missingPitch, diatonicSteps: 1, semitones: 2).pitchClassName,
            TheoryCalculator.transpose(missingPitch, diatonicSteps: -1, semitones: -1).pitchClassName,
        ].compactMap { $0 }

        return QuestionFactory.make(
            id: "g5_scale_vis_\(ctx.seed)",
            section: .keysAndScales,
            atomID: "scale_visual:\(key.id)",
            prompt: "Which note belongs at ? in this \(key.tonicName) \(scaleLabel) scale (\(dirLabel))?",
            stave: StaveScore(clef: clef, keySignature: key, notes: notes),
            correct: missingPitch.pitchClassName,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .keySignatureOmission,
                explanation: "1. Check the key signature of \(key.displayName) (\(key.accidentalSummary)). 2. \(isMelodic ? (ascending ? "Melodic minor ascending raises both the 6th and 7th degrees." : "Melodic minor descending follows the key signature.") : "Harmonic minor raises the 7th degree in both directions.") 3. The missing note is \(missingPitch.pitchClassName).",
                socratic: "Remember the key signature of \(key.displayName), and check whether this scale form raises the 6th or 7th.",
                chips: ["Harmonic vs melodic", "Keep the letter name", "Walk me through it"],
                perOption: { opt in
                    if let wrongAcc, opt == wrongAcc {
                        return "\(opt) keeps the letter name but uses the wrong accidental for \(key.tonicName) \(scaleLabel) \(dirLabel). The missing note is \(missingPitch.pitchClassName)."
                    }
                    return nil
                }
            ),
            confusableGroupID: "harmonic_vs_melodic_minor",
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: missingPitch.pitchClassName
        )
    }
}
