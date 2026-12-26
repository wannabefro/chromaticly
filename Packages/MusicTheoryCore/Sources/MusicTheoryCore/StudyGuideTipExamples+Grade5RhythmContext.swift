import Foundation

extension StudyGuideExamples {
    static func grade5RhythmContextTipExample(for lesson: Grade5Lesson) -> GuideVisualExample {
        switch lesson.id {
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
