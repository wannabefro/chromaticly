import Foundation

extension Grade5QuestionGenerator {
    static func visualBeamingGrouping(_ ctx: GenContext, _ rng: inout SeededRNG, targetTS: String? = nil) -> ExerciseQuestion {
        struct CaseItem {
            let ts: TimeSignature
            let label: String
            let correct: [StaveNote]
            let traps: [(String, [StaveNote])]
            let explanation: String
        }

        let g4 = Pitch(letter: .g, octave: 4)
        let a4 = Pitch(letter: .a, octave: 4)
        let b4 = Pitch(letter: .b, octave: 4)
        let c5 = Pitch(letter: .c, octave: 5)
        let d5 = Pitch(letter: .d, octave: 5)
        let e5 = Pitch(letter: .e, octave: 5)
        func q(_ p: Pitch, breakBefore: Bool = false) -> StaveNote {
            StaveNote(pitches: [p], duration: 0.5, beamBreakBefore: breakBefore)
        }
        func s(_ p: Pitch, breakBefore: Bool = false) -> StaveNote {
            StaveNote(pitches: [p], duration: 0.25, beamBreakBefore: breakBefore)
        }

        let cases: [CaseItem] = [
            CaseItem(
                ts: TimeSignature(4, 4),
                label: "4/4",
                correct: [q(g4), q(a4), q(b4, breakBefore: true), q(c5), StaveNote(pitches: [d5], duration: 2)],
                traps: [
                    ("Beamed across beat 3", [q(g4), q(a4), q(b4), q(c5), StaveNote(pitches: [d5], duration: 2)]),
                    ("All separate quavers", [q(g4), q(a4, breakBefore: true), q(b4, breakBefore: true), q(c5, breakBefore: true), StaveNote(pitches: [d5], duration: 2)]),
                    ("Grouped 3 + 1", [q(g4), q(a4), q(b4), q(c5, breakBefore: true), StaveNote(pitches: [d5], duration: 2)]),
                ],
                explanation: "In 4/4, quavers are grouped in pairs matching each crotchet beat and never beamed across the middle of the bar."
            ),
            CaseItem(
                ts: TimeSignature(3, 4),
                label: "3/4",
                correct: [q(g4), q(a4), q(b4, breakBefore: true), q(c5), q(b4, breakBefore: true), q(a4)],
                traps: [
                    ("Grouped as 6/8 (3 + 3)", [q(g4), q(a4), q(b4), q(c5, breakBefore: true), q(b4), q(a4)]),
                    ("All six separate", [q(g4), q(a4, breakBefore: true), q(b4, breakBefore: true), q(c5, breakBefore: true), q(b4, breakBefore: true), q(a4, breakBefore: true)]),
                    ("Grouped 4 + 2", [q(g4), q(a4), q(b4), q(c5), q(b4, breakBefore: true), q(a4)]),
                ],
                explanation: "Simple triple 3/4 groups six quavers as 2 + 2 + 2 (three crotchet beats), whereas 6/8 groups them as 3 + 3."
            ),
            CaseItem(
                ts: TimeSignature(6, 8),
                label: "6/8",
                correct: [q(g4), q(a4), q(b4), q(c5, breakBefore: true), q(b4), q(a4)],
                traps: [
                    ("Grouped as 3/4 (2 + 2 + 2)", [q(g4), q(a4), q(b4, breakBefore: true), q(c5), q(b4, breakBefore: true), q(a4)]),
                    ("Grouped 4 + 2", [q(g4), q(a4), q(b4), q(c5), q(b4, breakBefore: true), q(a4)]),
                    ("All six separate", [q(g4), q(a4, breakBefore: true), q(b4, breakBefore: true), q(c5, breakBefore: true), q(b4, breakBefore: true), q(a4, breakBefore: true)]),
                ],
                explanation: "Compound duple 6/8 has two dotted-crotchet beats, so six quavers are beamed in two groups of three (3 + 3)."
            ),
            CaseItem(
                ts: TimeSignature(5, 8),
                label: "5/8",
                correct: [q(a4), q(b4), q(c5), q(d5, breakBefore: true), q(c5)],
                traps: [
                    ("Grouped 4 + 1", [q(a4), q(b4), q(c5), q(d5), q(c5, breakBefore: true)]),
                    ("All five separate", [q(a4), q(b4, breakBefore: true), q(c5, breakBefore: true), q(d5, breakBefore: true), q(c5, breakBefore: true)]),
                    ("Grouped 1 + 4", [q(a4), q(b4, breakBefore: true), q(c5), q(d5), q(c5)]),
                ],
                explanation: "Irregular 5/8 groups quavers in 2s and 3s (3 + 2 or 2 + 3), never 4 + 1 or 1 + 4."
            ),
            CaseItem(
                ts: TimeSignature(4, 4),
                label: "4/4",
                correct: [s(g4), s(a4), s(b4), s(c5), StaveNote(pitches: [d5], duration: 1), StaveNote(pitches: [e5], duration: 2)],
                traps: [
                    ("Split 2 + 2 semiquavers", [s(g4), s(a4), s(b4, breakBefore: true), s(c5), StaveNote(pitches: [d5], duration: 1), StaveNote(pitches: [e5], duration: 2)]),
                    ("Grouped 3 + 1 semiquavers", [s(g4), s(a4), s(b4), s(c5, breakBefore: true), StaveNote(pitches: [d5], duration: 1), StaveNote(pitches: [e5], duration: 2)]),
                    ("All four separate", [s(g4), s(a4, breakBefore: true), s(b4, breakBefore: true), s(c5, breakBefore: true), StaveNote(pitches: [d5], duration: 1), StaveNote(pitches: [e5], duration: 2)]),
                ],
                explanation: "Four semiquavers filling one crotchet beat in 4/4 should be beamed together as a single group of four."
            ),
            CaseItem(
                ts: TimeSignature(9, 8),
                label: "9/8",
                correct: [q(g4), q(a4), q(b4), q(c5, breakBefore: true), q(b4), q(a4), q(g4, breakBefore: true), q(a4), q(b4)],
                traps: [
                    ("Grouped 2 + 2 + 2 + 3", [q(g4), q(a4), q(b4, breakBefore: true), q(c5), q(b4, breakBefore: true), q(a4), q(g4, breakBefore: true), q(a4), q(b4)]),
                    ("Grouped 4 + 5", [q(g4), q(a4), q(b4), q(c5), q(b4, breakBefore: true), q(a4), q(g4), q(a4), q(b4)]),
                    ("All nine separate", [q(g4), q(a4, breakBefore: true), q(b4, breakBefore: true), q(c5, breakBefore: true), q(b4, breakBefore: true), q(a4, breakBefore: true), q(g4, breakBefore: true), q(a4, breakBefore: true), q(b4, breakBefore: true)]),
                ],
                explanation: "Compound triple 9/8 has three dotted-crotchet beats, so nine quavers are beamed 3 + 3 + 3."
            ),
            CaseItem(
                ts: TimeSignature(7, 8),
                label: "7/8",
                correct: [q(g4), q(a4), q(b4), q(c5, breakBefore: true), q(d5), q(c5, breakBefore: true), q(b4)],
                traps: [
                    ("Grouped 4 + 3", [q(g4), q(a4), q(b4), q(c5), q(d5, breakBefore: true), q(c5), q(b4)]),
                    ("Grouped 5 + 2", [q(g4), q(a4), q(b4), q(c5), q(d5), q(c5, breakBefore: true), q(b4)]),
                    ("All seven separate", [q(g4), q(a4, breakBefore: true), q(b4, breakBefore: true), q(c5, breakBefore: true), q(d5, breakBefore: true), q(c5, breakBefore: true), q(b4, breakBefore: true)]),
                ],
                explanation: "Irregular 7/8 groups quavers in 2s and 3s (such as 3 + 2 + 2), never in groups of 4 or 5."
            ),
            CaseItem(
                ts: TimeSignature(2, 2),
                label: "2/2",
                correct: [q(g4), q(a4), q(b4), q(c5), q(d5, breakBefore: true), q(c5), q(b4), q(a4)],
                traps: [
                    ("Grouped 2 + 2 + 2 + 2", [q(g4), q(a4), q(b4, breakBefore: true), q(c5), q(d5, breakBefore: true), q(c5), q(b4, breakBefore: true), q(a4)]),
                    ("Grouped 3 + 3 + 2", [q(g4), q(a4), q(b4), q(c5, breakBefore: true), q(d5), q(c5), q(b4, breakBefore: true), q(a4)]),
                    ("All eight separate", [q(g4), q(a4, breakBefore: true), q(b4, breakBefore: true), q(c5, breakBefore: true), q(d5, breakBefore: true), q(c5, breakBefore: true), q(b4, breakBefore: true), q(a4, breakBefore: true)]),
                ],
                explanation: "In 2/2 (alla breve), each beat is a minim (4 quavers), so quavers are beamed 4 + 4 to show the two minim beats."
            ),
            CaseItem(
                ts: TimeSignature(6, 4),
                label: "6/4",
                correct: [q(g4), q(a4), q(b4), q(c5), q(b4), q(a4), StaveNote(pitches: [g4], duration: 3)],
                traps: [
                    ("Grouped 2 + 2 + 2", [q(g4), q(a4), q(b4, breakBefore: true), q(c5), q(b4, breakBefore: true), q(a4), StaveNote(pitches: [g4], duration: 3)]),
                    ("Grouped 4 + 2", [q(g4), q(a4), q(b4), q(c5), q(b4, breakBefore: true), q(a4), StaveNote(pitches: [g4], duration: 3)]),
                    ("Grouped 3 + 3", [q(g4), q(a4), q(b4), q(c5, breakBefore: true), q(b4), q(a4), StaveNote(pitches: [g4], duration: 3)]),
                ],
                explanation: "Compound duple 6/4 has two dotted-minim beats (6 quavers each), so six quavers fill the entire first beat and are beamed together."
            ),
            CaseItem(
                ts: TimeSignature(6, 16),
                label: "6/16",
                correct: [s(g4), s(a4), s(b4), s(c5, breakBefore: true), s(b4), s(a4)],
                traps: [
                    ("Grouped 2 + 2 + 2", [s(g4), s(a4), s(b4, breakBefore: true), s(c5), s(b4, breakBefore: true), s(a4)]),
                    ("Grouped 4 + 2", [s(g4), s(a4), s(b4), s(c5), s(b4, breakBefore: true), s(a4)]),
                    ("All six separate", [s(g4), s(a4, breakBefore: true), s(b4, breakBefore: true), s(c5, breakBefore: true), s(b4, breakBefore: true), s(a4, breakBefore: true)]),
                ],
                explanation: "Compound duple 6/16 has two dotted-quaver beats, so six semiquavers are beamed 3 + 3."
            ),
        ]

        let pool = targetTS.flatMap { ts in cases.filter { $0.label == ts }.nilIfEmpty } ?? cases
        let chosen = rng.pick(pool)
        let correctStave = StaveScore(clef: .treble, timeSignature: chosen.ts, notes: chosen.correct)
        let trapStaves = chosen.traps.map { StaveScore(clef: .treble, timeSignature: chosen.ts, notes: $0.1) }
        return QuestionFactory.make(
            id: "g5_beaming_\(ctx.seed)",
            section: .rhythm,
            atomID: "beaming:\(chosen.label)",
            prompt: "Which bar shows the correct beaming and grouping for \(chosen.label)?",
            stave: nil,
            correct: "\(chosen.label) beat grouping",
            distractors: chosen.traps.map(\.0),
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: chosen.explanation,
                socratic: "Find each beat boundary in \(chosen.label) and check whether beams stay inside one beat.",
                chips: ["Show each beat", "Simple vs compound?", "Walk me through it"]
            ),
            confusableGroupID: "irregular_grouping",
            reason: ctx.reason,
            correctStave: correctStave,
            distractorStaves: trapStaves
        )
    }

    static func barlinePlacement(_ ctx: GenContext, _ rng: inout SeededRNG, targetTS: String? = nil) -> ExerciseQuestion {
        let g4 = Pitch(letter: .g, octave: 4)
        let a4 = Pitch(letter: .a, octave: 4)
        let b4 = Pitch(letter: .b, octave: 4)
        let c5 = Pitch(letter: .c, octave: 5)
        let d5 = Pitch(letter: .d, octave: 5)
        struct BarCase {
            let ts: TimeSignature
            let notes: [StaveNote]
            let correctLabel: String
            let explanation: String
        }
        let cases: [BarCase] = [
            BarCase(
                ts: TimeSignature(5, 8),
                notes: [
                    StaveNote(pitches: [g4], duration: 1.5),
                    StaveNote(pitches: [a4], duration: 1.0, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 1.0, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 1.0, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 0.5, annotation: "D"),
                ],
                correctLabel: "Before B",
                explanation: "In 5/8, each bar holds 5 quavers: dotted crotchet (3) + crotchet A (2) = 5 quavers, so the barline goes before B."
            ),
            BarCase(
                ts: TimeSignature(5, 8),
                notes: [
                    StaveNote(pitches: [a4], duration: 1.0),
                    StaveNote(pitches: [b4], duration: 1.0, annotation: "A"),
                    StaveNote(pitches: [c5], duration: 0.5, annotation: "B"),
                    StaveNote(pitches: [b4], duration: 1.5, annotation: "C"),
                    StaveNote(pitches: [a4], duration: 1.0, annotation: "D"),
                ],
                correctLabel: "Before C",
                explanation: "In 5/8, each bar holds 5 quavers: crotchet (2) + crotchet (2) + quaver (1) = 5 quavers, so the barline falls before C."
            ),
            BarCase(
                ts: TimeSignature(7, 8),
                notes: [
                    StaveNote(pitches: [g4], duration: 1.5),
                    StaveNote(pitches: [a4], duration: 1.0, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 1.0, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 1.5, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 2.0, annotation: "D"),
                ],
                correctLabel: "Before C",
                explanation: "In 7/8, each bar holds 7 quavers: dotted crotchet (3) + crotchet (2) + crotchet (2) = 7 quavers, so the barline belongs before C."
            ),
            BarCase(
                ts: TimeSignature(3, 4),
                notes: [
                    StaveNote(pitches: [g4], duration: 1.0),
                    StaveNote(pitches: [a4], duration: 0.5, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 0.5, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 1.0, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 3.0, annotation: "D"),
                ],
                correctLabel: "Before D",
                explanation: "In 3/4, each bar holds 3 crotchets: crotchet (1) + quaver A (0.5) + quaver B (0.5) + crotchet C (1) = 3 crotchets, so the barline belongs before D."
            ),
            BarCase(
                ts: TimeSignature(6, 4),
                notes: [
                    StaveNote(pitches: [g4], duration: 2.0),
                    StaveNote(pitches: [a4], duration: 2.0, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 2.0, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 3.0, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 3.0, annotation: "D"),
                ],
                correctLabel: "Before C",
                explanation: "In 6/4, each bar holds 6 crotchets: 2 + 2 + 2 = 6, so the barline falls before C."
            ),
            BarCase(
                ts: TimeSignature(9, 4),
                notes: [
                    StaveNote(pitches: [g4], duration: 3.0),
                    StaveNote(pitches: [a4], duration: 3.0, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 3.0, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 3.0, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 3.0, annotation: "D"),
                ],
                correctLabel: "Before C",
                explanation: "In 9/4, each bar holds 9 crotchets (three dotted minims): 3 + 3 + 3 = 9, so the barline belongs before C."
            ),
            BarCase(
                ts: TimeSignature(6, 16),
                notes: [
                    StaveNote(pitches: [g4], duration: 0.75),
                    StaveNote(pitches: [a4], duration: 0.5, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 0.25, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 0.75, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 0.75, annotation: "D"),
                ],
                correctLabel: "Before C",
                explanation: "In 6/16, each bar holds 6 semiquavers: dotted quaver (3) + quaver (2) + semiquaver (1) = 6, so the barline goes before C."
            ),
            BarCase(
                ts: TimeSignature(9, 16),
                notes: [
                    StaveNote(pitches: [g4], duration: 0.75),
                    StaveNote(pitches: [a4], duration: 0.75, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 0.5, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 0.25, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 0.75, annotation: "D"),
                ],
                correctLabel: "Before D",
                explanation: "In 9/16, each bar holds 9 semiquavers: 3 + 3 + 2 + 1 = 9, so the barline belongs before D."
            ),
            BarCase(
                ts: TimeSignature(7, 4),
                notes: [
                    StaveNote(pitches: [g4], duration: 2.0),
                    StaveNote(pitches: [a4], duration: 2.0, annotation: "A"),
                    StaveNote(pitches: [b4], duration: 3.0, annotation: "B"),
                    StaveNote(pitches: [c5], duration: 2.0, annotation: "C"),
                    StaveNote(pitches: [d5], duration: 2.0, annotation: "D"),
                ],
                correctLabel: "Before C",
                explanation: "In 7/4, each bar holds 7 crotchets: minim (2) + minim A (2) + dotted minim B (3) = 7, so the barline falls before C."
            ),
        ]
        let pool = targetTS.flatMap { ts in cases.filter { $0.ts.display == ts }.nilIfEmpty } ?? cases
        let chosen = rng.pick(pool)
        return QuestionFactory.make(
            id: "g5_barlines_\(ctx.seed)",
            section: .rhythm,
            atomID: "barlines:\(chosen.ts.display)",
            prompt: "This passage in \(chosen.ts.display) is missing a barline. Where should it be placed?",
            stave: StaveScore(clef: .treble, timeSignature: chosen.ts, notes: chosen.notes),
            correct: chosen.correctLabel,
            distractors: ["Before A", "Before B", "Before C", "Before D"].filter { $0 != chosen.correctLabel },
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: chosen.explanation,
                socratic: "Convert every note into the bottom-number beat unit and add from the start until you reach \(chosen.ts.numerator).",
                chips: ["Count in smallest unit", "Sum up to \(chosen.ts.numerator)", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }

    static func noteValuesGrade5(_ ctx: GenContext, _ rng: inout SeededRNG, target: String? = nil) -> ExerciseQuestion {
        struct ValueCase {
            let key: String
            let name: String
            let duration: Double
            let answer: String
            let distractors: [String]
            let explanation: String
        }
        let cases: [ValueCase] = [
            ValueCase(
                key: "breve",
                name: "breve",
                duration: 8.0,
                answer: "2 semibreves",
                distractors: ["4 semibreves", "3 minims", "1 semibreve"],
                explanation: "A breve (double whole note) lasts twice as long as a semibreve: 2 semibreves (8 crotchets)."
            ),
            ValueCase(
                key: "double_dotted_minim",
                name: "double-dotted minim",
                duration: 3.5,
                answer: "7 quavers",
                distractors: ["6 quavers", "8 quavers", "5 quavers"],
                explanation: "A minim = 4 quavers, the first dot adds 2 quavers, and the second dot adds 1 quaver: 7 quavers total."
            ),
            ValueCase(
                key: "double_dotted_crotchet",
                name: "double-dotted crotchet",
                duration: 1.75,
                answer: "7 semiquavers",
                distractors: ["6 semiquavers", "8 semiquavers", "5 semiquavers"],
                explanation: "A crotchet = 4 semiquavers, the first dot adds 2, and the second adds 1: 7 semiquavers total."
            ),
            ValueCase(
                key: "demisemiquaver",
                name: "demisemiquaver",
                duration: 0.125,
                answer: "8",
                distractors: ["4", "6", "16"],
                explanation: "A demisemiquaver has 3 flags/tails (1/32 note), so 8 fit into a single crotchet."
            ),
        ]
        let chosen = cases.first { $0.key == target } ?? rng.pick(cases)
        let pitch = Pitch(letter: rng.pick([.g, .a, .b, .c]), octave: 4)
        let prompt = chosen.key == "demisemiquaver"
            ? "How many of these notes equal one crotchet?"
            : "How long does this \(chosen.name) last?"
        return QuestionFactory.make(
            id: "g5_values_\(ctx.seed)",
            section: .rhythm,
            atomID: "values_g5:\(chosen.key)",
            prompt: prompt,
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [pitch], duration: chosen.duration)]),
            correct: chosen.answer,
            distractors: chosen.distractors,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: chosen.explanation,
                socratic: "Remember: a second dot adds half of the first dot, and each extra flag halves the note value.",
                chips: ["Double dot = +½ +¼", "Count the flags", "Walk me through it"]
            ),
            reason: ctx.reason
        )
    }
}
