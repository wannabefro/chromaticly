import Foundation

extension StudyGuideExamples {
    /// Returns a focused, playable, note-engraved Exam Tip stave for every Grade 1–5 Study Guide.
    public static func tipExample(for lesson: Grade5Lesson) -> GuideVisualExample {
        switch lesson.id {
        // MARK: Grade 1
        case "g1-keys-scales":
            return GuideVisualExample(
                id: "tip-g1-keys-scales",
                title: "Semitone pairs",
                caption: "Degrees 3–4 (E–F) and 7–8 (B–C) are the two half-steps in C major.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    notes: [
                        note(p(.c, .natural, 4)),
                        note(p(.d, .natural, 4)),
                        note(p(.e, .natural, 4), highlighted: true, label: "3"),
                        note(p(.f, .natural, 4), highlighted: true, label: "4"),
                        note(p(.g, .natural, 4)),
                        note(p(.a, .natural, 4)),
                        note(p(.b, .natural, 4), highlighted: true, label: "7"),
                        note(p(.c, .natural, 5), highlighted: true, label: "8"),
                    ],
                    tempoBPM: 420
                ),
                takeaway: "Semitones always sit between degrees 3–4 and 7–8"
            )
        case "g1-pitch":
            return GuideVisualExample(
                id: "tip-g1-pitch",
                title: "Treble vs bass line 2",
                caption: "Line 2 is G4 in treble but B2 in bass — Middle C links both staves.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.g, .natural, 4), 2.0, highlighted: true, label: "Treble G"),
                        note(p(.c, .natural, 4), 2.0, bar: true, label: "C4"),
                    ],
                    tempoBPM: 84,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.b, .natural, 2), 2.0, highlighted: true, label: "Bass B"),
                        note(p(.c, .natural, 4), 2.0, bar: true, label: "C4"),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Read the clef first — line 2 changes letter"
            )
        case "g1-rhythm":
            return GuideVisualExample(
                id: "tip-g1-rhythm",
                title: "Counting in quavers",
                caption: "3 + 1 + 1 + 1 + 2 = 8 quavers in bar 1; bar 2 shows a whole-bar rest.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.g, .natural, 4), 1.5, highlighted: true, label: "3"),
                        note(p(.a, .natural, 4), 0.5, label: "1"),
                        note(p(.b, .natural, 4), 0.5, label: "1"),
                        note(p(.c, .natural, 5), 0.5, label: "1"),
                        note(p(.g, .natural, 4), 1.0, label: "2"),
                        rest(4.0, bar: true),
                    ],
                    tempoBPM: 100
                ),
                takeaway: "4/4 holds 8 quaver units · whole-bar rest fills any bar"
            )
        case "g1-intervals":
            return GuideVisualExample(
                id: "tip-g1-intervals",
                title: "Odd line-to-line skips",
                caption: "Line 1 to lines 2, 3, and 4 produce 3rd, 5th, and 7th.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.e, .natural, 4), 1.0),
                        note(p(.g, .natural, 4), 1.0, highlighted: true, label: "3rd"),
                        note(p(.e, .natural, 4), 1.0, bar: true),
                        note(p(.b, .natural, 4), 1.0, highlighted: true, label: "5th"),
                        note(p(.e, .natural, 4), 1.0, bar: true),
                        note(p(.d, .natural, 5), 1.0, highlighted: true, label: "7th"),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "Line → line (or space → space) = odd number"
            )
        case "g1-chords":
            return GuideVisualExample(
                id: "tip-g1-chords",
                title: "Lowest note names the triad",
                caption: "Read the bottom note first to name G major and F major triads.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.g, .natural, 4), 1.0, highlighted: true, label: "Root G"),
                        chord([p(.g, .natural, 4), p(.b, .natural, 4), p(.d, .natural, 5)], 2.0, label: "G maj"),
                        note(p(.f, .natural, 4), 1.0, highlighted: true, bar: true, label: "Root F"),
                        chord([p(.f, .natural, 4), p(.a, .natural, 4), p(.c, .natural, 5)], 2.0, label: "F maj"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Root position: lowest note = chord name"
            )
        case "g1-terms":
            return GuideVisualExample(
                id: "tip-g1-terms",
                title: "Speed, volume, touch",
                caption: "Contrast soft staccato touch in bar 1 against loud held minims in bar 2.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 5), 1.0, art: .staccato, dyn: "p"),
                        note(p(.d, .natural, 5), 1.0, art: .staccato),
                        note(p(.e, .natural, 5), 1.0, art: .staccato),
                        note(p(.f, .natural, 5), 1.0, art: .staccato),
                        note(p(.g, .natural, 5), 2.0, highlighted: true, bar: true, art: .tenuto, dyn: "f"),
                        note(p(.c, .natural, 5), 2.0, highlighted: true, art: .tenuto),
                    ],
                    tempoBPM: 96,
                    tempoText: "Andante"
                ),
                takeaway: "Andante (speed) · p / f (volume) · staccato / tenuto (touch)"
            )
        case "g1-context":
            return GuideVisualExample(
                id: "tip-g1-context",
                title: "Hidden tie across the barline",
                caption: "Two tied minims sound for 4 full beats before resolving to C5.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 5), 1.0),
                        note(p(.e, .natural, 5), 1.0),
                        note(p(.g, .natural, 4), 2.0, highlighted: true, tied: true),
                        note(p(.g, .natural, 4), 2.0, highlighted: true, bar: true),
                        note(p(.c, .natural, 5), 2.0, label: "Final"),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "Tied G4 lasts 2 + 2 = 4 beats · final note C confirms C major"
            )

        // MARK: Grade 2
        case "g2-keys-scales":
            return GuideVisualExample(
                id: "tip-g2-keys-scales",
                title: "Raised 7th in A harmonic minor",
                caption: "Degrees 5–6–7–8 show the 3-semitone leap from F to G♯ written as an accidental.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("A_minor"),
                    notes: [
                        note(p(.e, .natural, 4), 1.0, label: "5th"),
                        note(p(.f, .natural, 4), 1.0, highlighted: true, label: "6th"),
                        note(p(.g, .sharp, 4), 1.0, acc: .sharp, highlighted: true, label: "♯7th"),
                        note(p(.a, .natural, 4), 1.0, label: "8th"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "F → G♯ spans 3 semitones (written in the music)"
            )
        case "g2-pitch":
            return GuideVisualExample(
                id: "tip-g2-pitch",
                title: "Second ledger-line landmarks",
                caption: "A3 and C6 frame treble clef; C2 and E4 frame bass clef.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.a, .natural, 3), 2.0, highlighted: true, label: "A3"),
                        note(p(.c, .natural, 6), 2.0, highlighted: true, label: "C6"),
                        rest(4.0, bar: true),
                    ],
                    tempoBPM: 80,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        rest(4.0),
                        note(p(.c, .natural, 2), 2.0, highlighted: true, bar: true, label: "C2"),
                        note(p(.e, .natural, 4), 2.0, highlighted: true, label: "E4"),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Treble: A3 & C6 · Bass: C2 & E4"
            )
        case "g2-rhythm":
            return GuideVisualExample(
                id: "tip-g2-rhythm",
                title: "Dotted quaver + semiquaver",
                caption: "Three semiquavers plus one semiquaver complete a single crotchet beat.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(2, 4),
                    notes: [
                        note(p(.g, .natural, 4), 0.75, highlighted: true, label: "¾"),
                        note(p(.a, .natural, 4), 0.25, highlighted: true, label: "¼"),
                        note(p(.b, .natural, 4), 0.5),
                        note(p(.c, .natural, 5), 0.5),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Dotted quaver (¾) + semiquaver (¼) = 1 crotchet"
            )
        case "g2-intervals":
            return GuideVisualExample(
                id: "tip-g2-intervals",
                title: "Even intervals mix line & space",
                caption: "Starting on line 1 (E4), every space above creates an even interval.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.e, .natural, 4), 1.0),
                        note(p(.f, .natural, 4), 1.0, highlighted: true, label: "2nd"),
                        note(p(.e, .natural, 4), 1.0, bar: true),
                        note(p(.a, .natural, 4), 1.0, highlighted: true, label: "4th"),
                        note(p(.e, .natural, 4), 1.0, bar: true),
                        note(p(.c, .natural, 5), 1.0, highlighted: true, label: "6th"),
                        note(p(.e, .natural, 4), 1.0, bar: true),
                        note(p(.e, .natural, 5), 1.0, highlighted: true, label: "8ve"),
                    ],
                    tempoBPM: 100
                ),
                takeaway: "Line + space = even number (2nd, 4th, 6th, 8ve)"
            )
        case "g2-chords":
            return GuideVisualExample(
                id: "tip-g2-chords",
                title: "D minor vs D major",
                caption: "F natural gives a minor 3rd (D minor); F♯ gives a major 3rd (D major).",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.d, .natural, 4), 0.75),
                        note(p(.f, .natural, 4), 0.75, acc: .natural, highlighted: true, label: "m3"),
                        note(p(.a, .natural, 4), 0.5),
                        chord([p(.d, .natural, 4), p(.f, .natural, 4), p(.a, .natural, 4)], 2.0, label: "D min"),
                        note(p(.d, .natural, 4), 0.75, bar: true),
                        note(p(.f, .sharp, 4), 0.75, acc: .sharp, highlighted: true, label: "M3"),
                        note(p(.a, .natural, 4), 0.5),
                        chord([p(.d, .natural, 4), p(.f, .sharp, 4), p(.a, .natural, 4)], 2.0, label: "D maj"),
                    ],
                    tempoBPM: 92
                ),
                takeaway: "1♭ → D–F–A (minor) · 2♯ → D–F♯–A (major)"
            )
        case "g2-terms":
            return GuideVisualExample(
                id: "tip-g2-terms",
                title: "Opposite-pair contrast",
                caption: "Held quiet minims (tenuto) contrasted with crisp loud crotchets (staccato).",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.e, .natural, 4), 2.0, art: .tenuto, dyn: "p", label: "tenuto"),
                        note(p(.g, .natural, 4), 2.0, art: .tenuto),
                        note(p(.e, .natural, 4), 1.0, highlighted: true, bar: true, art: .staccato, dyn: "f", label: "staccato"),
                        note(p(.g, .natural, 4), 1.0, highlighted: true, art: .staccato),
                        note(p(.b, .natural, 4), 1.0, highlighted: true, art: .staccato),
                        note(p(.e, .natural, 5), 1.0, highlighted: true, art: .staccato),
                    ],
                    tempoBPM: 100
                ),
                takeaway: "Pair opposites: tenuto ↔ staccato · presto ↔ lento"
            )
        case "g2-context":
            return GuideVisualExample(
                id: "tip-g2-context",
                title: "Spotting a raised 7th",
                caption: "A sharp one step below the final A immediately signals A minor.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("A_minor"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.a, .natural, 4), 1.0),
                        note(p(.c, .natural, 5), 1.0),
                        note(p(.b, .natural, 4), 1.0),
                        note(p(.a, .natural, 4), 1.0),
                        note(p(.f, .natural, 4), 1.0, bar: true),
                        note(p(.g, .sharp, 4), 1.0, acc: .sharp, highlighted: true, label: "♯7th"),
                        note(p(.a, .natural, 4), 2.0, label: "Tonic"),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "G♯ stepping up to A confirms A minor"
            )

        // MARK: Grade 3
        case "g3-keys-scales":
            return GuideVisualExample(
                id: "tip-g3-keys-scales",
                title: "Sharps & flats mirror",
                caption: "All seven sharps in order above, mirrored by all seven flats below.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.f, .sharp, 5), acc: .sharp, highlighted: true, label: "7♯"),
                        note(p(.c, .sharp, 5), acc: .sharp),
                        note(p(.g, .sharp, 5), acc: .sharp),
                        note(p(.d, .sharp, 5), acc: .sharp),
                        note(p(.a, .sharp, 4), acc: .sharp),
                        note(p(.e, .sharp, 5), acc: .sharp),
                        note(p(.b, .sharp, 4), acc: .sharp),
                        note(p(.b, .flat, 4), acc: .flat, highlighted: true, bar: true, label: "7♭"),
                        note(p(.e, .flat, 5), acc: .flat),
                        note(p(.a, .flat, 4), acc: .flat),
                        note(p(.d, .flat, 5), acc: .flat),
                        note(p(.g, .flat, 4), acc: .flat),
                        note(p(.c, .flat, 5), acc: .flat),
                        note(p(.f, .flat, 4), acc: .flat),
                    ],
                    tempoBPM: 420,
                    systemBreakBar: 2
                ),
                takeaway: "Sharps: F–C–G–D–A–E–B · Flats: reverse"
            )
        case "g3-pitch":
            return GuideVisualExample(
                id: "tip-g3-pitch",
                title: "Middle C anchor",
                caption: "One ledger line below treble equals one ledger line above bass.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 4), 2.0, highlighted: true, label: "C4"),
                        note(p(.d, .natural, 4), 1.0),
                        note(p(.e, .natural, 4), 1.0),
                        rest(4.0, bar: true),
                    ],
                    tempoBPM: 88,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        rest(4.0),
                        note(p(.c, .natural, 4), 2.0, highlighted: true, bar: true, label: "C4"),
                        note(p(.b, .natural, 3), 1.0),
                        note(p(.a, .natural, 3), 1.0),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Count every octave change from Middle C (C4)"
            )
        case "g3-rhythm":
            return GuideVisualExample(
                id: "tip-g3-rhythm",
                title: "Two dotted beats in 6/8",
                caption: "Six quavers group 3 + 3 to show 2 main dotted-crotchet beats.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(6, 8),
                    notes: [
                        note(p(.e, .natural, 4), 0.5, highlighted: true, label: "Beat 1"),
                        note(p(.f, .natural, 4), 0.5),
                        note(p(.g, .natural, 4), 0.5),
                        note(p(.g, .natural, 4), 0.5, highlighted: true, label: "Beat 2"),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.b, .natural, 4), 0.5),
                    ],
                    tempoBPM: 112
                ),
                takeaway: "6 ÷ 3 = 2 main beats per bar"
            )
        case "g3-intervals":
            return GuideVisualExample(
                id: "tip-g3-intervals",
                title: "Two separate quality families",
                caption: "4ths and 5ths are perfect; 3rds are major or minor — never mix them.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 4), 1.0),
                        note(p(.f, .natural, 4), 1.0, label: "P4"),
                        note(p(.c, .natural, 4), 1.0),
                        note(p(.g, .natural, 4), 1.0, label: "P5"),
                        note(p(.c, .natural, 4), 1.0, bar: true),
                        note(p(.e, .natural, 4), 1.0, label: "M3"),
                        note(p(.c, .natural, 4), 1.0),
                        note(p(.e, .flat, 4), 1.0, acc: .flat, highlighted: true, label: "m3"),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "1, 4, 5, 8 = Perfect · 2, 3, 6, 7 = Major / Minor"
            )
        case "g3-chords":
            return GuideVisualExample(
                id: "tip-g3-chords",
                title: "Bottom-to-middle semitones",
                caption: "4 semitones gives a major triad; 3 semitones gives a minor triad.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 4), 1.0),
                        note(p(.e, .natural, 4), 1.0, highlighted: true, label: "4 st"),
                        chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], 2.0, label: "Maj"),
                        note(p(.c, .natural, 4), 1.0, bar: true),
                        note(p(.e, .flat, 4), 1.0, acc: .flat, highlighted: true, label: "3 st"),
                        chord([p(.c, .natural, 4), p(.e, .flat, 4), p(.g, .natural, 4)], 2.0, label: "Min"),
                    ],
                    tempoBPM: 92
                ),
                takeaway: "4 semitones = Major · 3 semitones = Minor"
            )
        case "g3-terms":
            return GuideVisualExample(
                id: "tip-g3-terms",
                title: "8va avoids ledger lines",
                caption: "Both notes sound the same high C6 — 8va shifts written pitch down an octave.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 6), 2.0, highlighted: true, label: "Written"),
                        rest(2.0),
                        note(p(.c, .natural, 5), 2.0, highlighted: true, bar: true, label: "8va"),
                        rest(2.0),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "8va raises written notes by one octave"
            )
        case "g3-context":
            return GuideVisualExample(
                id: "tip-g3-context",
                title: "Check bar numbers first",
                caption: "Spot the target motif cleanly inside bar 2 before counting or comparing.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("G_major"),
                    timeSignature: TimeSignature(3, 4),
                    notes: [
                        note(p(.g, .natural, 4), 1.0),
                        note(p(.b, .natural, 4), 1.0),
                        note(p(.d, .natural, 5), 1.0),
                        note(p(.g, .natural, 4), 1.0, highlighted: true, bar: true, label: "Bar 2"),
                        note(p(.a, .natural, 4), 1.0, highlighted: true),
                        note(p(.b, .natural, 4), 1.0, highlighted: true),
                        note(p(.c, .natural, 5), 2.0, bar: true),
                        note(p(.g, .natural, 4), 1.0),
                    ],
                    tempoBPM: 100
                ),
                takeaway: "Scan italic bar numbers before answering"
            )

        default:
            return grade4And5HarmonyTipExample(for: lesson)
        }
    }
}
