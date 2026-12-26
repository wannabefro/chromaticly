import Foundation

extension StudyGuideExamples {
    static func grades1To4Examples(for lessonID: String) -> [GuideVisualExample]? {
        switch lessonID {
        // MARK: Grade 1
        case "g1-keys-scales":
            return [
                GuideVisualExample(id: "g1ks-c", title: "C major", caption: "All white keys: semitones sit between degrees 3–4 and 7–8.", stave: scaleScore(key: key("C_major"), form: .major), takeaway: "C major: 0 sharps, 0 flats"),
                GuideVisualExample(id: "g1ks-g", title: "G major", caption: "One sharp (F♯) keeps the semitone cleanly between degrees 7–8.", stave: scaleScore(key: key("G_major"), form: .major), takeaway: "G major: 1 sharp (F♯)"),
                GuideVisualExample(id: "g1ks-d", title: "D major", caption: "Two sharps (F♯, C♯) keep semitones at 3–4 and 7–8.", stave: scaleScore(key: key("D_major"), form: .major), takeaway: "D major: 2 sharps (F♯, C♯)"),
                GuideVisualExample(id: "g1ks-f", title: "F major", caption: "One flat (B♭) keeps the semitone cleanly between degrees 3–4.", stave: scaleScore(key: key("F_major"), form: .major), takeaway: "F major: 1 flat (B♭)"),
            ]
        case "g1-pitch":
            return [
                GuideVisualExample(id: "g1p-treble", title: "Treble lines", caption: "Five treble lines read E4 – G4 – B4 – D5 – F5 from bottom to top.", stave: StaveScore(clef: .treble, notes: [note(p(.e, .natural, 4)), note(p(.g, .natural, 4), highlighted: true), note(p(.b, .natural, 4)), note(p(.d, .natural, 5)), note(p(.f, .natural, 5))], tempoBPM: 420), takeaway: "Treble clef curls around G4 (line 2)"),
                GuideVisualExample(id: "g1p-bass", title: "Bass lines", caption: "Five bass lines read G2 – B2 – D3 – F3 – A3 from bottom to top.", stave: StaveScore(clef: .bass, notes: [note(p(.g, .natural, 2)), note(p(.b, .natural, 2)), note(p(.d, .natural, 3)), note(p(.f, .natural, 3), highlighted: true), note(p(.a, .natural, 3))], tempoBPM: 420), takeaway: "Bass clef dots bracket F3 (line 4)"),
                GuideVisualExample(id: "g1p-c4", title: "Middle C (C4)", caption: "One ledger line below treble equals one ledger line above bass.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), highlighted: true)], tempoBPM: 80, secondaryClef: .bass, secondaryNotes: [note(p(.c, .natural, 4), highlighted: true)], grandStaffBrace: true), takeaway: "Both staves show the exact same pitch: C4"),
            ]
        case "g1-rhythm":
            return [
                GuideVisualExample(id: "g1r-vals", title: "Crotchet beats", caption: "One bar of 4/4 showing minim (2), crotchet (1), and two quavers (½ + ½).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 2.0), note(p(.a, .natural, 4), 1.0), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5)], tempoBPM: 96), takeaway: "2 + 1 + ½ + ½ = 4 crotchet beats"),
                GuideVisualExample(id: "g1r-rest", title: "Completing 4/4", caption: "Minim (2) + crotchet (1) leaves beat 4 for a single crotchet rest.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 2.0), note(p(.g, .natural, 4), 1.0), rest(1.0)], tempoBPM: 96), takeaway: "Add a crotchet rest on beat 4"),
                GuideVisualExample(id: "g1r-dot", title: "Dotted minim", caption: "In 3/4, a dotted minim lasts 2 + 1 = 3 full beats.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.c, .natural, 5), 3.0), note(p(.g, .natural, 4), 1.0, bar: true), note(p(.a, .natural, 4), 1.0), note(p(.b, .natural, 4), 1.0)], tempoBPM: 96), takeaway: "A dot adds half the note's value"),
            ]
        case "g1-intervals":
            return [
                GuideVisualExample(id: "g1i-5", title: "5th (C4 → G4)", caption: "Count C(1)–D(2)–E(3)–F(4)–G(5). Line to line always gives an odd number.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0), note(p(.g, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "5th (odd: line to line)"),
                GuideVisualExample(id: "g1i-4", title: "4th (F4 → B♭4)", caption: "Count F(1)–G(2)–A(3)–B♭(4). Space to line always gives an even number.", stave: StaveScore(clef: .treble, keySignature: key("F_major"), notes: [note(p(.f, .natural, 4), 2.0), note(p(.b, .flat, 4), 2.0)], tempoBPM: 88), takeaway: "4th (even: space to line)"),
                GuideVisualExample(id: "g1i-8", title: "Octave (G2 → G3, bass)", caption: "Eight letter names upward from bottom-line G2 in bass clef.", stave: StaveScore(clef: .bass, keySignature: key("G_major"), notes: [note(p(.g, .natural, 2), 2.0), note(p(.g, .natural, 3), 2.0)], tempoBPM: 88), takeaway: "Octave (8th) works identically in bass clef"),
            ]
        case "g1-chords":
            return [
                GuideVisualExample(id: "g1c-c", title: "C major triad", caption: "Degrees 1, 3, and 5 sit on three adjacent lines or spaces.", stave: StaveScore(clef: .treble, keySignature: key("C_major"), notes: [chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "C – E – G (root = C)"),
                GuideVisualExample(id: "g1c-g", title: "G major triad (bass)", caption: "Bottom note G2 names the triad cleanly in bass clef too.", stave: StaveScore(clef: .bass, keySignature: key("G_major"), notes: [chord([p(.g, .natural, 2), p(.b, .natural, 2), p(.d, .natural, 3)], 4.0)], tempoBPM: 72), takeaway: "G – B – D (root = G)"),
                GuideVisualExample(id: "g1c-d", title: "D major triad", caption: "Carry F♯ from the key signature into the middle note.", stave: StaveScore(clef: .treble, keySignature: key("D_major"), notes: [chord([p(.d, .natural, 4), p(.f, .sharp, 4), p(.a, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "D – F♯ – A (root = D)"),
            ]
        case "g1-terms":
            return [
                GuideVisualExample(id: "g1t-tie", title: "Tie (same pitch)", caption: "Joins two identical notes into one sustained sound (1 + 1 = 2 beats).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, tied: true), note(p(.g, .natural, 4), 1.0), note(p(.a, .natural, 4), 2.0)], tempoBPM: 92), takeaway: "Same pitch = tie (hold together)"),
                GuideVisualExample(id: "g1t-art", title: "Articulation signs", caption: "Staccato dot (short), accent (strong), tenuto (full value), pause (hold).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, art: .staccato), note(p(.a, .natural, 4), 1.0, art: .accent), note(p(.b, .natural, 4), 1.0, art: .tenuto), note(p(.c, .natural, 5), 1.0, art: .fermata)], tempoBPM: 88), takeaway: "Dot = short · > = accent · arch+dot = pause"),
                GuideVisualExample(id: "g1t-dyn", title: "Dynamic ladder", caption: "Climb steadily from very soft (pp) through mp and mf to loud (f).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.c, .natural, 5), 1.0, dyn: "pp"), note(p(.d, .natural, 5), 1.0, dyn: "mp"), note(p(.e, .natural, 5), 1.0, dyn: "mf"), note(p(.g, .natural, 5), 1.0, dyn: "f")], tempoBPM: 84, tempoText: "Moderato"), takeaway: "pp < p < mp < mf < f < ff"),
            ]
        case "g1-context":
            return [
                repertoireExample(id: "g1x-1", title: "Bar scan", caption: "Read clef (treble), key (G major, 1♯), and time signature (3/4) first.", takeaway: "Final note G confirms G major", excerptIndex: 0),
                repertoireExample(id: "g1x-2", title: "C major in 4/4", caption: "Notice how open noteheads and rests stand out cleanly against quavers.", takeaway: "Scan bar numbers above the stave", excerptIndex: 1),
                repertoireExample(id: "g1x-3", title: "Spotting rests & ties", caption: "Trace every dynamic shift and held note from bar 1 through bar 4.", takeaway: "Check ties before picking the longest note", excerptIndex: 10),
            ]

        // MARK: Grade 2
        case "g2-keys-scales":
            return [
                GuideVisualExample(id: "g2ks-a", title: "A major (3♯)", caption: "Full ascending scale with F♯, C♯, and G♯ in the key signature.", stave: scaleScore(key: key("A_major"), form: .major), takeaway: "A major: F♯, C♯, G♯"),
                GuideVisualExample(id: "g2ks-eb", title: "E♭ major (3♭)", caption: "Full ascending scale with B♭, E♭, and A♭ in the key signature.", stave: scaleScore(key: key("Eb_major"), form: .major), takeaway: "E♭ major: B♭, E♭, A♭"),
                GuideVisualExample(id: "g2ks-am", title: "A harmonic minor", caption: "Shares C major's key signature (0♯/♭), with raised 7th G♯ written in the music.", stave: scaleScore(key: key("A_minor"), form: .harmonicMinor), takeaway: "Harmonic minor raises degree 7 (G♯)"),
            ]
        case "g2-pitch":
            return [
                GuideVisualExample(id: "g2p-hi", title: "High treble ledgers", caption: "G5 sits on top; A5 sits on ledger line 1; C6 sits on ledger line 2.", stave: StaveScore(clef: .treble, notes: [note(p(.g, .natural, 5), 2.0), note(p(.a, .natural, 5), 2.0), note(p(.b, .natural, 5), 2.0), note(p(.c, .natural, 6), 2.0, highlighted: true)], tempoBPM: 180), takeaway: "2nd ledger line above treble = C6"),
                GuideVisualExample(id: "g2p-lo", title: "Low bass ledgers", caption: "E2 sits on ledger line 1 below bass; C2 sits on ledger line 2 below.", stave: StaveScore(clef: .bass, notes: [note(p(.f, .natural, 2), 2.0), note(p(.e, .natural, 2), 2.0), note(p(.d, .natural, 2), 2.0), note(p(.c, .natural, 2), 2.0, highlighted: true)], tempoBPM: 180), takeaway: "2nd ledger line below bass = C2"),
                GuideVisualExample(id: "g2p-acc", title: "Accidental reset", caption: "F♯ stays sharp until the barline; the natural cancels it mid-bar.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.f, .sharp, 4), 1.0, acc: .sharp), note(p(.g, .natural, 4), 1.0), note(p(.f, .natural, 4), 1.0, acc: .natural, highlighted: true), note(p(.f, .natural, 4), 1.0)], tempoBPM: 96), takeaway: "Barlines cancel temporary accidentals"),
            ]
        case "g2-rhythm":
            return [
                GuideVisualExample(id: "g2r-trip", title: "Quaver triplet", caption: "Three triplet quavers take the exact time of two ordinary quavers (1 beat).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.g, .natural, 4), 1.0/3.0, tuplet: 3), note(p(.a, .natural, 4), 1.0/3.0, tuplet: 3), note(p(.b, .natural, 4), 1.0/3.0, tuplet: 3), note(p(.c, .natural, 5), 1.0)], tempoBPM: 88), takeaway: "3 in the time of 2 = 1 crotchet"),
                GuideVisualExample(id: "g2r-dot", title: "Dotted quaver pair", caption: "Dotted quaver (¾) + semiquaver (¼) equals 1 crotchet beat.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.a, .natural, 4), 0.75), note(p(.b, .natural, 4), 0.25), note(p(.c, .natural, 5), 1.0)], tempoBPM: 92), takeaway: "¾ + ¼ = 1 full beat"),
                GuideVisualExample(id: "g2r-cut", title: "Cut common time (¢)", caption: "2/2 counts two brisk minim beats per bar.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 2, style: .cutTime), notes: [note(p(.g, .natural, 4), 2.0), note(p(.c, .natural, 5), 2.0)], tempoBPM: 120), takeaway: "¢ = 2/2 (two minim beats)"),
            ]
        case "g2-intervals":
            return [
                GuideVisualExample(id: "g2i-4", title: "4th in A major", caption: "A(1)–B(2)–C♯(3)–D(4) = 4th.", stave: StaveScore(clef: .treble, keySignature: key("A_major"), notes: [note(p(.a, .natural, 4), 2.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "A → D = 4th"),
                GuideVisualExample(id: "g2i-6", title: "6th in B♭ major", caption: "B♭(1)–C–D–E♭–F–G(6) = 6th.", stave: StaveScore(clef: .treble, keySignature: key("Bb_major"), notes: [note(p(.b, .flat, 4), 2.0), note(p(.g, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "B♭ → G = 6th"),
                GuideVisualExample(id: "g2i-7", title: "7th in E♭ major (bass)", caption: "E♭(1)–F–G–A♭–B♭–C–D(7) = 7th measured cleanly in bass clef.", stave: StaveScore(clef: .bass, keySignature: key("Eb_major"), notes: [note(p(.e, .flat, 3), 2.0), note(p(.d, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "E♭ → D = 7th"),
            ]
        case "g2-chords":
            return [
                GuideVisualExample(id: "g2c-am", title: "A minor triad", caption: "Minor 3rd (A → C = 3 st) gives the warm minor colour.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], 4.0)], tempoBPM: 72), takeaway: "A – C – E (never uses G♯)"),
                GuideVisualExample(id: "g2c-dm", title: "D minor triad", caption: "B♭ in the key signature keeps F natural (3 semitones above D).", stave: StaveScore(clef: .treble, keySignature: key("D_minor"), notes: [chord([p(.d, .natural, 4), p(.f, .natural, 4), p(.a, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "D – F – A (compare D–F♯–A major)"),
                GuideVisualExample(id: "g2c-em", title: "E minor triad (bass)", caption: "Shares G major's F♯ key signature, yet stacks E – G – B.", stave: StaveScore(clef: .bass, keySignature: key("E_minor"), notes: [chord([p(.e, .natural, 2), p(.g, .natural, 2), p(.b, .natural, 2)], 4.0)], tempoBPM: 72), takeaway: "E – G – B (root = E)"),
            ]
        case "g2-terms":
            return [
                GuideVisualExample(id: "g2t-marks", title: "Tenuto vs marcato", caption: "Tenuto (line) holds full value; marcato (^) gives a crisp strong accent.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.g, .natural, 4), 1.0, art: .tenuto), note(p(.a, .natural, 4), 1.0, art: .marcato), note(p(.g, .natural, 4), 1.0, art: .staccato)], tempoBPM: 88), takeaway: "Line = hold · ^ = marcato · dot = short"),
                GuideVisualExample(id: "g2t-cut", title: "Alla breve (¢)", caption: "Cut common time equals 2/2 — two minim beats in a bar.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 2, style: .cutTime), notes: [note(p(.c, .natural, 5), 2.0), note(p(.g, .natural, 4), 2.0)], tempoBPM: 118), takeaway: "¢ = two minim beats per bar"),
                GuideVisualExample(id: "g2t-fp", title: "Fortepiano (fp)", caption: "Strike loudly then drop immediately to soft — ideal for dramatic entries.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.c, .natural, 5), 2.0, art: .accent, dyn: "fp"), note(p(.b, .natural, 4), 1.0, dyn: "p"), note(p(.a, .natural, 4), 1.0)], tempoBPM: 96, tempoText: "Alla marcia"), takeaway: "fp = loud, then immediately soft"),
            ]
        case "g2-context":
            return [
                repertoireExample(id: "g2x-1", title: "Checking major vs minor", caption: "Look at the final note and any raised 7th accidental.", takeaway: "Key sig + ending note confirm the key", excerptIndex: 2),
                repertoireExample(id: "g2x-2", title: "Scanning beats", caption: "Compare simple 2/4, 3/4, and 3/8 bar lengths cleanly.", takeaway: "Count beat units carefully per bar", excerptIndex: 3),
                repertoireExample(id: "g2x-3", title: "Minor phrasing in context", caption: "Watch how raised leading notes resolve upward to the tonic.", takeaway: "A raised 7th signals minor harmony", excerptIndex: 11),
            ]

        // MARK: Grade 3
        case "g3-keys-scales":
            return [
                GuideVisualExample(id: "g3ks-harm", title: "C♯ harmonic minor", caption: "4♯ key signature plus raised 7th (B♯) both ascending and descending.", stave: scaleScore(key: key("C#_minor"), form: .harmonicMinor), takeaway: "Raised 7th = B♯"),
                GuideVisualExample(id: "g3ks-mup", title: "C♯ melodic (up)", caption: "Raises both the 6th (A♯) and 7th (B♯) going up.", stave: scaleScore(key: key("C#_minor"), form: .melodicMinorAscending), takeaway: "Ascending raises 6th & 7th"),
                GuideVisualExample(id: "g3ks-mdn", title: "C♯ melodic (down)", caption: "Restores B♮ and A♮ from the key signature going down.", stave: scaleScore(key: key("C#_minor"), form: .melodicMinorDescending), takeaway: "Descending follows key signature"),
            ]
        case "g3-pitch":
            return [
                GuideVisualExample(id: "g3p-c4", title: "Same pitch: C4", caption: "Middle C sits 1 ledger below treble and 1 ledger above bass.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), highlighted: true)], tempoBPM: 80, secondaryClef: .bass, secondaryNotes: [note(p(.c, .natural, 4), highlighted: true)], grandStaffBrace: true), takeaway: "Name note + octave before rewriting"),
                GuideVisualExample(id: "g3p-oct", title: "A3 → A4 (+1 octave)", caption: "Top line bass (A3) shifts up one octave to treble space 2 (A4).", stave: StaveScore(clef: .treble, notes: [note(p(.a, .natural, 4), highlighted: true)], tempoBPM: 80, secondaryClef: .bass, secondaryNotes: [note(p(.a, .natural, 3))], grandStaffBrace: true), takeaway: "A4 sounds 1 octave above A3"),
                GuideVisualExample(id: "g3p-dn", title: "E5 → E4 (−1 octave)", caption: "Treble top space E5 lowers an octave onto bass ledger-line space above C4.", stave: StaveScore(clef: .treble, notes: [note(p(.e, .natural, 5))], tempoBPM: 80, secondaryClef: .bass, secondaryNotes: [note(p(.e, .natural, 4), highlighted: true)], grandStaffBrace: true), takeaway: "Use C4 as the bridge for every shift"),
            ]
        case "g3-rhythm":
            return [
                GuideVisualExample(id: "g3r-68", title: "6/8 (compound duple)", caption: "Six quavers beam cleanly in 2 groups of 3 (two dotted-crotchet beats).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 112), takeaway: "6/8 = 3 + 3 (2 dotted beats)"),
                GuideVisualExample(id: "g3r-34", title: "Compare 3/4", caption: "Same six quavers beamed 2 + 2 + 2 (three plain crotchet beats).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 112), takeaway: "3/4 = 2 + 2 + 2 (3 simple beats)"),
                GuideVisualExample(id: "g3r-ana", title: "Anacrusis (upbeat) in 9/8", caption: "One upbeat quaver enters before the first full compound-triple bar.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(9, 8), notes: [note(p(.g, .natural, 4), 0.5, highlighted: true, label: "Upbeat"), note(p(.c, .natural, 5), 1.5, bar: true), note(p(.b, .natural, 4), 1.5), note(p(.a, .natural, 4), 1.5)], tempoBPM: 108), takeaway: "Upbeat borrows its time from the final bar"),
            ]
        case "g3-intervals":
            return [
                GuideVisualExample(id: "g3i-m3", title: "Minor 3rd (E → G)", caption: "3 letters, 3 semitones — characteristic minor interval.", stave: StaveScore(clef: .treble, keySignature: key("E_minor"), notes: [note(p(.e, .natural, 4), 2.0), note(p(.g, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Minor 3rd = 3 semitones"),
                GuideVisualExample(id: "g3i-p5", title: "Perfect 5th (A♭ → E♭)", caption: "5 letters, 7 semitones — belongs to the perfect family.", stave: StaveScore(clef: .treble, keySignature: key("Ab_major"), notes: [note(p(.a, .flat, 4), 2.0), note(p(.e, .flat, 5), 2.0)], tempoBPM: 88), takeaway: "Perfect 5th = 7 semitones"),
                GuideVisualExample(id: "g3i-M6", title: "Major 6th (C → A, bass)", caption: "6 letters, 9 semitones — checked accurately in bass clef.", stave: StaveScore(clef: .bass, notes: [note(p(.c, .natural, 3), 2.0), note(p(.a, .natural, 3), 2.0)], tempoBPM: 88), takeaway: "Major 6th = 9 semitones"),
            ]
        case "g3-chords":
            return [
                GuideVisualExample(id: "g3c-e", title: "E major triad (4♯)", caption: "E – G♯ – B has 4 semitones from E to G♯.", stave: StaveScore(clef: .treble, keySignature: key("E_major"), notes: [chord([p(.e, .natural, 4), p(.g, .sharp, 4), p(.b, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "Major 3rd = major triad"),
                GuideVisualExample(id: "g3c-csm", title: "C♯ minor triad (4♯)", caption: "Same 4♯ key signature, yet C♯ → E is 3 semitones.", stave: StaveScore(clef: .treble, keySignature: key("C#_minor"), notes: [chord([p(.c, .sharp, 4), p(.e, .natural, 4), p(.g, .sharp, 4)], 4.0)], tempoBPM: 72), takeaway: "Relative pair share key sig"),
                GuideVisualExample(id: "g3c-fm", title: "F minor triad (4♭, bass)", caption: "A♭ keeps the 3rd minor inside F – A♭ – C.", stave: StaveScore(clef: .bass, keySignature: key("F_minor"), notes: [chord([p(.f, .natural, 2), p(.a, .flat, 2), p(.c, .natural, 3)], 4.0)], tempoBPM: 72), takeaway: "F – A♭ – C (root = F)"),
            ]
        case "g3-terms":
            return [
                GuideVisualExample(id: "g3t-dyn", title: "Subito & sforzando", caption: "Sudden dynamic shifts demand instant contrast.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.c, .natural, 5), 2.0, art: .accent, dyn: "sfz"), note(p(.b, .natural, 4), 1.0, dyn: "p"), note(p(.c, .natural, 5), 1.0)], tempoBPM: 92), takeaway: "sfz = sudden force · sub. = suddenly"),
                GuideVisualExample(id: "g3t-art", title: "Expressive phrase", caption: "Smooth cantabile line contrasting with crisp staccato.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.e, .natural, 4), 1.0, art: .tenuto), note(p(.g, .natural, 4), 1.0, art: .tenuto), note(p(.c, .natural, 5), 1.0, art: .staccato)], tempoBPM: 96), takeaway: "Check articulation on every beat"),
                GuideVisualExample(id: "g3t-cal", title: "Calando fade", caption: "Softens gradually while relaxing the speed slightly toward the cadence.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, dyn: "mf"), note(p(.f, .natural, 4), 1.0, dyn: "p"), note(p(.e, .natural, 4), 2.0, art: .fermata, dyn: "pp")], tempoBPM: 76, tempoText: "Calando"), takeaway: "Calando = softer AND slightly slower"),
            ]
        case "g3-context":
            return [
                repertoireExample(id: "g3x-1", title: "Compound excerpt", caption: "Beaming in 3s immediately tells you the pulse feels compound.", takeaway: "Divide top number by 3 for beats", excerptIndex: 4),
                repertoireExample(id: "g3x-2", title: "Minor key clues", caption: "Spot raised accidentals confirming minor tonality.", takeaway: "Check bar numbers before comparing", excerptIndex: 5),
                repertoireExample(id: "g3x-3", title: "Tracking bass register", caption: "Read clef changes and bar numbers together cleanly.", takeaway: "Check bass line anchors before intervals", excerptIndex: 12),
            ]

        // MARK: Grade 4
        case "g4-keys-scales":
            return [
                GuideVisualExample(id: "g4ks-b", title: "B major (5♯)", caption: "Full ascending scale with F♯, C♯, G♯, D♯, and A♯.", stave: scaleScore(key: key("B_major"), form: .major, tonicOctave: 3), takeaway: "B major: 5 sharps"),
                GuideVisualExample(id: "g4ks-gsm", title: "G♯ harmonic minor", caption: "Raising the 7th (F♯) produces double sharp F𝄪!", stave: scaleScore(key: key("G#_minor"), form: .harmonicMinor), takeaway: "Leading note = F𝄪"),
                GuideVisualExample(id: "g4ks-chr", title: "D chromatic scale", caption: "Every step is 1 semitone with at most two notes per letter name.", stave: chromaticScaleScore(startingOn: p(.d, .natural, 4)), takeaway: "Max 2 consecutive notes per letter"),
            ]
        case "g4-pitch":
            return [
                GuideVisualExample(id: "g4p-alto", title: "Alto clef lines", caption: "Five alto lines read F3 – A3 – C4 – E4 – G4 (Middle C on line 3).", stave: StaveScore(clef: .alto, notes: [note(p(.f, .natural, 3)), note(p(.a, .natural, 3)), note(p(.c, .natural, 4), highlighted: true), note(p(.e, .natural, 4)), note(p(.g, .natural, 4))], tempoBPM: 420), takeaway: "Alto line 3 = Middle C (C4)"),
                GuideVisualExample(id: "g4p-enh", title: "Double accidentals", caption: "F𝄪 sounds like G♮; B𝄫 sounds like A♮.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .doubleSharp, 4), 2.0, acc: .doubleSharp), note(p(.g, .natural, 4), 2.0, acc: .natural), note(p(.b, .doubleFlat, 4), 2.0, acc: .doubleFlat), note(p(.a, .natural, 4), 2.0, acc: .natural)], tempoBPM: 88), takeaway: "𝄪 = +2 semitones · 𝄫 = −2 semitones"),
                GuideVisualExample(id: "g4p-pair", title: "Alto ↔ treble C4", caption: "Middle C sits on line 3 in alto and one ledger line below treble.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), highlighted: true)], tempoBPM: 80, secondaryClef: .alto, secondaryNotes: [note(p(.c, .natural, 4), highlighted: true)], grandStaffBrace: true), takeaway: "Line 3 in alto = 1 ledger below treble"),
            ]
        case "g4-rhythm":
            return [
                GuideVisualExample(id: "g4r-dup", title: "Quaver duplet in 6/8", caption: "Two duplet quavers share the exact time of three normal quavers.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.75, tuplet: 2), note(p(.b, .natural, 4), 0.75, tuplet: 2), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 96), takeaway: "Duplet = 2 in the time of 3"),
                GuideVisualExample(id: "g4r-64", title: "6/4 (dotted minim beats)", caption: "One dotted minim fills half the bar; a dotted minim rest completes it.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 4), notes: [note(p(.g, .natural, 4), 3.0), rest(3.0)], tempoBPM: 108), takeaway: "6/4 = 2 dotted-minim beats"),
                GuideVisualExample(id: "g4r-dd", title: "Double-dotted minim", caption: "A double-dotted minim (2 + 1 + ½ = 3½) pairs with a quaver to fill 4/4.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 3.5, highlighted: true), note(p(.a, .natural, 4), 0.5)], tempoBPM: 92), takeaway: "Double dot = 1¾× the plain value"),
            ]
        case "g4-intervals":
            return [
                GuideVisualExample(id: "g4i-a4", title: "Augmented 4th (F → B)", caption: "4 letters; F major has B♭ (P4 = 5 st), so B♮ (6 st) is Augmented.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .natural, 4), 2.0), note(p(.b, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Aug 4th = 6 semitones"),
                GuideVisualExample(id: "g4i-d5", title: "Diminished 5th (B → F)", caption: "5 letters; B major has F♯ (P5 = 7 st), so F♮ (6 st) is Diminished.", stave: StaveScore(clef: .treble, notes: [note(p(.b, .natural, 3), 2.0), note(p(.f, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Dim 5th = 6 semitones (different letters!)"),
                GuideVisualExample(id: "g4i-alto", title: "Aug 2nd in alto clef", caption: "F♮ → G♯ inside A harmonic minor spans 2 letters and 3 semitones.", stave: StaveScore(clef: .alto, keySignature: key("A_minor"), notes: [note(p(.f, .natural, 3), 2.0), note(p(.g, .sharp, 3), 2.0, acc: .sharp, highlighted: true)], tempoBPM: 88), takeaway: "Count alto line 3 = C4 first"),
            ]
        case "g4-chords":
            return [
                GuideVisualExample(id: "g4c-g", title: "I, IV, V in G major", caption: "Primary triads on scale degrees 1 (G), 4 (C), and 5 (D).", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.g, .natural, 4), p(.b, .natural, 4), p(.d, .natural, 5)], 2.0, label: "I"), chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], 2.0, label: "IV"), chord([p(.d, .natural, 4), p(.f, .sharp, 4), p(.a, .natural, 4)], 2.0, label: "V")], tempoBPM: 76), takeaway: "Primary triads: I, IV, V"),
                GuideVisualExample(id: "g4c-am", title: "V in A minor", caption: "Raise the 7th (G♯) so chord V becomes major and pulls home to I.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.e, .natural, 4), p(.g, .sharp, 4), p(.b, .natural, 4)], 2.0, highlighted: true, label: "V"), chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], 2.0, label: "I")], tempoBPM: 76), takeaway: "V in minor raises its 3rd (G♯)"),
                GuideVisualExample(id: "g4c-db", title: "I, IV, V in D♭ major", caption: "Five flats shape every primary triad cleanly in bass clef.", stave: StaveScore(clef: .bass, keySignature: key("Db_major"), notes: [chord([p(.d, .flat, 3), p(.f, .natural, 3), p(.a, .flat, 3)], 2.0, label: "I"), chord([p(.g, .flat, 2), p(.b, .flat, 2), p(.d, .flat, 3)], 2.0, label: "IV"), chord([p(.a, .flat, 2), p(.c, .natural, 3), p(.e, .flat, 3)], 2.0, label: "V")], tempoBPM: 76), takeaway: "Apply every flat from the signature"),
            ]
        case "g4-terms":
            return [
                GuideVisualExample(id: "g4t-tr", title: "Trill & turn", caption: "Ornament signs abbreviate rapid decorative melodic figures.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 2.0, orn: .trill), note(p(.a, .natural, 4), 2.0, orn: .turn)], tempoBPM: 88), takeaway: "tr = trill · ~ = turn"),
                GuideVisualExample(id: "g4t-mord", title: "Upper & lower mordents", caption: "A vertical line through the mordent dips down to the lower neighbour.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 2.0, orn: .upperMordent), note(p(.g, .natural, 4), 2.0, orn: .lowerMordent)], tempoBPM: 88), takeaway: "Slash = lower mordent"),
                GuideVisualExample(id: "g4t-gr", title: "Acciaccatura vs appoggiatura", caption: "Slashed grace note is crushed fast; unslashed leans on the beat for half the main note.", stave: StaveScore(clef: .treble, notes: [note(p(.a, .natural, 4), 0.16), note(p(.g, .natural, 4), 1.2), note(p(.a, .natural, 4), 0.75, bar: true), note(p(.g, .natural, 4), 0.75)], tempoBPM: 132), takeaway: "Slash = crushed · no slash = on the beat"),
            ]
        case "g4-context":
            return [
                repertoireExample(id: "g4x-1", title: "Alto-clef excerpt", caption: "Anchor Middle C on line 3 before measuring any interval.", takeaway: "Apply key sig to BOTH notes", excerptIndex: 6),
                repertoireExample(id: "g4x-2", title: "Harmonic & melodic detail", caption: "Combine key signature, compound metre, and markings in one pass.", takeaway: "Read from clef rightwards", excerptIndex: 7),
                repertoireExample(id: "g4x-3", title: "Accidentals across bars", caption: "Remember barlines reset temporary accidentals unless tied across.", takeaway: "Re-check earlier bar accidentals", excerptIndex: 13),
            ]
        default:
            return nil
        }
    }
}
