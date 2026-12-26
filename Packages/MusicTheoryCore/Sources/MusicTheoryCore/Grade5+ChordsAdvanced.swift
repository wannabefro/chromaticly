import Foundation

extension Grade5QuestionGenerator {
    /// Grand-staff 4-part (SATB / piano) chord inversion identification.
    static func grandStaffChordInversion(
        _ ctx: GenContext,
        _ rng: inout SeededRNG,
        degree requestedDegree: Int? = nil,
        inversion requestedInversion: Int? = nil
    ) -> ExerciseQuestion {
        let romans = [1: "I", 2: "II", 4: "IV", 5: "V"]
        let posLetters = ["a", "b", "c"]
        let keyPool = KeySignature.allGrade5MajorKeys.filter { abs($0.accidentalsCount) <= 4 }
        let key = rng.pick(keyPool)
        let progression: [(Int, Int)] = [
            (1, 0),
            (requestedDegree ?? rng.pick([1, 2, 4, 5]), requestedInversion ?? rng.int(in: 0...2)),
            (5, 0),
        ]
        let labels = ["A", "B", "C"]
        var upperNotes: [StaveNote] = []
        var lowerNotes: [StaveNote] = []

        for (idx, (deg, inv)) in progression.enumerated() {
            let bass = key.triad(degree: deg, inversion: inv, bassNear: 20)[0]
            let lowerRoot = key.triad(degree: deg, inversion: 0, bassNear: 23)
            let tenor = lowerRoot[2]
            let upperRoot = key.triad(degree: deg, inversion: 0, bassNear: 30)
            let alto = upperRoot[0]
            let soprano = upperRoot[1]
            let lowerSorted = [bass, tenor].sorted()
            let upperSorted = [alto, soprano].sorted()
            lowerNotes.append(StaveNote(pitches: lowerSorted, duration: 4.0, isHighlighted: idx == 1))
            upperNotes.append(StaveNote(pitches: upperSorted, duration: 4.0, isHighlighted: idx == 1, annotation: labels[idx]))
        }

        let (deg, inv) = progression[1]
        let roman = romans[deg] ?? "I"
        let correct = "\(roman)\(posLetters[inv])"
        let bassPitch = lowerNotes[1].pitches[0]
        let rootPitch = key.triad(degree: deg, inversion: 0, bassNear: 28)[0]
        let role = ["root", "3rd", "5th"][inv]
        let otherInvs = posLetters.filter { $0 != posLetters[inv] }.map { "\(roman)\($0)" }
        let otherDegs = [1, 2, 4, 5].filter { $0 != deg }.compactMap { romans[$0].map { "\($0)\(posLetters[inv])" } }

        let score = StaveScore(
            clef: .treble,
            keySignature: key,
            timeSignature: nil,
            notes: upperNotes,
            secondaryClef: .bass,
            secondaryNotes: lowerNotes,
            grandStaffBrace: true
        )
        return QuestionFactory.make(
            id: "g5_chord_4part_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "chord_4part:\(roman):\(posLetters[inv])",
            prompt: "In \(key.displayName), identify chord B on this grand staff.",
            stave: score,
            correct: correct,
            distractors: otherInvs + otherDegs,
            rng: &rng,
            feedback: .init(
                category: .chordInversionConfusion,
                explanation: "Reading both staves together, chord B is built on \(rootPitch.pitchClassName) (chord \(roman) in \(key.displayName)). The lowest bass note is \(bassPitch.pitchClassName), the \(role), giving \(correct).",
                socratic: "Ignore doubled notes, stack the unique letter names in 3rds, then check the very lowest note in the bass clef.",
                chips: ["Stack unique letters", "Check the bass note", "Walk me through it"],
                highlightNoteIndex: 1
            ),
            confusableGroupID: "chord_inversions_abc",
            reason: ctx.reason
        )
    }

    /// Selecting chords under a short melody cadence (incl. cadential 6/4: Ic–V–I).
    static func melodyCadenceHarmonization(
        _ ctx: GenContext,
        _ rng: inout SeededRNG,
        patternTag: String? = nil
    ) -> ExerciseQuestion {
        struct CadenceMelody {
            let tag: String
            let degrees: [Int]
            let labels: [String]
            let answer: String
            let distractors: [String]
            let explanation: String
        }
        let cases: [CadenceMelody] = [
            CadenceMelody(
                tag: "perfect",
                degrees: [1, 3, 2, 1],
                labels: ["", "", "A", "B"],
                answer: "V – I (Perfect)",
                distractors: ["IV – I (Plagal)", "I – V (Imperfect)", "II – V (Imperfect)"],
                explanation: "Degree 2 fits chord V (5–7–2) and degree 1 fits chord I (1–3–5), creating a V–I perfect cadence."
            ),
            CadenceMelody(
                tag: "plagal",
                degrees: [3, 2, 4, 3],
                labels: ["", "", "A", "B"],
                answer: "IV – I (Plagal)",
                distractors: ["V – I (Perfect)", "I – V (Imperfect)", "II – V (Imperfect)"],
                explanation: "Degree 4 fits chord IV (4–6–1) and degree 3 fits chord I (1–3–5), giving a IV–I plagal cadence."
            ),
            CadenceMelody(
                tag: "imperfect",
                degrees: [5, 3, 4, 2],
                labels: ["", "", "A", "B"],
                answer: "IV – V (Imperfect)",
                distractors: ["V – I (Perfect)", "IV – I (Plagal)", "I – IV (Subdominant)"],
                explanation: "Degree 4 belongs to IV (4–6–1) and degree 2 belongs to V (5–7–2), ending on V for an imperfect cadence."
            ),
            CadenceMelody(
                tag: "cadential64",
                degrees: [3, 3, 2, 1],
                labels: ["", "A", "B", "C"],
                answer: "Ic – V – I",
                distractors: ["Ia – IV – I", "IIb – IV – I", "IV – II – V"],
                explanation: "The classic cadential 6/4 resolves tonic notes over the dominant bass (Ic) to V (degree 2) and finally I (degree 1)."
            ),
        ]
        let chosen = cases.first { $0.tag == patternTag } ?? rng.pick(cases)
        let key = rng.pick(KeySignature.allGrade5MajorKeys.filter { abs($0.accidentalsCount) <= 3 })
        let notes: [StaveNote] = chosen.degrees.enumerated().map { idx, deg in
            let lbl = chosen.labels[idx]
            return StaveNote(
                pitches: [key.pitch(ofDegree: deg, tonicOctave: 5)],
                duration: idx == chosen.degrees.count - 1 ? 2.0 : 1.0,
                annotation: lbl.isEmpty ? nil : lbl
            )
        }
        return QuestionFactory.make(
            id: "g5_cad_mel_\(ctx.seed)",
            section: .chordsAndCadences,
            atomID: "cadence_melody:\(chosen.tag)",
            prompt: "In \(key.displayName), which chords best harmonise the marked cadence melody?",
            stave: StaveScore(clef: .treble, keySignature: key, notes: notes),
            correct: chosen.answer,
            distractors: chosen.distractors,
            rng: &rng,
            feedback: .init(
                category: .cadenceMisidentification,
                explanation: chosen.explanation,
                socratic: "Match each marked melody note to the triads I, II, IV, or V in \(key.displayName), paying close attention to the final chord.",
                chips: ["Name the scale degrees", "Check which chord fits", "Walk me through it"]
            ),
            confusableGroupID: "cadences_perfect_plagal_imperfect",
            reason: ctx.reason
        )
    }
}
