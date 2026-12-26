import Foundation

extension Grade5QuestionGenerator {
    /// Multi-note melody transposition with key signature by Major 2nd, Minor 3rd, or Perfect 5th (up or down).
    static func melodyTransposition(_ ctx: GenContext, _ rng: inout SeededRNG, intervalTag: String? = nil) -> ExerciseQuestion {
        struct ShiftSpec {
            let tag: String
            let label: String
            let steps: Int
            let semis: Int
            let fifthsDelta: Int
        }
        let specs: [ShiftSpec] = [
            ShiftSpec(tag: "M2", label: "major 2nd", steps: 1, semis: 2, fifthsDelta: 2),
            ShiftSpec(tag: "m3", label: "minor 3rd", steps: 2, semis: 3, fifthsDelta: -3),
            ShiftSpec(tag: "P5", label: "perfect 5th", steps: 4, semis: 7, fifthsDelta: 1),
        ]
        let spec = specs.first { $0.tag == intervalTag } ?? rng.pick(specs)
        let up = rng.chance(0.5)
        let dirSign = up ? 1 : -1

        // Pick a source major key so the transposed key stays within 6♯/6♭.
        let validKeys = KeySignature.allGrade5MajorKeys.filter {
            let shifted = $0.accidentalsCount + dirSign * spec.fifthsDelta
            return abs(shifted) <= 6
        }
        let sourceKey = rng.pick(validKeys)
        guard let targetKey = KeySignature.allGrade5MajorKeys.first(where: { $0.accidentalsCount == sourceKey.accidentalsCount + dirSign * spec.fifthsDelta }) else {
            return transposingInstrument(ctx, &rng)
        }
        let wrongKey = KeySignature.allGrade5MajorKeys.first { $0.accidentalsCount == sourceKey.accidentalsCount - dirSign * spec.fifthsDelta } ?? sourceKey

        let clef: Clef = rng.pick([.treble, .bass, .alto, .tenor])
        let baseOctave = switch clef {
        case .bass: [.g, .a, .b].contains(sourceKey.tonic) ? 2 : 3
        case .alto, .tenor: 3
        case .treble: 4
        }
        let contours = [[1, 3, 5, 4], [1, 2, 3, 5], [5, 4, 3, 2], [3, 5, 4, 2], [1, 5, 3, 2]]
        let degrees = rng.pick(contours)
        let sourceNotes: [StaveNote] = degrees.map { d in
            let p = sourceKey.pitch(ofDegree: d, tonicOctave: baseOctave)
            return StaveNote(pitches: [p], duration: 1.0)
        }
        let transposedPitches = sourceNotes.compactMap { $0.pitches.first }.map {
            TheoryCalculator.transpose($0, diatonicSteps: dirSign * spec.steps, semitones: dirSign * spec.semis)
        }
        let wrongDirPitches = sourceNotes.compactMap { $0.pitches.first }.map {
            TheoryCalculator.transpose($0, diatonicSteps: -dirSign * spec.steps, semitones: -dirSign * spec.semis)
        }
        let wrongNoteIdx = rng.int(in: 1...3)
        let wrongStepPitches = transposedPitches.enumerated().map { idx, p in
            guard idx == wrongNoteIdx else { return p }
            let shifted = TheoryCalculator.transpose(p, diatonicSteps: 1, semitones: 2)
            return abs(shifted.accidental.rawValue) <= 1 ? shifted : TheoryCalculator.transpose(p, diatonicSteps: -1, semitones: -2)
        }

        let sourceStave = StaveScore(clef: clef, keySignature: sourceKey, timeSignature: TimeSignature(4, 4), notes: sourceNotes)
        let correctStave = StaveScore(clef: clef, keySignature: targetKey, timeSignature: TimeSignature(4, 4), notes: transposedPitches.map { StaveNote(pitches: [$0], duration: 1.0) })
        let wrongKeyStave = StaveScore(clef: clef, keySignature: wrongKey, timeSignature: TimeSignature(4, 4), notes: transposedPitches.map { StaveNote(pitches: [$0], duration: 1.0) })
        let wrongDirStave = StaveScore(clef: clef, keySignature: wrongKey, timeSignature: TimeSignature(4, 4), notes: wrongDirPitches.map { StaveNote(pitches: [$0], duration: 1.0) })
        let wrongNoteStave = StaveScore(clef: clef, keySignature: targetKey, timeSignature: TimeSignature(4, 4), notes: wrongStepPitches.map { StaveNote(pitches: [$0], duration: 1.0) })

        let dirWord = up ? "up" : "down"
        let firstFrom = sourceNotes[0].pitches[0].displayName
        let firstTo = transposedPitches[0].displayName
        let ordinals = [1: "second", 2: "third", 3: "fourth"]
        let wrongNoteLabel = "Altered \(ordinals[wrongNoteIdx] ?? "third") note"
        let wrongKeyLabel = "\(wrongKey.displayName) key signature"
        return QuestionFactory.make(
            id: "g5_trans_mel_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "transpose_melody:\(spec.tag)",
            prompt: "This melody is in \(sourceKey.displayName) (\(clef.title.lowercased()) clef). Which stave transposes it \(dirWord) a \(spec.label)?",
            stave: sourceStave,
            correct: "\(targetKey.displayName), starting on \(firstTo)",
            distractors: [
                wrongKeyLabel,
                "Opposite direction transposition",
                wrongNoteLabel,
            ],
            rng: &rng,
            feedback: .init(
                category: .transpositionDirection,
                explanation: "1. Move \(sourceKey.displayName) \(dirWord) a \(spec.label) to find the new key signature: \(targetKey.displayName) (\(targetKey.accidentalSummary)). 2. Transpose the starting note \(firstFrom) \(dirWord) a \(spec.label) to \(firstTo). 3. Check every remaining interval matches.",
                socratic: "First find the new key signature by moving \(sourceKey.displayName) \(dirWord) a \(spec.label), then check the starting note.",
                chips: ["New key signature?", "Move the first note", "Walk me through it"],
                perOption: { opt in
                    if opt == wrongKeyLabel { return "The note pitches moved \(dirWord), but the key signature belongs to \(wrongKey.displayName) (the opposite direction). Use \(targetKey.displayName)." }
                    if opt == "Opposite direction transposition" { return "That moves the entire melody the opposite way. Moving \(dirWord) a \(spec.label) gives \(targetKey.displayName), starting on \(firstTo)." }
                    if opt == wrongNoteLabel { return "The key signature and opening match, but the \(ordinals[wrongNoteIdx] ?? "third") note moves by the wrong interval." }
                    return nil
                }
            ),
            confusableGroupID: "transposing_instruments_bb_a_f",
            reason: ctx.reason,
            correctStave: correctStave,
            distractorStaves: [wrongKeyStave, wrongDirStave, wrongNoteStave]
        )
    }

