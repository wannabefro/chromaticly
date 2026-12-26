import Foundation

extension StudyGuideExamples {
    static func grade4And5HarmonyTipExample(for lesson: Grade5Lesson) -> GuideVisualExample {
        switch lesson.id {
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
        default:
            return grade5RhythmContextTipExample(for: lesson)
        }
    }
}
