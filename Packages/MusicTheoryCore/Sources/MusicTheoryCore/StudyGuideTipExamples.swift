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

        // MARK: Grade 4
        case "g4-keys-scales":
            return GuideVisualExample(
                id: "tip-g4-keys-scales",
                title: "Leading note in C minor",
                caption: "Raised B♮ sits exactly one semitone below the tonic C5.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_minor"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.a, .flat, 4), 1.0, label: "6th"),
                        note(p(.b, .natural, 4), 1.0, acc: .natural, highlighted: true, label: "7th"),
                        note(p(.c, .natural, 5), 2.0, label: "Tonic"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Leading note = raised 7th (1 semitone below tonic)"
            )
        case "g4-pitch":
            return GuideVisualExample(
                id: "tip-g4-pitch",
                title: "Alto line 3 & enharmonic pair",
                caption: "Middle C sits dead-centre on line 3; F♯ and G♭ share one piano key.",
                stave: StaveScore(
                    clef: .alto,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.b, .natural, 3), 1.0),
                        note(p(.c, .natural, 4), 2.0, highlighted: true, label: "Line 3 = C4"),
                        note(p(.d, .natural, 4), 1.0),
                        note(p(.f, .sharp, 4), 2.0, acc: .sharp, bar: true),
                        note(p(.g, .flat, 4), 2.0, acc: .flat, highlighted: true, label: "Same key"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Alto middle line = C4 · F♯ = G♭ enharmonically"
            )
        case "g4-rhythm":
            return GuideVisualExample(
                id: "tip-g4-rhythm",
                title: "Double-dotted crotchet math",
                caption: "4 + 2 + 1 = 7 semiquavers; one semiquaver finishes the 2-beat group.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.g, .natural, 4), 1.75, highlighted: true, label: "4+2+1"),
                        note(p(.a, .natural, 4), 0.25, highlighted: true, label: "+1"),
                        note(p(.b, .natural, 4), 2.0),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Double dot = 1¾× the note's plain value"
            )
        case "g4-intervals":
            return GuideVisualExample(
                id: "tip-g4-intervals",
                title: "Tritone spelling trap",
                caption: "Both bars span 6 semitones — F→B counts 4 letters, B→F counts 5.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.f, .natural, 4), 2.0),
                        note(p(.b, .natural, 4), 2.0, highlighted: true, label: "Aug 4th"),
                        note(p(.b, .natural, 4), 2.0, bar: true),
                        note(p(.f, .natural, 5), 2.0, highlighted: true, label: "Dim 5th"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Lock the letter count first (4th vs 5th)"
            )
        case "g4-chords":
            return GuideVisualExample(
                id: "tip-g4-chords",
                title: "Primary triads I, IV, V",
                caption: "Scale degree in the bass immediately names I (C), IV (F), and V (G).",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], 4.0, label: "I"),
                        chord([p(.c, .natural, 4), p(.f, .natural, 4), p(.a, .natural, 4)], 4.0, bar: true, label: "IV"),
                        chord([p(.b, .natural, 3), p(.d, .natural, 4), p(.g, .natural, 4)], 4.0, bar: true, label: "V"),
                    ],
                    tempoBPM: 84,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.c, .natural, 3), 4.0, highlighted: true, label: "1"),
                        note(p(.f, .natural, 2), 4.0, highlighted: true, bar: true, label: "4"),
                        note(p(.g, .natural, 2), 4.0, highlighted: true, bar: true, label: "5"),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Bass degree 1 = I · 4 = IV · 5 = V"
            )
        case "g4-terms":
            return GuideVisualExample(
                id: "tip-g4-terms",
                title: "Two instant ornament clues",
                caption: "Slash through the small note = acciaccatura; vertical line = lower mordent.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.g, .natural, 4), 2.0, highlighted: true, orn: .acciaccatura, label: "Slash"),
                        rest(2.0),
                        note(p(.g, .natural, 4), 2.0, highlighted: true, bar: true, orn: .lowerMordent, label: "Line = down"),
                        rest(2.0),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Slash = crushed grace note · line = lower mordent"
            )
        case "g4-context":
            return GuideVisualExample(
                id: "tip-g4-context",
                title: "Barline resets accidentals",
                caption: "G♯ carries through bar 1, then returns automatically to G♮ in bar 2.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("D_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.g, .sharp, 4), 2.0, acc: .sharp, highlighted: true, label: "♯ set"),
                        note(p(.g, .sharp, 4), 2.0, highlighted: true, label: "Still ♯"),
                        note(p(.g, .natural, 4), 4.0, highlighted: true, bar: true, label: "Reset ♮"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Temporary accidentals last until the barline"
            )

        // MARK: Grade 5
        case "major-keys-5":
            return GuideVisualExample(
                id: "tip-major-keys-5",
                title: "Six sharps = F♯ major",
                caption: "The 6th sharp raises E to E♯ — the leading note right below tonic F♯.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("F#_major"),
                    notes: [
                        note(p(.f, .sharp, 4), 2.0, highlighted: true, label: "6♯ = F♯"),
                        note(p(.e, .sharp, 5), 2.0, highlighted: true, label: "E♯"),
                    ],
                    tempoBPM: 84
                ),
                takeaway: "6♯ = F♯ major · 6♭ = G♭ major"
            )
        case "major-scales-5":
            return GuideVisualExample(
                id: "tip-major-scales-5",
                title: "Keep one of every letter",
                caption: "E♯ (leading note to F♯) and C♭ (degree 4 of G♭) prevent duplicate letters.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("F#_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.e, .sharp, 5), 2.0, acc: .sharp, highlighted: true, label: "E♯"),
                        note(p(.f, .sharp, 5), 2.0),
                        note(p(.c, .flat, 5), 2.0, acc: .flat, highlighted: true, bar: true, label: "C♭"),
                        note(p(.b, .flat, 4), 2.0, acc: .flat),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Spell by letter name, not keyboard colour"
            )
        case "minor-keys-5":
            return GuideVisualExample(
                id: "tip-minor-keys-5",
                title: "Down a minor 3rd",
                caption: "Drop from F♯5 to D♯5 under the same 6-sharp signature to find the relative minor.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("F#_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.f, .sharp, 5), 2.0),
                        note(p(.d, .sharp, 5), 2.0, highlighted: true, label: "−m3"),
                        chord([p(.d, .sharp, 4), p(.f, .sharp, 4), p(.a, .sharp, 4)], 4.0, highlighted: true, bar: true, label: "D♯ min"),
                    ],
                    tempoBPM: 84
                ),
                takeaway: "Relative minor sits 3 semitones below major"
            )
        case "minor-scales-5":
            return GuideVisualExample(
                id: "tip-minor-scales-5",
                title: "Double sharp C𝄪",
                caption: "Raising C♯ in D♯ harmonic minor must keep the letter C — never write D♮.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("D#_minor"),
                    notes: [
                        note(p(.a, .sharp, 4), 1.0),
                        note(p(.b, .natural, 4), 1.0),
                        note(p(.c, .doubleSharp, 5), 1.0, acc: .doubleSharp, highlighted: true, label: "C𝄪"),
                        note(p(.d, .sharp, 5), 1.0),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Write the 7 letters first → C𝄪 leads to D♯"
            )
        case "compound-intervals-5":
            return GuideVisualExample(
                id: "tip-compound-intervals-5",
                title: "Add 7 to convert up an octave",
                caption: "A major 3rd opened up by one octave becomes a major 10th (3 + 7 = 10).",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 4), 2.0),
                        note(p(.e, .natural, 4), 2.0, label: "M3"),
                        note(p(.c, .natural, 4), 2.0, bar: true),
                        note(p(.e, .natural, 5), 2.0, highlighted: true, label: "M10 (+7)"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Simple number + 7 = compound number (same quality)"
            )
        case "chord-inversions-5":
            return GuideVisualExample(
                id: "tip-chord-inversions-5",
                title: "Bass note sets a, b, or c",
                caption: "All three bars spell C–E–G; only the highlighted bass note changes the letter.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        chord([p(.e, .natural, 4), p(.g, .natural, 4)], 4.0, label: "Ia"),
                        chord([p(.g, .natural, 4), p(.c, .natural, 5)], 4.0, bar: true, label: "Ib"),
                        chord([p(.c, .natural, 4), p(.e, .natural, 4)], 4.0, bar: true, label: "Ic"),
                    ],
                    tempoBPM: 84,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.c, .natural, 3), 4.0, highlighted: true, label: "root"),
                        note(p(.e, .natural, 3), 4.0, highlighted: true, bar: true, label: "3rd"),
                        note(p(.g, .natural, 3), 4.0, highlighted: true, bar: true, label: "5th"),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Bass = root (a) · 3rd (b) · 5th (c)"
            )
        case "minor-inversions-5":
            return GuideVisualExample(
                id: "tip-minor-inversions-5",
                title: "Minor-key triad qualities",
                caption: "In A minor: I is minor, II is diminished (often IIb), and V is major (G♯).",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("A_minor"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        chord([p(.c, .natural, 4), p(.e, .natural, 4)], 4.0, label: "I"),
                        chord([p(.f, .natural, 4), p(.b, .natural, 4)], 4.0, highlighted: true, bar: true, label: "IIb"),
                        chord([p(.g, .sharp, 4), p(.b, .natural, 4)], 4.0, highlighted: true, bar: true, label: "V"),
                    ],
                    tempoBPM: 84,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.a, .natural, 2), 4.0, label: "min"),
                        note(p(.d, .natural, 3), 4.0, highlighted: true, bar: true, label: "dim"),
                        note(p(.e, .natural, 3), 4.0, highlighted: true, bar: true, label: "maj"),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "I & IV minor · II diminished · V major"
            )
        case "cadences-5":
            return GuideVisualExample(
                id: "tip-cadences-5",
                title: "Perfect vs plagal ending",
                caption: "Both finish on I — check the chord before to tell V–I from IV–I.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0, label: "V–I"),
                        chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0),
                        chord([p(.c, .natural, 5), p(.f, .natural, 5), p(.a, .natural, 5)], 2.0, highlighted: true, bar: true, label: "IV–I"),
                        chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0),
                    ],
                    tempoBPM: 80,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.g, .natural, 2), 2.0),
                        note(p(.c, .natural, 3), 2.0),
                        note(p(.f, .natural, 2), 2.0, highlighted: true, bar: true),
                        note(p(.c, .natural, 3), 2.0),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Ends on I: V→I = Perfect · IV→I = Plagal"
            )
        case "cadence-choice-5":
            return GuideVisualExample(
                id: "tip-cadence-choice-5",
                title: "Imperfect approaches to V",
                caption: "An imperfect cadence ends openly on V from I, II, or IV.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I–V"),
                        chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0),
                        chord([p(.d, .natural, 5), p(.f, .natural, 5), p(.a, .natural, 5)], 2.0, highlighted: true, bar: true, label: "II–V"),
                        chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0),
                    ],
                    tempoBPM: 80,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.c, .natural, 3), 2.0),
                        note(p(.g, .natural, 2), 2.0),
                        note(p(.d, .natural, 3), 2.0, highlighted: true, bar: true),
                        note(p(.g, .natural, 2), 2.0),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Write both chords first: I, II, or IV → V"
            )
        case "italian-expression-5":
            return GuideVisualExample(
                id: "tip-italian-expression-5",
                title: "Con + noun contrast",
                caption: "Compare sorrowful tenuto phrasing (con dolore) with lively energy (con spirito).",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("A_minor"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.a, .natural, 4), 1.0, art: .tenuto, dyn: "p", label: "con dolore"),
                        note(p(.b, .natural, 4), 1.0, art: .tenuto),
                        note(p(.c, .natural, 5), 1.0, art: .tenuto),
                        note(p(.b, .natural, 4), 1.0, art: .tenuto),
                        note(p(.e, .natural, 5), 1.0, highlighted: true, bar: true, art: .staccato, dyn: "f", label: "con spirito"),
                        note(p(.c, .natural, 5), 1.0, highlighted: true, art: .staccato),
                        note(p(.a, .natural, 4), 1.0, highlighted: true, art: .staccato),
                        note(p(.e, .natural, 4), 1.0, highlighted: true, art: .staccato),
                    ],
                    tempoBPM: 100
                ),
                takeaway: "con dolore = with sorrow · con spirito = with spirit"
            )
        case "italian-dynamics-5":
            return GuideVisualExample(
                id: "tip-italian-dynamics-5",
                title: "Fading to nothing (a niente)",
                caption: "Step down gradually from mp through p and pp to silence.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.e, .natural, 5), 1.0, dyn: "mp"),
                        note(p(.d, .natural, 5), 1.0, dyn: "p"),
                        note(p(.c, .natural, 5), 1.0, dyn: "pp"),
                        note(p(.b, .natural, 4), 1.0, highlighted: true, dyn: "ppp", label: "a niente"),
                    ],
                    tempoBPM: 76
                ),
                takeaway: "morendo · smorzando · perdendosi → silence"
            )
        case "german-terms-5":
            return GuideVisualExample(
                id: "tip-german-terms-5",
                title: "Speed & mood contrast",
                caption: "Slow gentle minims (Langsam) contrasted with lively accented crotchets (Lebhaft).",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.g, .natural, 4), 2.0, dyn: "p", label: "Langsam"),
                        note(p(.a, .natural, 4), 2.0),
                        note(p(.b, .natural, 4), 1.0, highlighted: true, bar: true, art: .accent, dyn: "f", label: "Lebhaft"),
                        note(p(.c, .natural, 5), 1.0, highlighted: true, art: .accent),
                        note(p(.d, .natural, 5), 1.0, highlighted: true, art: .accent),
                        note(p(.g, .natural, 5), 1.0, highlighted: true, art: .accent),
                    ],
                    tempoBPM: 100
                ),
                takeaway: "Group German terms: 5 speeds · 8 moods · 11 modifiers"
            )
        case "transposing-instruments-5":
            return GuideVisualExample(
                id: "tip-transposing-instruments-5",
                title: "Sounds lower → write higher",
                caption: "To sound Concert C5, write D5 for B♭ clarinet and G5 for horn in F.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 5), 2.0, label: "Concert"),
                        note(p(.d, .natural, 5), 2.0, highlighted: true, label: "B♭ (+M2)"),
                        note(p(.c, .natural, 5), 2.0, bar: true, label: "Concert"),
                        note(p(.g, .natural, 5), 2.0, highlighted: true, label: "F (+P5)"),
                    ],
                    tempoBPM: 88,
                    instrumentProgram: "clarinet"
                ),
                takeaway: "B♭ +M2 · A +m3 · F +P5 above concert pitch"
            )
        case "ornaments-to-sign-5":
            return GuideVisualExample(
                id: "tip-ornaments-to-sign-5",
                title: "Four ornament signs side by side",
                caption: "Match each visual shape directly to its ornament name.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.g, .natural, 4), 2.0, highlighted: true, orn: .upperMordent, label: "Mordent"),
                        note(p(.g, .natural, 4), 2.0, highlighted: true, bar: true, orn: .turn, label: "Turn"),
                        note(p(.g, .natural, 4), 2.0, highlighted: true, bar: true, orn: .trill, label: "Trill"),
                        note(p(.g, .natural, 4), 2.0, highlighted: true, bar: true, orn: .acciaccatura, label: "Grace"),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "3 notes = mordent · 4 = turn · long wobble = trill"
            )
        case "tenor-reading-5":
            return GuideVisualExample(
                id: "tip-tenor-reading-5",
                title: "Tenor line 4 anchor",
                caption: "Anchor on line 4 (Middle C) and step cleanly up or down.",
                stave: StaveScore(
                    clef: .tenor,
                    notes: [
                        note(p(.b, .natural, 3), 1.0),
                        note(p(.c, .natural, 4), 1.0, highlighted: true, label: "Line 4 = C4"),
                        note(p(.d, .natural, 4), 1.0),
                        note(p(.e, .natural, 4), 1.0),
                    ],
                    tempoBPM: 92
                ),
                takeaway: "Count from line 4 (Middle C), never from line 1"
            )
        case "tenor-keyed-5":
            return GuideVisualExample(
                id: "tip-tenor-keyed-5",
                title: "Keyed tenor sharps",
                caption: "Name the letter first, then read F♯ (line 2) and C♯ (space 4) from the key sig.",
                stave: StaveScore(
                    clef: .tenor,
                    keySignature: key("D_major"),
                    notes: [
                        note(p(.f, .sharp, 3), 1.0, highlighted: true, label: "F♯"),
                        note(p(.a, .natural, 3), 1.0),
                        note(p(.c, .sharp, 4), 1.0, highlighted: true, label: "C♯"),
                        note(p(.d, .natural, 4), 1.0),
                    ],
                    tempoBPM: 92
                ),
                takeaway: "Letter first, then apply sharp / flat / natural"
            )
        case "tenor-transposition-5":
            return GuideVisualExample(
                id: "tip-tenor-transposition-5",
                title: "Keep notes on the stave",
                caption: "C4–G4 sits right across the upper tenor lines with zero ledger lines.",
                stave: StaveScore(
                    clef: .tenor,
                    notes: [
                        note(p(.c, .natural, 4), 1.0, highlighted: true, label: "C4"),
                        note(p(.d, .natural, 4), 1.0),
                        note(p(.e, .natural, 4), 1.0),
                        note(p(.g, .natural, 4), 1.0),
                    ],
                    tempoBPM: 92
                ),
                takeaway: "Order low → high: bass, tenor, alto, treble"
            )
        case "metre-rewrite-5":
            return GuideVisualExample(
                id: "tip-metre-rewrite-5",
                title: "Duplet in compound 6/8",
                caption: "Beat 1 gains a dot; two equal quavers rewrite as a duplet.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(6, 8),
                    notes: [
                        note(p(.g, .natural, 4), 1.5, label: "Beat 1"),
                        note(p(.a, .natural, 4), 0.75, highlighted: true, tuplet: 2, label: "Duplet"),
                        note(p(.b, .natural, 4), 0.75, highlighted: true, tuplet: 2),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "Beat gains/loses a dot · 2 equal notes ↔ duplet"
            )
        case "irregular-time-5":
            return GuideVisualExample(
                id: "tip-irregular-time-5",
                title: "Beams show 2 + 2 + 3",
                caption: "Seven quavers reveal their accent grouping immediately through the beams.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(7, 8),
                    notes: [
                        note(p(.g, .natural, 4), 0.5, highlighted: true, label: "2"),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.b, .natural, 4), 0.5, highlighted: true, label: "2"),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.g, .natural, 4), 0.5, highlighted: true, label: "3"),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.b, .natural, 4), 0.5),
                    ],
                    tempoBPM: 120
                ),
                takeaway: "5 or 7 on top = irregular · read beam accents"
            )
        case "grouping-5":
            return GuideVisualExample(
                id: "tip-grouping-5",
                title: "Grouping 5/8 as 3 + 2",
                caption: "Three beamed quavers followed by two fix the strong beats cleanly.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(5, 8),
                    notes: [
                        note(p(.g, .natural, 4), 0.5, highlighted: true, label: "3"),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.b, .natural, 4), 0.5),
                        note(p(.c, .natural, 5), 0.5, highlighted: true, label: "2"),
                        note(p(.b, .natural, 4), 0.5),
                    ],
                    tempoBPM: 120
                ),
                takeaway: "Beams fix the accent pattern (3 + 2 vs 2 + 3)"
            )
        case "irregular-divisions-5":
            return GuideVisualExample(
                id: "tip-irregular-divisions-5",
                title: "Quintuplet replaces one beat",
                caption: "Five equal semiquavers under a bracket fill a single crotchet beat in 2/4.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(2, 4),
                    notes: [
                        note(p(.g, .natural, 4), 0.2, highlighted: true, tuplet: 5, label: "5 in 4"),
                        note(p(.a, .natural, 4), 0.2, highlighted: true, tuplet: 5),
                        note(p(.b, .natural, 4), 0.2, highlighted: true, tuplet: 5),
                        note(p(.c, .natural, 5), 0.2, highlighted: true, tuplet: 5),
                        note(p(.d, .natural, 5), 0.2, highlighted: true, tuplet: 5),
                        note(p(.c, .natural, 5), 1.0),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Bracket number = notes played in that beat"
            )
        case "satb-voice-5":
            return GuideVisualExample(
                id: "tip-satb-voice-5",
                title: "Four-part short score",
                caption: "Treble carries Soprano (up) & Alto (down); bass carries Tenor (up) & Bass (down).",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    notes: [chord([p(.e, .natural, 4), p(.c, .natural, 5)], 4.0, highlighted: true, label: "S / A")],
                    tempoBPM: 76,
                    secondaryClef: .bass,
                    secondaryNotes: [chord([p(.c, .natural, 3), p(.g, .natural, 3)], 4.0, highlighted: true, label: "T / B")],
                    grandStaffBrace: true
                ),
                takeaway: "Stave first, then stem direction (up = higher)"
            )
        case "instrument-clefs-5":
            return GuideVisualExample(
                id: "tip-instrument-clefs-5",
                title: "High cello in tenor clef",
                caption: "Cello, bassoon, and trombone switch to tenor clef as notes climb past C4.",
                stave: StaveScore(
                    clef: .tenor,
                    notes: [
                        note(p(.c, .natural, 4), 1.0, highlighted: true, label: "C4"),
                        note(p(.d, .natural, 4), 1.0),
                        note(p(.e, .natural, 4), 1.0),
                        note(p(.f, .natural, 4), 1.0),
                        note(p(.g, .natural, 4), 1.0, highlighted: true, label: "G4"),
                    ],
                    tempoBPM: 96,
                    instrumentProgram: "cello"
                ),
                takeaway: "Cello, bassoon & trombone move into tenor clef"
            )
        case "instruments-5":
            return GuideVisualExample(
                id: "tip-instruments-5",
                title: "Flute air-column timbre",
                caption: "Even made of metal, the flute vibrates an air column — so it is woodwind.",
                stave: StaveScore(
                    clef: .treble,
                    notes: [
                        note(p(.g, .natural, 5), 1.0, highlighted: true),
                        note(p(.a, .natural, 5), 1.0),
                        note(p(.b, .natural, 5), 1.0),
                        note(p(.c, .natural, 6), 1.0, highlighted: true),
                    ],
                    tempoBPM: 108,
                    instrumentProgram: "flute"
                ),
                takeaway: "What vibrates decides the instrument family"
            )
        case "music-in-context-5":
            return GuideVisualExample(
                id: "tip-music-in-context-5",
                title: "Five-step score scan",
                caption: "Clef (treble), key (G major), metre (3/4), bar numbers, and markings in order.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("G_major"),
                    timeSignature: TimeSignature(3, 4),
                    notes: [
                        note(p(.d, .natural, 5), 1.0, art: .staccato, dyn: "mf"),
                        note(p(.b, .natural, 4), 1.0, art: .staccato),
                        note(p(.g, .natural, 4), 1.0, art: .tenuto),
                        note(p(.a, .natural, 4), 1.0, bar: true),
                        note(p(.f, .sharp, 4), 1.0),
                        note(p(.g, .natural, 4), 1.0, highlighted: true, label: "Final"),
                    ],
                    tempoBPM: 100,
                    tempoText: "Moderato"
                ),
                takeaway: "Clef → key sig → time sig → bars → markings"
            )
        case "chromatic-key-deduction-5":
            return GuideVisualExample(
                id: "tip-chromatic-key-deduction-5",
                title: "Tenor clef's unique sharp layout",
                caption: "First sharp (F♯3, line 2) sits lower than second sharp (C♯4, space 4).",
                stave: StaveScore(
                    clef: .tenor,
                    keySignature: key("D_major"),
                    notes: [
                        note(p(.f, .sharp, 3), 2.0, highlighted: true, label: "1st ♯"),
                        note(p(.c, .sharp, 4), 2.0, highlighted: true, label: "2nd ♯"),
                    ],
                    tempoBPM: 84
                ),
                takeaway: "Collect all accidentals, then verify tonic & ♯7th"
            )
        case "melody-transposition-enharmonics-5":
            return GuideVisualExample(
                id: "tip-melody-transposition-enharmonics-5",
                title: "Double sharp & double flat",
                caption: "𝄪 raises a natural by 2 semitones; 𝄫 lowers a natural by 2 semitones.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.f, .natural, 4), 2.0),
                        note(p(.f, .doubleSharp, 4), 2.0, acc: .doubleSharp, highlighted: true, label: "+2 st"),
                        note(p(.b, .natural, 4), 2.0, bar: true),
                        note(p(.b, .doubleFlat, 4), 2.0, acc: .doubleFlat, highlighted: true, label: "−2 st"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "𝄪 = +2 semitones · 𝄫 = −2 semitones"
            )
        case "rhythm-beaming-barlines-5":
            return GuideVisualExample(
                id: "tip-rhythm-beaming-barlines-5",
                title: "Count beat units to place barlines",
                caption: "Three crotchet beats complete bar 1 cleanly before the barline into bar 2.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(3, 4),
                    notes: [
                        note(p(.g, .natural, 4), 1.0),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.b, .natural, 4), 0.5),
                        note(p(.c, .natural, 5), 1.0),
                        note(p(.b, .natural, 4), 1.5, highlighted: true, bar: true, label: "Bar 2"),
                        note(p(.a, .natural, 4), 0.5),
                        note(p(.g, .natural, 4), 1.0),
                    ],
                    tempoBPM: 96
                ),
                takeaway: "Sum every note in the bottom-number beat unit"
            )
        case "intervals-construction-5":
            return GuideVisualExample(
                id: "tip-intervals-construction-5",
                title: "Compound 10th & tritone",
                caption: "Add 7 for compound names (M3 → M10); lock letters to name Aug 4th.",
                stave: StaveScore(
                    clef: .treble,
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        note(p(.c, .natural, 4), 2.0),
                        note(p(.e, .natural, 5), 2.0, highlighted: true, label: "M10"),
                        note(p(.f, .natural, 4), 2.0, bar: true),
                        note(p(.b, .natural, 4), 2.0, highlighted: true, label: "Aug 4th"),
                    ],
                    tempoBPM: 88
                ),
                takeaway: "Simple + 7 = compound · lock letters before semitones"
            )
        case "chords-4part-melody-cadences-5":
            return GuideVisualExample(
                id: "tip-chords-4part-melody-cadences-5",
                title: "Only the bass note decides b or c",
                caption: "Drop octaves mentally: E in bass gives Ib; G in bass gives Ic.",
                stave: StaveScore(
                    clef: .treble,
                    keySignature: key("C_major"),
                    timeSignature: TimeSignature(4, 4),
                    notes: [
                        chord([p(.g, .natural, 4), p(.c, .natural, 5)], 4.0, label: "Ib"),
                        chord([p(.c, .natural, 4), p(.e, .natural, 4)], 4.0, bar: true, label: "Ic"),
                    ],
                    tempoBPM: 80,
                    secondaryClef: .bass,
                    secondaryNotes: [
                        note(p(.e, .natural, 3), 4.0, highlighted: true, label: "3rd"),
                        note(p(.g, .natural, 3), 4.0, highlighted: true, bar: true, label: "5th"),
                    ],
                    grandStaffBrace: true
                ),
                takeaway: "Check lowest bass note: root = a · 3rd = b · 5th = c"
            )
        default:
            if let first = examples(for: lesson).first {
                return first
            }
            return repertoireExample(
                id: "tip-\(lesson.id)",
                title: "Exam tip excerpt",
                caption: "Scan clef, key signature, metre, and highlighted notes.",
                takeaway: "Read left to right before answering",
                excerptIndex: 0
            )
        }
    }
}
