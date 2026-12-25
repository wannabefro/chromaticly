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
            return abs(shifted) <= 5
        }
        let sourceKey = rng.pick(validKeys)
        guard let targetKey = KeySignature.allGrade5MajorKeys.first(where: { $0.accidentalsCount == sourceKey.accidentalsCount + dirSign * spec.fifthsDelta }) else {
            return transposingInstrument(ctx, &rng)
        }
        let wrongKey = KeySignature.allGrade5MajorKeys.first { $0.accidentalsCount == sourceKey.accidentalsCount - dirSign * spec.fifthsDelta } ?? sourceKey

        let baseOctave = 4
        let degrees = [1, 3, 5, 4]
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
        let wrongStepPitches = transposedPitches.enumerated().map { idx, p in
            idx == 2 ? TheoryCalculator.transpose(p, diatonicSteps: 1, semitones: 2) : p
        }

        let sourceStave = StaveScore(clef: .treble, keySignature: sourceKey, timeSignature: TimeSignature(4, 4), notes: sourceNotes)
        let correctStave = StaveScore(clef: .treble, keySignature: targetKey, timeSignature: TimeSignature(4, 4), notes: transposedPitches.map { StaveNote(pitches: [$0], duration: 1.0) })
        let wrongKeyStave = StaveScore(clef: .treble, keySignature: wrongKey, timeSignature: TimeSignature(4, 4), notes: transposedPitches.map { StaveNote(pitches: [$0], duration: 1.0) })
        let wrongDirStave = StaveScore(clef: .treble, keySignature: wrongKey, timeSignature: TimeSignature(4, 4), notes: wrongDirPitches.map { StaveNote(pitches: [$0], duration: 1.0) })
        let wrongNoteStave = StaveScore(clef: .treble, keySignature: targetKey, timeSignature: TimeSignature(4, 4), notes: wrongStepPitches.map { StaveNote(pitches: [$0], duration: 1.0) })

        let dirWord = up ? "up" : "down"
        let firstFrom = sourceNotes[0].pitches[0].displayName
        let firstTo = transposedPitches[0].displayName
        return QuestionFactory.make(
            id: "g5_trans_mel_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "transpose_melody:\(spec.tag)",
            prompt: "This melody is in \(sourceKey.displayName). Which stave correctly transposes it \(dirWord) a \(spec.label)?",
            stave: sourceStave,
            correct: "\(targetKey.displayName) — exact transposition",
            distractors: [
                "\(wrongKey.displayName) key signature trap",
                "Transposed the opposite direction",
                "One note shifted incorrectly",
            ],
            rng: &rng,
            feedback: .init(
                category: .transpositionDirection,
                explanation: "Moving \(sourceKey.displayName) \(dirWord) a \(spec.label) gives \(targetKey.displayName) (\(targetKey.accidentalSummary)). The first note \(firstFrom) moves to \(firstTo).",
                socratic: "First find the new key signature by moving \(sourceKey.displayName) \(dirWord) a \(spec.label), then check the starting note.",
                chips: ["New key signature?", "Move the first note", "Walk me through it"]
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

        // Motif around Middle C so both clefs read comfortably.
        let motifA: [Pitch] = [
            Pitch(letter: .c, octave: 4),
            Pitch(letter: .e, octave: 4),
            Pitch(letter: .d, octave: 4),
        ]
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
        let allOptions = ["At the same pitch", "One octave higher", "One octave lower", "Two octaves lower"]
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
                explanation: "Passage A starts on \(motifA[0].displayName) (\(clefA.anchorDescription)). Passage B starts on \(finalMotifB[0].displayName) (\(clefB.anchorDescription)), so Passage B sounds \(correct.lowercased()).",
                socratic: "Name the exact first note AND octave (Middle C = C4) in both clefs before comparing.",
                chips: ["Find C4 in Passage A", "Find C4 in Passage B", "Walk me through it"]
            ),
            confusableGroupID: "alto_vs_tenor_clef",
            reason: ctx.reason
        )
    }
}
