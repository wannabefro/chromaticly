import Foundation

extension StudyGuideExamples {
    static func grade5HarmonyExamples(for lessonID: String) -> [GuideVisualExample]? {
        switch lessonID {
        // MARK: Grade 5 — Keys & Scales (uncombined!)
        case "major-keys-5":
            return [
                GuideVisualExample(id: "g5mk-fs", title: "F♯ major (6♯)", caption: "Count six sharps: F♯, C♯, G♯, D♯, A♯, and E♯.", stave: scaleScore(key: key("F#_major"), form: .major), takeaway: "6 sharps = F♯ major"),
                GuideVisualExample(id: "g5mk-gb", title: "G♭ major (6♭)", caption: "Count six flats: B♭, E♭, A♭, D♭, G♭, and C♭.", stave: scaleScore(key: key("Gb_major"), form: .major), takeaway: "6 flats = G♭ major"),
                GuideVisualExample(id: "g5mk-ten", title: "F♯ major in tenor clef", caption: "Sharps start low on tenor line 2 (F♯3), never the top space.", stave: StaveScore(clef: .tenor, keySignature: key("F#_major"), notes: [note(p(.f, .sharp, 3), 2.0, highlighted: true, label: "1st ♯"), note(p(.e, .sharp, 4), 2.0, highlighted: true, label: "6th ♯")], tempoBPM: 84), takeaway: "Always check clef layout for 6♯"),
            ]
        case "major-scales-5":
            return [
                GuideVisualExample(id: "g5msc-fs", title: "F♯ major ascending", caption: "Uses E♯ (never F♮) so every letter F–G–A–B–C–D–E appears once.", stave: scaleScore(key: key("F#_major"), form: .major), takeaway: "Degree 7 is E♯ (enharmonic to F)"),
                GuideVisualExample(id: "g5msc-gb", title: "G♭ major ascending", caption: "Uses C♭ (never B♮) so every letter G–A–B–C–D–E–F appears once.", stave: scaleScore(key: key("Gb_major"), form: .major), takeaway: "Degree 4 is C♭ (enharmonic to B)"),
                GuideVisualExample(id: "g5msc-bas", title: "G♭ major (bass clef)", caption: "Same 6-flat spelling cleanly engraved from bottom-line G♭2 upward.", stave: scaleScore(key: key("Gb_major"), clef: .bass, form: .major, tonicOctave: 2), takeaway: "Spell letters first in every clef"),
            ]
        case "minor-keys-5":
            return [
                GuideVisualExample(id: "g5mk-ds", title: "D♯ minor (6♯)", caption: "Relative minor of F♯ major (a minor 3rd lower), shown harmonically.", stave: scaleScore(key: key("D#_minor"), form: .harmonicMinor), takeaway: "D♯ minor shares F♯ major's 6♯"),
                GuideVisualExample(id: "g5mk-eb", title: "E♭ minor (6♭)", caption: "Relative minor of G♭ major (a minor 3rd lower), shown harmonically.", stave: scaleScore(key: key("Eb_minor"), form: .harmonicMinor), takeaway: "E♭ minor shares G♭ major's 6♭"),
                GuideVisualExample(id: "g5mk-cmp", title: "Enharmonic tonic pair", caption: "D♯4 and E♭4 share one piano key under opposite key signatures.", stave: StaveScore(clef: .treble, notes: [note(p(.d, .sharp, 4), 2.0, acc: .sharp, highlighted: true, label: "6♯"), note(p(.e, .flat, 4), 2.0, acc: .flat, highlighted: true, label: "6♭")], tempoBPM: 84), takeaway: "Same sound, 6♯ vs 6♭ spelling"),
            ]
        case "minor-scales-5":
            return [
                GuideVisualExample(id: "g5ms-ds", title: "D♯ harmonic minor", caption: "Raising the 7th degree (C♯) creates the double sharp C𝄪!", stave: scaleScore(key: key("D#_minor"), form: .harmonicMinor), takeaway: "Raised 7th = C𝄪 (never D♮)"),
                GuideVisualExample(id: "g5ms-ebup", title: "E♭ melodic (up)", caption: "Raises both the 6th (C♮) and 7th (D♮) degrees ascending.", stave: scaleScore(key: key("Eb_minor"), form: .melodicMinorAscending), takeaway: "Ascending: C♮ and D♮"),
                GuideVisualExample(id: "g5ms-ebdn", title: "E♭ melodic (down)", caption: "Lowers back to the 6-flat key signature (D♭ and C♭) descending.", stave: scaleScore(key: key("Eb_minor"), form: .melodicMinorDescending), takeaway: "Descending: D♭ and C♭"),
            ]
        case "chromatic-key-deduction-5":
            return [
                GuideVisualExample(id: "g5ck-ten", title: "Tenor 6♯ layout", caption: "In tenor clef, sharps start low on the 2nd line (F♯), never the top space.", stave: StaveScore(clef: .tenor, keySignature: key("F#_major"), notes: [note(p(.f, .sharp, 3), highlighted: true)], tempoBPM: 80), takeaway: "F♯ sits on tenor line 2"),
                GuideVisualExample(id: "g5ck-chr", title: "C chromatic scale", caption: "Ascending in semitones using sharps (max 2 notes per letter).", stave: chromaticScaleScore(startingOn: p(.c, .natural, 4)), takeaway: "12 semitones, max 2 per letter"),
                GuideVisualExample(id: "g5ck-un", title: "Unkeyed E major", caption: "Explicit F♯, C♯, G♯, D♯ ending on E immediately reveal E major.", stave: StaveScore(clef: .treble, notes: [note(p(.e, .natural, 4), 1.0), note(p(.f, .sharp, 4), 1.0, acc: .sharp), note(p(.g, .sharp, 4), 1.0, acc: .sharp), note(p(.b, .natural, 4), 1.0), note(p(.c, .sharp, 5), 1.0, acc: .sharp, bar: true), note(p(.d, .sharp, 5), 1.0, acc: .sharp), note(p(.e, .natural, 5), 2.0)], tempoBPM: 108), takeaway: "4 sharps + tonic E = E major"),
            ]

        // MARK: Grade 5 — Intervals
        case "compound-intervals-5":
            return [
                GuideVisualExample(id: "g5ci-10", title: "Major 10th (C4 → E5)", caption: "Simple Major 3rd + octave (3 + 7 = 10).", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0), note(p(.e, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "Compound M3rd = Major 10th"),
                GuideVisualExample(id: "g5ci-9", title: "Major 9th (C4 → D5)", caption: "Simple Major 2nd + octave (2 + 7 = 9).", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "Compound M2nd = Major 9th"),
                GuideVisualExample(id: "g5ci-12", title: "Perfect 12th (G3 → D5, alto)", caption: "Simple Perfect 5th + octave (5 + 7 = 12) read from alto line 3 = C4.", stave: StaveScore(clef: .alto, notes: [note(p(.g, .natural, 3), 2.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "Compound P5th = Perfect 12th"),
            ]
        case "intervals-construction-5":
            return [
                GuideVisualExample(id: "g5ic-a4", title: "Aug 4th above F4", caption: "F–G–A–B = 4 letters. F major has B♭ (P4), raise 1 st → B♮4.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .natural, 4), 2.0), note(p(.b, .natural, 4), 2.0, acc: .natural, highlighted: true)], tempoBPM: 88), takeaway: "F4 → B♮4 (6 semitones)"),
                GuideVisualExample(id: "g5ic-m6", title: "Min 6th below D5", caption: "6 letters down → F. F major's 6th is D (M6); raise bottom note → F♯4.", stave: StaveScore(clef: .treble, notes: [note(p(.d, .natural, 5), 2.0), note(p(.f, .sharp, 4), 2.0, acc: .sharp, highlighted: true)], tempoBPM: 88), takeaway: "D5 down to F♯4 (8 semitones)"),
                GuideVisualExample(id: "g5ic-10", title: "Maj 10th above G2 (bass)", caption: "10 − 7 = Maj 3rd above G (B), shifted up an octave → B3.", stave: StaveScore(clef: .bass, notes: [note(p(.g, .natural, 2), 2.0), note(p(.b, .natural, 3), 2.0, highlighted: true)], tempoBPM: 88), takeaway: "Add 7 after spelling the simple interval"),
            ]

        // MARK: Grade 5 — Chords & Cadences (uncombined!)
        case "chord-inversions-5":
            return [
                GuideVisualExample(id: "g5ch-ia", title: "Ia (Root position)", caption: "Root C sits in the bass under E and G.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], label: "Ia")], tempoBPM: 72), takeaway: "Bass = root → a"),
                GuideVisualExample(id: "g5ch-ib", title: "Ib (1st inversion)", caption: "The 3rd (E) sits in the bass under G and C.", stave: StaveScore(clef: .treble, notes: [chord([p(.e, .natural, 4), p(.g, .natural, 4), p(.c, .natural, 5)], label: "Ib")], tempoBPM: 72), takeaway: "Bass = 3rd → b"),
                GuideVisualExample(id: "g5ch-ic", title: "Ic (2nd inversion)", caption: "The 5th (G) sits in the bass under C and E.", stave: StaveScore(clef: .treble, notes: [chord([p(.g, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], label: "Ic")], tempoBPM: 72), takeaway: "Bass = 5th → c"),
            ]
        case "minor-inversions-5":
            return [
                GuideVisualExample(id: "g5mc-i", title: "I in A minor (minor)", caption: "A – C – E stacks a minor 3rd + major 3rd.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], label: "Ia")], tempoBPM: 72), takeaway: "I and IV are minor"),
                GuideVisualExample(id: "g5mc-ii", title: "IIb in A minor (dim)", caption: "B – D – F is diminished (two minor 3rds); D sits in the bass.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.d, .natural, 4), p(.f, .natural, 4), p(.b, .natural, 4)], highlighted: true, label: "IIb")], tempoBPM: 72), takeaway: "II is diminished in minor keys"),
                GuideVisualExample(id: "g5mc-v", title: "V in A minor (major)", caption: "Raised leading note G♯ turns E – G♯ – B into a major triad.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.e, .natural, 4), p(.g, .sharp, 4), p(.b, .natural, 4)], highlighted: true, label: "Va")], tempoBPM: 72), takeaway: "V is major (raised 7th)"),
            ]
        case "cadences-5":
            return [
                GuideVisualExample(id: "g5cd-p", title: "Perfect (V – I)", caption: "Dominant resolves home to tonic — a musical full stop.", stave: StaveScore(clef: .treble, notes: [chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0, label: "V"), chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.g, .natural, 2), 2.0), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "V – I = Perfect cadence"),
                GuideVisualExample(id: "g5cd-pl", title: "Plagal (IV – I)", caption: "The gentle 'Amen' ending arriving from the subdominant.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 5), p(.f, .natural, 5), p(.a, .natural, 5)], 2.0, label: "IV"), chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.f, .natural, 2), 2.0), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "IV – I = Plagal cadence"),
                GuideVisualExample(id: "g5cd-im", title: "Imperfect (II – V)", caption: "Approached from I, II, or IV and ending openly on V.", stave: StaveScore(clef: .treble, notes: [chord([p(.d, .natural, 5), p(.f, .natural, 5), p(.a, .natural, 5)], 2.0, label: "II"), chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0, label: "V")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.d, .natural, 3), 2.0), note(p(.g, .natural, 2), 2.0)], grandStaffBrace: true), takeaway: "I/II/IV → V = Imperfect"),
            ]
        case "cadence-choice-5":
            return [
                GuideVisualExample(id: "g5cc-p", title: "Supplying V for Perfect", caption: "In G major, finishing on G requires dominant D–F♯–A beforehand.", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.d, .natural, 4), p(.f, .sharp, 4), p(.a, .natural, 4)], 2.0, highlighted: true, label: "? = V"), chord([p(.g, .natural, 4), p(.b, .natural, 4), p(.d, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.d, .natural, 3), 2.0, highlighted: true), note(p(.g, .natural, 2), 2.0)], grandStaffBrace: true), takeaway: "Ending on I? Pick V for Perfect"),
                GuideVisualExample(id: "g5cc-pl", title: "Supplying IV for Plagal", caption: "In F major, arriving on F from B♭–D–F creates the plagal cadence.", stave: StaveScore(clef: .treble, keySignature: key("F_major"), notes: [chord([p(.b, .flat, 4), p(.d, .natural, 5), p(.f, .natural, 5)], 2.0, highlighted: true, label: "? = IV"), chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.f, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.b, .flat, 2), 2.0, highlighted: true), note(p(.f, .natural, 2), 2.0)], grandStaffBrace: true), takeaway: "Ending on I? Pick IV for Plagal"),
                GuideVisualExample(id: "g5cc-im", title: "Finishing on V (minor)", caption: "In A minor, an imperfect cadence ends on major V (with raised G♯).", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], 2.0, label: "I"), chord([p(.e, .natural, 4), p(.g, .sharp, 4), p(.b, .natural, 4)], 2.0, highlighted: true, label: "? = V")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.a, .natural, 2), 2.0), note(p(.e, .natural, 2), 2.0, highlighted: true)], grandStaffBrace: true), takeaway: "Raise the 7th when building minor V"),
            ]
        case "chords-4part-melody-cadences-5":
            return [
                GuideVisualExample(id: "g54p-ib", title: "4-part Ib in G major", caption: "Drop octave doublings to leave G–B–D; B in the bass gives first inversion (Ib).", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.d, .natural, 4), p(.g, .natural, 4)], 4.0)], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.b, .natural, 2), p(.g, .natural, 3)], 4.0, label: "Ib")], grandStaffBrace: true), takeaway: "Drop octaves, check bass → Ib"),
                GuideVisualExample(id: "g54p-pl", title: "Plagal melody (IV – I)", caption: "Subdominant settles home to tonic under a descending stepwise melody.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 5), p(.a, .natural, 4), p(.f, .natural, 5)], 2.0, label: "IV"), chord([p(.c, .natural, 5), p(.g, .natural, 4), p(.e, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.f, .natural, 2), 2.0), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "IV – I = Plagal cadence"),
                GuideVisualExample(id: "g54p-64", title: "Cadential 6/4 (Ic–V–I)", caption: "Second-inversion tonic steps cleanly into V, then resolves home to I.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 1.5, label: "Ic"), chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 1.5, label: "V"), chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.g, .natural, 2), 1.5), note(p(.g, .natural, 2), 1.5), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "Ic – V – I uses bass 5 – 5 – 1"),
            ]
        default:
            return nil
        }
    }
}
