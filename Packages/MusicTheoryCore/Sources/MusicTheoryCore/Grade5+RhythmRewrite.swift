import Foundation

extension Grade5QuestionGenerator {
    static func visualSimpleCompoundRewrite(_ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let g4 = Pitch(letter: .g, octave: 4)
        let a4 = Pitch(letter: .a, octave: 4)
        let b4 = Pitch(letter: .b, octave: 4)
        let c5 = Pitch(letter: .c, octave: 5)
        let d5 = Pitch(letter: .d, octave: 5)
        struct RewriteCase {
            let prompt: String
            let source: StaveScore
            let correctLabel: String
            let correctStave: StaveScore
            let traps: [(String, StaveScore)]
            let explanation: String
        }
        let cases: [RewriteCase] = [
            RewriteCase(
                prompt: "Which bar rewrites this 2/4 bar in 6/8 without changing the sound?",
                source: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [
                    StaveNote(pitches: [g4], duration: 1),
                    StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 3),
                    StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 3),
                    StaveNote(pitches: [c5], duration: 0.5, tupletNumber: 3),
                ]),
                correctLabel: "Dotted crotchet + three plain quavers",
                correctStave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [
                    StaveNote(pitches: [g4], duration: 1.5),
                    StaveNote(pitches: [a4], duration: 0.5),
                    StaveNote(pitches: [b4], duration: 0.5),
                    StaveNote(pitches: [c5], duration: 0.5),
                ]),
                traps: [
                    ("Undotted crotchet + three quavers", StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [
                        StaveNote(pitches: [g4], duration: 1.0),
                        StaveNote(pitches: [a4], duration: 0.5),
                        StaveNote(pitches: [b4], duration: 0.5),
                        StaveNote(pitches: [c5], duration: 0.5),
                    ])),
                    ("Triplet bracket kept in 6/8", StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [
                        StaveNote(pitches: [g4], duration: 1.5),
                        StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 3),
                        StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 3),
                        StaveNote(pitches: [c5], duration: 0.5, tupletNumber: 3),
                    ])),
                    ("Duplet replacing three notes", StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [
                        StaveNote(pitches: [g4], duration: 1.5),
                        StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 2),
                        StaveNote(pitches: [d5], duration: 0.5, tupletNumber: 2),
                    ])),
                ],
                explanation: "In 6/8, a full beat is a dotted crotchet (not undotted), and three equal quavers fit naturally in one beat without a triplet sign."
            ),
            RewriteCase(
                prompt: "Which bar rewrites this 3/4 bar in 9/8 without changing the sound?",
                source: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [
                    StaveNote(pitches: [g4], duration: 1),
                    StaveNote(pitches: [b4], duration: 1),
                    StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 3),
                    StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 3),
                    StaveNote(pitches: [c5], duration: 0.5, tupletNumber: 3),
                ]),
                correctLabel: "Two dotted crotchets + three plain quavers",
                correctStave: StaveScore(clef: .treble, timeSignature: TimeSignature(9, 8), notes: [
                    StaveNote(pitches: [g4], duration: 1.5),
                    StaveNote(pitches: [b4], duration: 1.5),
                    StaveNote(pitches: [a4], duration: 0.5),
                    StaveNote(pitches: [b4], duration: 0.5),
                    StaveNote(pitches: [c5], duration: 0.5),
                ]),
                traps: [
                    ("Two plain crotchets + three quavers", StaveScore(clef: .treble, timeSignature: TimeSignature(9, 8), notes: [
                        StaveNote(pitches: [g4], duration: 1),
                        StaveNote(pitches: [b4], duration: 1),
                        StaveNote(pitches: [a4], duration: 0.5),
                        StaveNote(pitches: [b4], duration: 0.5),
                        StaveNote(pitches: [c5], duration: 0.5),
                    ])),
                    ("Triplet sign kept in 9/8", StaveScore(clef: .treble, timeSignature: TimeSignature(9, 8), notes: [
                        StaveNote(pitches: [g4], duration: 1.5),
                        StaveNote(pitches: [b4], duration: 1.5),
                        StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 3),
                        StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 3),
                        StaveNote(pitches: [c5], duration: 0.5, tupletNumber: 3),
                    ])),
                    ("Duplet bracket in 9/8", StaveScore(clef: .treble, timeSignature: TimeSignature(9, 8), notes: [
                        StaveNote(pitches: [g4], duration: 1.5),
                        StaveNote(pitches: [b4], duration: 1.5),
                        StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 2),
                        StaveNote(pitches: [c5], duration: 0.5, tupletNumber: 2),
                    ])),
                ],
                explanation: "Each crotchet beat in 3/4 becomes a dotted crotchet in 9/8, and the triplet of quavers becomes three ordinary quavers."
            ),
            RewriteCase(
                prompt: "Which bar rewrites this 6/8 bar in 2/4 without changing the sound?",
                source: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [
                    StaveNote(pitches: [g4], duration: 1.5),
                    StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 2),
                    StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 2),
                ]),
                correctLabel: "Plain crotchet + two plain quavers",
                correctStave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [
                    StaveNote(pitches: [g4], duration: 1.0),
                    StaveNote(pitches: [a4], duration: 0.5),
                    StaveNote(pitches: [b4], duration: 0.5),
                ]),
                traps: [
                    ("Dotted crotchet kept in 2/4", StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [
                        StaveNote(pitches: [g4], duration: 1.5),
                        StaveNote(pitches: [a4], duration: 0.5),
                        StaveNote(pitches: [b4], duration: 0.5),
                    ])),
                    ("Duplet sign kept in 2/4", StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [
                        StaveNote(pitches: [g4], duration: 1.0),
                        StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 2),
                        StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 2),
                    ])),
                    ("Three triplet quavers", StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [
                        StaveNote(pitches: [g4], duration: 1.0),
                        StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 3),
                        StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 3),
                        StaveNote(pitches: [c5], duration: 0.5, tupletNumber: 3),
                    ])),
                ],
                explanation: "Going from compound 6/8 to simple 2/4 drops the dot on the main beat (dotted crotchet → crotchet) and turns a duplet into two plain quavers."
            ),
            RewriteCase(
                prompt: "Which bar rewrites this 2/2 bar in 6/4 without changing the sound?",
                source: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 2), notes: [
                    StaveNote(pitches: [g4], duration: 2),
                    StaveNote(pitches: [a4], duration: 1, tupletNumber: 3),
                    StaveNote(pitches: [b4], duration: 1, tupletNumber: 3),
                    StaveNote(pitches: [c5], duration: 1, tupletNumber: 3),
                ]),
                correctLabel: "Dotted minim + three plain crotchets",
                correctStave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 4), notes: [
                    StaveNote(pitches: [g4], duration: 3),
                    StaveNote(pitches: [a4], duration: 1),
                    StaveNote(pitches: [b4], duration: 1),
                    StaveNote(pitches: [c5], duration: 1),
                ]),
                traps: [
                    ("Plain minim + three crotchets", StaveScore(clef: .treble, timeSignature: TimeSignature(6, 4), notes: [
                        StaveNote(pitches: [g4], duration: 2),
                        StaveNote(pitches: [a4], duration: 1),
                        StaveNote(pitches: [b4], duration: 1),
                        StaveNote(pitches: [c5], duration: 1),
                    ])),
                    ("Triplet sign kept in 6/4", StaveScore(clef: .treble, timeSignature: TimeSignature(6, 4), notes: [
                        StaveNote(pitches: [g4], duration: 3),
                        StaveNote(pitches: [a4], duration: 1, tupletNumber: 3),
                        StaveNote(pitches: [b4], duration: 1, tupletNumber: 3),
                        StaveNote(pitches: [c5], duration: 1, tupletNumber: 3),
                    ])),
                    ("Duplet of crotchets", StaveScore(clef: .treble, timeSignature: TimeSignature(6, 4), notes: [
                        StaveNote(pitches: [g4], duration: 3),
                        StaveNote(pitches: [a4], duration: 1, tupletNumber: 2),
                        StaveNote(pitches: [c5], duration: 1, tupletNumber: 2),
                    ])),
                ],
                explanation: "Each minim beat in 2/2 becomes a dotted minim in 6/4, and three triplet crotchets become three plain crotchets."
            ),
        ]
        let chosen = rng.pick(cases)
        return QuestionFactory.make(
            id: "g5_rewrite_vis_\(ctx.seed)",
            section: .rhythm,
            atomID: "rewrite:simple_compound",
            prompt: chosen.prompt,
            stave: chosen.source,
            correct: chosen.correctLabel,
            distractors: chosen.traps.map(\.0),
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: chosen.explanation,
                socratic: "Keep the number of beats identical. Dot the main beat when going simple → compound, or drop the dot going compound → simple.",
                chips: ["Match the main beat", "Tuplet needed?", "Walk me through it"]
            ),
            confusableGroupID: "simple_compound_rewrite",
            reason: ctx.reason,
            correctStave: chosen.correctStave,
            distractorStaves: chosen.traps.map(\.1)
        )
    }
}