    /// Dual-stave pitch comparison across two different clefs (Passages A and B).
    static func pitchComparison(_ ctx: GenContext, _ rng: inout SeededRNG, pairTag: String? = nil) -> ExerciseQuestion {
        let pairs: [(Clef, Clef, String)] = [
            (.treble, .alto, "treble_alto"),
            (.treble, .tenor, "treble_tenor"),
            (.alto, .tenor, "alto_tenor"),
            (.tenor, .bass, "tenor_bass"),
            (.treble, .bass, "treble_bass"),
        ]
        let chosen = pairs.first { $0.2 == pairTag } ?? rng.pick(pairs)
        let (clefA, clefB, tag) = chosen

        // Varied motifs around Middle C so both clefs stay cleanly readable.
        let motifs: [[Pitch]] = [
            [Pitch(letter: .c, octave: 4), Pitch(letter: .e, octave: 4), Pitch(letter: .d, octave: 4)],
            [Pitch(letter: .d, octave: 4), Pitch(letter: .c, octave: 4), Pitch(letter: .b, octave: 3)],
            [Pitch(letter: .c, octave: 4), Pitch(letter: .d, octave: 4), Pitch(letter: .e, octave: 4)],
            [Pitch(letter: .a, octave: 3), Pitch(letter: .c, octave: 4), Pitch(letter: .b, octave: 3)],
            [Pitch(letter: .e, octave: 4), Pitch(letter: .d, octave: 4), Pitch(letter: .c, octave: 4)],
            [Pitch(letter: .g, octave: 3), Pitch(letter: .b, octave: 3), Pitch(letter: .c, octave: 4)],
        ]
        let motifA = rng.pick(motifs)
        let shiftOctave = rng.pick([0, 1, -1])
        let motifB: [Pitch] = motifA.map { Pitch(letter: $0.letter, accidental: $0.accidental, octave: $0.octave + shiftOctave) }
        // Keep motif B within readable range of clefB; otherwise fallback to unison (shift 0).
        let validB = motifB.allSatisfy { (-4...12).contains(clefB.staffPosition(for: $0)) }
        let finalShift = validB ? shiftOctave : 0
        let finalMotifB = finalShift == 0 ? motifA : motifB

        let correct: String = switch finalShift {
        case 1: "One octave higher"
        case -1: "One octave lower"
        default: "At the same pitch"
        }
        let misreadOption = (clefA == .alto && clefB == .tenor) || (clefA == .tenor && clefB == .alto)
            ? "A 3rd higher"
            : "Two octaves lower"
        let allOptions = ["At the same pitch", "One octave higher", "One octave lower", misreadOption]
        let score = StaveScore(
            clef: clefA,
            notes: motifA.map { StaveNote(pitches: [$0], duration: 1.0) },
            secondaryClef: clefB,
            secondaryNotes: finalMotifB.map { StaveNote(pitches: [$0], duration: 1.0) },
            grandStaffBrace: false
        )
        return QuestionFactory.make(
            id: "g5_pitch_cmp_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "pitch_compare:\(tag)",
            prompt: "How does Passage B (\(clefB.title.lowercased()) clef) compare in pitch to Passage A (\(clefA.title.lowercased()) clef)?",
            stave: score,
            correct: correct,
            distractors: allOptions.filter { $0 != correct },
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: "1. Read Passage A's first note using its anchor (\(clefA.anchorDescription)): \(motifA[0].displayName). 2. Read Passage B's first note (\(clefB.anchorDescription)): \(finalMotifB[0].displayName). 3. Comparing octaves shows Passage B sounds \(correct.lowercased()).",
                socratic: "Name the exact first note AND octave (Middle C = C4) in both clefs before comparing.",
                chips: ["Find C4 in Passage A", "Find C4 in Passage B", "Walk me through it"],
                perOption: { opt in
                    if opt == "A 3rd higher" {
                        return "Alto (3rd line = C4) and tenor (4th line = C4) differ by a 3rd if read in the same clef — always locate C4 first before comparing."
                    }
                    return nil
                }
            ),
            confusableGroupID: "alto_vs_tenor_clef",
            reason: ctx.reason
        )
    }
}
