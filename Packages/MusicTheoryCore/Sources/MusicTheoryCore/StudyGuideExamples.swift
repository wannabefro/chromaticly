import Foundation

/// A bespoke, playable teaching example displayed inside a Study Guide (`MicroLessonView`).
public struct GuideVisualExample: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let caption: String
    public let stave: StaveScore
    public let takeaway: String

    public init(id: String, title: String, caption: String, stave: StaveScore, takeaway: String) {
        self.id = id
        self.title = title
        self.caption = caption
        self.stave = stave
        self.takeaway = takeaway
    }
}

public enum StudyGuideScaleForm: Sendable {
    case major
    case harmonicMinor
    case melodicMinorAscending
    case melodicMinorDescending
}

/// Curated conservatory teaching staves for every Grade 1–5 Study Guide (zero quiz-hiding stubs).
public enum StudyGuideExamples {
    private static func key(_ id: String) -> KeySignature {
        KeySignature.from(id: id) ?? KeySignature(tonic: .c, mode: .major, accidentalsCount: 0)
    }

    private static func p(_ letter: NoteLetter, _ acc: Accidental = .natural, _ oct: Int) -> Pitch {
        Pitch(letter: letter, accidental: acc, octave: oct)
    }

    private static func note(
        _ pitch: Pitch,
        _ dur: Double = 4.0,
        acc: Accidental? = nil,
        highlighted: Bool = false,
        bar: Bool = false,
        art: StaveArticulation? = nil,
        orn: StaveOrnament? = nil,
        tied: Bool = false,
        tuplet: Int? = nil,
        dyn: String? = nil,
        label: String? = nil
    ) -> StaveNote {
        StaveNote(
            pitches: [pitch],
            duration: dur,
            isRest: false,
            printedAccidental: acc,
            isHighlighted: highlighted,
            barlineBefore: bar,
            ornament: orn,
            articulation: art,
            annotation: label,
            tupletNumber: tuplet,
            tiedToNext: tied,
            dynamicMark: dyn
        )
    }

    private static func rest(_ dur: Double, bar: Bool = false) -> StaveNote {
        StaveNote(pitches: [], duration: dur, isRest: true, barlineBefore: bar)
    }

    private static func chord(
        _ pitches: [Pitch],
        _ dur: Double = 4.0,
        highlighted: Bool = false,
        bar: Bool = false,
        label: String? = nil
    ) -> StaveNote {
        StaveNote(pitches: pitches, duration: dur, isHighlighted: highlighted, barlineBefore: bar, annotation: label)
    }

    /// Builds a full 8-note engraved scale (tempo 420 BPM on semibreves ≈ 0.57s/note).
    public static func scaleScore(
        key keySig: KeySignature,
        clef: Clef = .treble,
        form: StudyGuideScaleForm,
        tonicOctave: Int = 4,
        showKeySignature: Bool = true
    ) -> StaveScore {
        let descending = (form == .melodicMinorDescending)
        let degrees = descending ? [8, 7, 6, 5, 4, 3, 2, 1] : [1, 2, 3, 4, 5, 6, 7, 8]
        let notes: [StaveNote] = degrees.map { deg in
            let isRaised: Bool = switch form {
            case .major, .melodicMinorDescending: false
            case .harmonicMinor: deg == 7
            case .melodicMinorAscending: deg == 6 || deg == 7
            }
            let pitch = keySig.pitch(ofDegree: deg, tonicOctave: tonicOctave, raised: isRaised)
            let printed: Accidental? = {
                if isRaised { return pitch.accidental }
                if form == .melodicMinorDescending && (deg == 6 || deg == 7) {
                    return pitch.accidental
                }
                return nil
            }()
            let highlight = isRaised || (form == .major && (deg == 4 || deg == 7) && abs(keySig.accidentalsCount) == 6)
            return StaveNote(
                pitches: [pitch],
                duration: 4.0,
                printedAccidental: printed,
                isHighlighted: highlight
            )
        }
        return StaveScore(
            clef: clef,
            keySignature: showKeySignature ? keySig : nil,
            notes: notes,
            tempoBPM: 420
        )
    }

    /// Builds a 2-system ascending or descending chromatic scale (13 notes) so accidentals never crowd.
    public static func chromaticScaleScore(startingOn start: Pitch, descending: Bool = false) -> StaveScore {
        let ascOffsets: [(NoteLetter, Accidental, Int)] = [
            (.c, .natural, 0), (.c, .sharp, 0), (.d, .natural, 0), (.d, .sharp, 0),
            (.e, .natural, 0), (.f, .natural, 0), (.f, .sharp, 0), (.g, .natural, 0),
            (.g, .sharp, 0), (.a, .natural, 0), (.a, .sharp, 0), (.b, .natural, 0), (.c, .natural, 1),
        ]
        let descOffsets: [(NoteLetter, Accidental, Int)] = [
            (.c, .natural, 1), (.b, .natural, 0), (.b, .flat, 0), (.a, .natural, 0),
            (.a, .flat, 0), (.g, .natural, 0), (.g, .flat, 0), (.f, .natural, 0),
            (.e, .natural, 0), (.e, .flat, 0), (.d, .natural, 0), (.d, .flat, 0), (.c, .natural, 0),
        ]
        let baseSteps = descending ? descOffsets : ascOffsets
        let shift = start.midiNumber - Pitch(letter: .c, octave: start.octave).midiNumber
        let notes: [StaveNote] = baseSteps.enumerated().map { idx, tuple in
            let template = Pitch(letter: tuple.0, accidental: tuple.1, octave: start.octave + tuple.2)
            let targetMidi = template.midiNumber + (shift == 0 ? 0 : (descending ? shift - 12 : shift))
            let resolved: Pitch = if shift == 0 {
                template
            } else {
                Pitch.spelled(midi: targetMidi, onDiatonicStep: template.diatonicStep + (start.letter.diatonicIndex - NoteLetter.c.diatonicIndex), allowDouble: false) ?? template
            }
            return StaveNote(
                pitches: [resolved],
                duration: 1.0,
                printedAccidental: resolved.accidental,
                barlineBefore: idx == 7
            )
        }
        return StaveScore(clef: .treble, notes: notes, tempoBPM: 160, systemBreakBar: 2)
    }

    private static func repertoireExample(id: String, title: String, caption: String, takeaway: String, excerptIndex: Int) -> GuideVisualExample {
        let excerpts = ClassicalRepertoire.excerpts
        let ex = excerpts[excerptIndex % excerpts.count]
        return GuideVisualExample(
            id: id,
            title: title,
            caption: "\(ex.attribution) — \(caption)",
            stave: StaveScore(
                clef: ex.clef,
                keySignature: ex.key,
                timeSignature: ex.timeSignature,
                notes: ex.notes,
                tempoBPM: 112,
                tempoText: ex.tempoText,
                dynamicMark: ex.dynamicMark,
                systemBreakBar: 3
            ),
            takeaway: takeaway
        )
    }

    public static func examples(for lesson: Grade5Lesson) -> [GuideVisualExample] {
        switch lesson.id {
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
                GuideVisualExample(id: "g1i-8", title: "Octave (C4 → C5)", caption: "Eight letter names from C up to the next C.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0), note(p(.c, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "Octave (8th)"),
            ]
        case "g1-chords":
            return [
                GuideVisualExample(id: "g1c-c", title: "C major triad", caption: "Degrees 1, 3, and 5 sit on three adjacent lines or spaces.", stave: StaveScore(clef: .treble, keySignature: key("C_major"), notes: [chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "C – E – G (root = C)"),
                GuideVisualExample(id: "g1c-g", title: "G major triad", caption: "Bottom note G names the triad; B and D stack neatly above.", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.g, .natural, 4), p(.b, .natural, 4), p(.d, .natural, 5)], 4.0)], tempoBPM: 72), takeaway: "G – B – D (root = G)"),
                GuideVisualExample(id: "g1c-d", title: "D major triad", caption: "Carry F♯ from the key signature into the middle note.", stave: StaveScore(clef: .treble, keySignature: key("D_major"), notes: [chord([p(.d, .natural, 4), p(.f, .sharp, 4), p(.a, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "D – F♯ – A (root = D)"),
            ]
        case "g1-terms":
            return [
                GuideVisualExample(id: "g1t-tie", title: "Tie (same pitch)", caption: "Joins two identical notes into one sustained sound (1 + 1 = 2 beats).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, tied: true), note(p(.g, .natural, 4), 1.0), note(p(.a, .natural, 4), 2.0)], tempoBPM: 92), takeaway: "Same pitch = tie (hold together)"),
                GuideVisualExample(id: "g1t-art", title: "Articulation signs", caption: "Staccato dot (short), accent (strong), tenuto (full value), pause (hold).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, art: .staccato), note(p(.a, .natural, 4), 1.0, art: .accent), note(p(.b, .natural, 4), 1.0, art: .tenuto), note(p(.c, .natural, 5), 1.0, art: .fermata)], tempoBPM: 88), takeaway: "Dot = short · > = accent · arch+dot = pause"),
            ]
        case "g1-context":
            return [
                repertoireExample(id: "g1x-1", title: "Bar scan", caption: "Read clef (treble), key (G major, 1♯), and time signature (3/4) first.", takeaway: "Final note G confirms G major", excerptIndex: 0),
                repertoireExample(id: "g1x-2", title: "C major in 4/4", caption: "Notice how open noteheads and rests stand out cleanly against quavers.", takeaway: "Scan bar numbers above the stave", excerptIndex: 1),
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
                GuideVisualExample(id: "g2i-7", title: "7th in E♭ major", caption: "E♭(1)–F–G–A♭–B♭–C–D(7) = 7th.", stave: StaveScore(clef: .treble, keySignature: key("Eb_major"), notes: [note(p(.e, .flat, 4), 2.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "E♭ → D = 7th"),
            ]
        case "g2-chords":
            return [
                GuideVisualExample(id: "g2c-am", title: "A minor triad", caption: "Minor 3rd (A → C = 3 st) gives the warm minor colour.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], 4.0)], tempoBPM: 72), takeaway: "A – C – E (never uses G♯)"),
                GuideVisualExample(id: "g2c-dm", title: "D minor triad", caption: "B♭ in the key signature keeps F natural (3 semitones above D).", stave: StaveScore(clef: .treble, keySignature: key("D_minor"), notes: [chord([p(.d, .natural, 4), p(.f, .natural, 4), p(.a, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "D – F – A (compare D–F♯–A major)"),
                GuideVisualExample(id: "g2c-em", title: "E minor triad", caption: "Shares G major's F♯ key signature, yet stacks E – G – B.", stave: StaveScore(clef: .treble, keySignature: key("E_minor"), notes: [chord([p(.e, .natural, 4), p(.g, .natural, 4), p(.b, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "E – G – B (root = E)"),
            ]
        case "g2-terms":
            return [
                GuideVisualExample(id: "g2t-marks", title: "Tenuto vs marcato", caption: "Tenuto (line) holds full value; marcato (^) gives a crisp strong accent.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.g, .natural, 4), 1.0, art: .tenuto), note(p(.a, .natural, 4), 1.0, art: .marcato), note(p(.g, .natural, 4), 1.0, art: .staccato)], tempoBPM: 88), takeaway: "Line = hold · ^ = marcato · dot = short"),
                GuideVisualExample(id: "g2t-cut", title: "Alla breve (¢)", caption: "Cut common time equals 2/2 — two minim beats in a bar.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 2, style: .cutTime), notes: [note(p(.c, .natural, 5), 2.0), note(p(.g, .natural, 4), 2.0)], tempoBPM: 118), takeaway: "¢ = two minim beats per bar"),
            ]
        case "g2-context":
            return [
                repertoireExample(id: "g2x-1", title: "Checking major vs minor", caption: "Look at the final note and any raised 7th accidental.", takeaway: "Key sig + ending note confirm the key", excerptIndex: 2),
                repertoireExample(id: "g2x-2", title: "Scanning beats", caption: "Compare simple 2/4, 3/4, and 3/8 bar lengths cleanly.", takeaway: "Count beat units carefully per bar", excerptIndex: 3),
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
            ]
        case "g3-rhythm":
            return [
                GuideVisualExample(id: "g3r-68", title: "6/8 (compound duple)", caption: "Six quavers beam cleanly in 2 groups of 3 (two dotted-crotchet beats).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 112), takeaway: "6/8 = 3 + 3 (2 dotted beats)"),
                GuideVisualExample(id: "g3r-34", title: "Compare 3/4", caption: "Same six quavers beamed 2 + 2 + 2 (three plain crotchet beats).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 112), takeaway: "3/4 = 2 + 2 + 2 (3 simple beats)"),
            ]
        case "g3-intervals":
            return [
                GuideVisualExample(id: "g3i-m3", title: "Minor 3rd (E → G)", caption: "3 letters, 3 semitones — characteristic minor interval.", stave: StaveScore(clef: .treble, keySignature: key("E_minor"), notes: [note(p(.e, .natural, 4), 2.0), note(p(.g, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Minor 3rd = 3 semitones"),
                GuideVisualExample(id: "g3i-p5", title: "Perfect 5th (A♭ → E♭)", caption: "5 letters, 7 semitones — belongs to the perfect family.", stave: StaveScore(clef: .treble, keySignature: key("Ab_major"), notes: [note(p(.a, .flat, 4), 2.0), note(p(.e, .flat, 5), 2.0)], tempoBPM: 88), takeaway: "Perfect 5th = 7 semitones"),
                GuideVisualExample(id: "g3i-M6", title: "Major 6th (C → A)", caption: "6 letters, 9 semitones — belongs to the major/minor family.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0), note(p(.a, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Major 6th = 9 semitones"),
            ]
        case "g3-chords":
            return [
                GuideVisualExample(id: "g3c-e", title: "E major triad (4♯)", caption: "E – G♯ – B has 4 semitones from E to G♯.", stave: StaveScore(clef: .treble, keySignature: key("E_major"), notes: [chord([p(.e, .natural, 4), p(.g, .sharp, 4), p(.b, .natural, 4)], 4.0)], tempoBPM: 72), takeaway: "Major 3rd = major triad"),
                GuideVisualExample(id: "g3c-csm", title: "C♯ minor triad (4♯)", caption: "Same 4♯ key signature, yet C♯ → E is 3 semitones.", stave: StaveScore(clef: .treble, keySignature: key("C#_minor"), notes: [chord([p(.c, .sharp, 4), p(.e, .natural, 4), p(.g, .sharp, 4)], 4.0)], tempoBPM: 72), takeaway: "Relative pair share key sig"),
                GuideVisualExample(id: "g3c-fm", title: "F minor triad (4♭)", caption: "A♭ keeps the 3rd minor inside F – A♭ – C.", stave: StaveScore(clef: .treble, keySignature: key("F_minor"), notes: [chord([p(.f, .natural, 4), p(.a, .flat, 4), p(.c, .natural, 5)], 4.0)], tempoBPM: 72), takeaway: "F – A♭ – C (root = F)"),
            ]
        case "g3-terms":
            return [
                GuideVisualExample(id: "g3t-dyn", title: "Subito & sforzando", caption: "Sudden dynamic shifts demand instant contrast.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.c, .natural, 5), 2.0, art: .accent, dyn: "sfz"), note(p(.b, .natural, 4), 1.0, dyn: "p"), note(p(.c, .natural, 5), 1.0)], tempoBPM: 92), takeaway: "sfz = sudden force · sub. = suddenly"),
                GuideVisualExample(id: "g3t-art", title: "Expressive phrase", caption: "Smooth cantabile line contrasting with crisp staccato.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.e, .natural, 4), 1.0, art: .tenuto), note(p(.g, .natural, 4), 1.0, art: .tenuto), note(p(.c, .natural, 5), 1.0, art: .staccato)], tempoBPM: 96), takeaway: "Check articulation on every beat"),
            ]
        case "g3-context":
            return [
                repertoireExample(id: "g3x-1", title: "Compound excerpt", caption: "Beaming in 3s immediately tells you the pulse feels compound.", takeaway: "Divide top number by 3 for beats", excerptIndex: 4),
                repertoireExample(id: "g3x-2", title: "Minor key clues", caption: "Spot raised accidentals confirming minor tonality.", takeaway: "Check bar numbers before comparing", excerptIndex: 5),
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
            ]
        case "g4-rhythm":
            return [
                GuideVisualExample(id: "g4r-dup", title: "Quaver duplet in 6/8", caption: "Two duplet quavers share the exact time of three normal quavers.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.75, tuplet: 2), note(p(.b, .natural, 4), 0.75, tuplet: 2), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 96), takeaway: "Duplet = 2 in the time of 3"),
                GuideVisualExample(id: "g4r-64", title: "6/4 (dotted minim beats)", caption: "One dotted minim fills half the bar; a dotted minim rest completes it.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 4), notes: [note(p(.g, .natural, 4), 3.0), rest(3.0)], tempoBPM: 108), takeaway: "6/4 = 2 dotted-minim beats"),
            ]
        case "g4-intervals":
            return [
                GuideVisualExample(id: "g4i-a4", title: "Augmented 4th (F → B)", caption: "4 letters; F major has B♭ (P4 = 5 st), so B♮ (6 st) is Augmented.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .natural, 4), 2.0), note(p(.b, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Aug 4th = 6 semitones"),
                GuideVisualExample(id: "g4i-d5", title: "Diminished 5th (B → F)", caption: "5 letters; B major has F♯ (P5 = 7 st), so F♮ (6 st) is Diminished.", stave: StaveScore(clef: .treble, notes: [note(p(.b, .natural, 3), 2.0), note(p(.f, .natural, 4), 2.0)], tempoBPM: 88), takeaway: "Dim 5th = 6 semitones (different letters!)"),
            ]
        case "g4-chords":
            return [
                GuideVisualExample(id: "g4c-g", title: "I, IV, V in G major", caption: "Primary triads on scale degrees 1 (G), 4 (C), and 5 (D).", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.g, .natural, 4), p(.b, .natural, 4), p(.d, .natural, 5)], 2.0, label: "I"), chord([p(.c, .natural, 4), p(.e, .natural, 4), p(.g, .natural, 4)], 2.0, label: "IV"), chord([p(.d, .natural, 4), p(.f, .sharp, 4), p(.a, .natural, 4)], 2.0, label: "V")], tempoBPM: 76), takeaway: "Primary triads: I, IV, V"),
                GuideVisualExample(id: "g4c-am", title: "V in A minor", caption: "Raise the 7th (G♯) so chord V becomes major and pulls home to I.", stave: StaveScore(clef: .treble, keySignature: key("A_minor"), notes: [chord([p(.e, .natural, 4), p(.g, .sharp, 4), p(.b, .natural, 4)], 2.0, highlighted: true, label: "V"), chord([p(.a, .natural, 4), p(.c, .natural, 5), p(.e, .natural, 5)], 2.0, label: "I")], tempoBPM: 76), takeaway: "V in minor raises its 3rd (G♯)"),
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
            ]

        // MARK: Grade 5 — Keys & Scales
        case "major-keys-5", "major-scales-5":
            return [
                GuideVisualExample(id: "g5m-fs", title: "F♯ major (6♯)", caption: "Full ascending scale: F♯ – G♯ – A♯ – B – C♯ – D♯ – E♯ – F♯.", stave: scaleScore(key: key("F#_major"), form: .major), takeaway: "6 sharps (ends on E♯)"),
                GuideVisualExample(id: "g5m-gb", title: "G♭ major (6♭)", caption: "Same piano keys spelled with flats: G♭ – A♭ – B♭ – C♭ – D♭ – E♭ – F – G♭.", stave: scaleScore(key: key("Gb_major"), form: .major), takeaway: "6 flats (includes C♭)"),
            ]
        case "minor-keys-5":
            return [
                GuideVisualExample(id: "g5mk-ds", title: "D♯ minor (6♯)", caption: "Relative minor of F♯ major (a minor 3rd lower), shown here harmonically.", stave: scaleScore(key: key("D#_minor"), form: .harmonicMinor), takeaway: "D♯ minor shares F♯ major's 6♯"),
                GuideVisualExample(id: "g5mk-eb", title: "E♭ minor (6♭)", caption: "Relative minor of G♭ major (a minor 3rd lower), shown here harmonically.", stave: scaleScore(key: key("Eb_minor"), form: .harmonicMinor), takeaway: "E♭ minor shares G♭ major's 6♭"),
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
                GuideVisualExample(id: "g5ci-12", title: "Perfect 12th (G3 → D5)", caption: "Simple Perfect 5th + octave (5 + 7 = 12).", stave: StaveScore(clef: .treble, notes: [note(p(.g, .natural, 3), 2.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 88), takeaway: "Compound P5th = Perfect 12th"),
            ]
        case "intervals-construction-5":
            return [
                GuideVisualExample(id: "g5ic-a4", title: "Aug 4th above F4", caption: "F–G–A–B = 4 letters. F major has B♭ (P4), raise 1 st → B♮4.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .natural, 4), 2.0), note(p(.b, .natural, 4), 2.0, acc: .natural, highlighted: true)], tempoBPM: 88), takeaway: "F4 → B♮4 (6 semitones)"),
                GuideVisualExample(id: "g5ic-m6", title: "Min 6th below D5", caption: "6 letters down → F. F major's 6th is D (M6); raise bottom note → F♯4.", stave: StaveScore(clef: .treble, notes: [note(p(.d, .natural, 5), 2.0), note(p(.f, .sharp, 4), 2.0, acc: .sharp, highlighted: true)], tempoBPM: 88), takeaway: "D5 down to F♯4 (8 semitones)"),
                GuideVisualExample(id: "g5ic-10", title: "Maj 10th above G3", caption: "10 − 7 = Maj 3rd above G (B), shifted up an octave → B4.", stave: StaveScore(clef: .treble, notes: [note(p(.g, .natural, 3), 2.0), note(p(.b, .natural, 4), 2.0, highlighted: true)], tempoBPM: 88), takeaway: "G3 → B4 (16 semitones)"),
            ]

        // MARK: Grade 5 — Chords & Cadences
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
        case "cadences-5", "cadence-choice-5":
            return [
                GuideVisualExample(id: "g5cd-p", title: "Perfect (V – I)", caption: "Dominant resolves home to tonic — a musical full stop.", stave: StaveScore(clef: .treble, notes: [chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0, label: "V"), chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.g, .natural, 2), 2.0), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "V – I = Perfect cadence"),
                GuideVisualExample(id: "g5cd-pl", title: "Plagal (IV – I)", caption: "The gentle 'Amen' ending arriving from the subdominant.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 5), p(.f, .natural, 5), p(.a, .natural, 5)], 2.0, label: "IV"), chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.f, .natural, 2), 2.0), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "IV – I = Plagal cadence"),
                GuideVisualExample(id: "g5cd-im", title: "Imperfect (II – V)", caption: "Approached from I, II, or IV and ending openly on V.", stave: StaveScore(clef: .treble, notes: [chord([p(.d, .natural, 5), p(.f, .natural, 5), p(.a, .natural, 5)], 2.0, label: "II"), chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 2.0, label: "V")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.d, .natural, 3), 2.0), note(p(.g, .natural, 2), 2.0)], grandStaffBrace: true), takeaway: "I/II/IV → V = Imperfect"),
            ]
        case "chords-4part-melody-cadences-5":
            return [
                GuideVisualExample(id: "g54p-ib", title: "4-part Ib in G major", caption: "Drop octave doublings to leave G–B–D; B in the bass gives first inversion (Ib).", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.d, .natural, 4), p(.g, .natural, 4)], 4.0)], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.b, .natural, 2), p(.g, .natural, 3)], 4.0, label: "Ib")], grandStaffBrace: true), takeaway: "Drop octaves, check bass → Ib"),
                GuideVisualExample(id: "g54p-pl", title: "Plagal melody (IV – I)", caption: "Subdominant settles home to tonic under a descending stepwise melody.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 5), p(.a, .natural, 4), p(.f, .natural, 5)], 2.0, label: "IV"), chord([p(.c, .natural, 5), p(.g, .natural, 4), p(.e, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.f, .natural, 2), 2.0), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "IV – I = Plagal cadence"),
                GuideVisualExample(id: "g54p-64", title: "Cadential 6/4 (Ic–V–I)", caption: "Second-inversion tonic steps cleanly into V, then resolves home to I.", stave: StaveScore(clef: .treble, notes: [chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 1.5, label: "Ic"), chord([p(.b, .natural, 4), p(.d, .natural, 5), p(.g, .natural, 5)], 1.5, label: "V"), chord([p(.c, .natural, 5), p(.e, .natural, 5), p(.g, .natural, 5)], 2.0, label: "I")], tempoBPM: 76, secondaryClef: .bass, secondaryNotes: [note(p(.g, .natural, 2), 1.5), note(p(.g, .natural, 2), 1.5), note(p(.c, .natural, 3), 2.0)], grandStaffBrace: true), takeaway: "Ic – V – I uses bass 5 – 5 – 1"),
            ]

        // MARK: Grade 5 — Pitch, Clefs, Transposition & SATB
        case "transposing-instruments-5":
            return [
                GuideVisualExample(id: "g5ti-bb", title: "B♭ clarinet / trumpet", caption: "Written D4 sounds Concert C4 — always write a major 2nd higher.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0, label: "Concert"), note(p(.d, .natural, 4), 2.0, highlighted: true, label: "Written")], tempoBPM: 84, instrumentProgram: "clarinet"), takeaway: "B♭: write up a major 2nd"),
                GuideVisualExample(id: "g5ti-a", title: "A clarinet", caption: "Written E♭4 sounds Concert C4 — write a minor 3rd higher.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0, label: "Concert"), note(p(.e, .flat, 4), 2.0, acc: .flat, highlighted: true, label: "Written")], tempoBPM: 84, instrumentProgram: "clarinet"), takeaway: "A: write up a minor 3rd"),
                GuideVisualExample(id: "g5ti-f", title: "Horn / cor anglais in F", caption: "Written G4 sounds Concert C4 — write a perfect 5th higher.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 2.0, label: "Concert"), note(p(.g, .natural, 4), 2.0, highlighted: true, label: "Written")], tempoBPM: 84, instrumentProgram: "horn"), takeaway: "F: write up a perfect 5th"),
            ]
        case "melody-transposition-enharmonics-5":
            return [
                GuideVisualExample(id: "g5mt-g", title: "Original (G major)", caption: "Starting triad melody G4 – B4 – D5 in G major (1♯).", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [note(p(.g, .natural, 4), 1.0), note(p(.b, .natural, 4), 1.0), note(p(.d, .natural, 5), 2.0)], tempoBPM: 96), takeaway: "Original key: G major (1♯)"),
                GuideVisualExample(id: "g5mt-a", title: "Up M2 (A major)", caption: "Add 2 sharps (+2) to reach A major (3♯): A4 – C♯5 – E5.", stave: StaveScore(clef: .treble, keySignature: key("A_major"), notes: [note(p(.a, .natural, 4), 1.0), note(p(.c, .sharp, 5), 1.0), note(p(.e, .natural, 5), 2.0)], tempoBPM: 96), takeaway: "Up M2 = +2 sharps (A major)"),
                GuideVisualExample(id: "g5mt-en", title: "Enharmonic pairs", caption: "F𝄪 = G♮, B𝄫 = A♮, and E♯ = F♮.", stave: StaveScore(clef: .treble, notes: [note(p(.f, .doubleSharp, 4), 1.5, acc: .doubleSharp), note(p(.g, .natural, 4), 1.5, acc: .natural), note(p(.e, .sharp, 4), 1.5, acc: .sharp), note(p(.f, .natural, 4), 1.5, acc: .natural)], tempoBPM: 96), takeaway: "Same sound, different spelling"),
            ]
        case "tenor-reading-5", "tenor-keyed-5":
            return [
                GuideVisualExample(id: "g5tr-lines", title: "Tenor clef lines", caption: "Lines read D3 – F3 – A3 – C4 – E4, with Middle C on line 4.", stave: StaveScore(clef: .tenor, notes: [note(p(.d, .natural, 3)), note(p(.f, .natural, 3)), note(p(.a, .natural, 3)), note(p(.c, .natural, 4), highlighted: true), note(p(.e, .natural, 4))], tempoBPM: 420), takeaway: "Tenor line 4 = Middle C (C4)"),
                GuideVisualExample(id: "g5tr-key", title: "Keyed tenor scale", caption: "D major in tenor clef — apply F♯ and C♯ across every octave.", stave: scaleScore(key: key("D_major"), clef: .tenor, form: .major, tonicOctave: 3), takeaway: "Read letter first, then key sig"),
            ]
        case "tenor-transposition-5":
            return [
                GuideVisualExample(id: "g5tt-same", title: "C4: treble vs tenor", caption: "1 ledger line below treble equals line 4 on tenor — exact same pitch.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), highlighted: true)], tempoBPM: 80, secondaryClef: .tenor, secondaryNotes: [note(p(.c, .natural, 4), highlighted: true)], grandStaffBrace: true), takeaway: "Line 4 in tenor = Middle C"),
                GuideVisualExample(id: "g5tt-bass", title: "G3: bass vs tenor", caption: "Top space bass (G3) sits on space 2 in tenor clef.", stave: StaveScore(clef: .tenor, notes: [note(p(.g, .natural, 3), highlighted: true)], tempoBPM: 80, secondaryClef: .bass, secondaryNotes: [note(p(.g, .natural, 3), highlighted: true)], grandStaffBrace: true), takeaway: "Always match exact octave numbers"),
            ]
        case "satb-voice-5":
            return [
                GuideVisualExample(id: "g5sa-c", title: "SATB in C major", caption: "Treble stave carries Soprano (up) & Alto (down); bass stave carries Tenor (up) & Bass (down).", stave: StaveScore(clef: .treble, notes: [chord([p(.e, .natural, 4), p(.c, .natural, 5)], 4.0, label: "S / A")], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.c, .natural, 3), p(.g, .natural, 3)], 4.0, label: "T / B")], grandStaffBrace: true), takeaway: "Higher voice stems up · lower down"),
                GuideVisualExample(id: "g5sa-g", title: "SATB in G major", caption: "Same four voices laid out cleanly in a 2-stave short score.", stave: StaveScore(clef: .treble, keySignature: key("G_major"), notes: [chord([p(.d, .natural, 4), p(.b, .natural, 4)], 4.0, label: "S / A")], tempoBPM: 72, secondaryClef: .bass, secondaryNotes: [chord([p(.g, .natural, 2), p(.g, .natural, 3)], 4.0, label: "T / B")], grandStaffBrace: true), takeaway: "Bass stave bottom = Bass voice"),
            ]

        // MARK: Grade 5 — Rhythm & Metre
        case "metre-rewrite-5":
            return [
                GuideVisualExample(id: "g5mr-24", title: "Simple 2/4", caption: "Crotchet beat + two equal quavers (1 + ½ + ½).", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.g, .natural, 4), 1.0), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5)], tempoBPM: 96), takeaway: "Simple beat splits in 2"),
                GuideVisualExample(id: "g5mr-68", title: "Compound 6/8 rewrite", caption: "Crotchet → dotted crotchet; two equal quavers → duplet!", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 1.5), note(p(.a, .natural, 4), 0.75, tuplet: 2), note(p(.b, .natural, 4), 0.75, tuplet: 2)], tempoBPM: 96), takeaway: "Main beat gains dot · 2 quavers → duplet"),
            ]
        case "irregular-time-5", "grouping-5":
            return [
                GuideVisualExample(id: "g5ir-58", title: "5/8 (3 + 2)", caption: "Three beamed quavers followed by two beamed quavers.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5)], tempoBPM: 120), takeaway: "Beams show 3 + 2 grouping"),
                GuideVisualExample(id: "g5ir-78", title: "7/8 (3 + 2 + 2)", caption: "One long group of 3 followed by two groups of 2.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(7, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.d, .natural, 5), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5)], tempoBPM: 120), takeaway: "Beams show 3 + 2 + 2 grouping"),
                GuideVisualExample(id: "g5ir-54", title: "5/4 (3 + 2 crotchets)", caption: "Dotted minim (3) + minim (2) divides 5/4 naturally.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 4), notes: [note(p(.g, .natural, 4), 3.0), note(p(.b, .natural, 4), 2.0)], tempoBPM: 112), takeaway: "3 + 2 accents in 5/4"),
            ]
        case "irregular-divisions-5":
            return [
                GuideVisualExample(id: "g5id-4", title: "Quadruplet (4 in 3)", caption: "In 6/8, four equal quavers fill one dotted-crotchet beat.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.375, tuplet: 4), note(p(.a, .natural, 4), 0.375, tuplet: 4), note(p(.b, .natural, 4), 0.375, tuplet: 4), note(p(.c, .natural, 5), 0.375, tuplet: 4), note(p(.d, .natural, 5), 1.5)], tempoBPM: 88), takeaway: "Quadruplet = 4 in time of 3"),
                GuideVisualExample(id: "g5id-5", title: "Quintuplet (5 in 4)", caption: "In 2/4, five equal semiquavers fill one crotchet beat.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.g, .natural, 4), 0.2, tuplet: 5), note(p(.a, .natural, 4), 0.2, tuplet: 5), note(p(.b, .natural, 4), 0.2, tuplet: 5), note(p(.c, .natural, 5), 0.2, tuplet: 5), note(p(.d, .natural, 5), 0.2, tuplet: 5), note(p(.c, .natural, 5), 1.0)], tempoBPM: 88), takeaway: "Bracket number = notes you play"),
            ]
        case "rhythm-beaming-barlines-5":
            return [
                GuideVisualExample(id: "g5rb-68", title: "6/8 vs 3/4 beaming", caption: "Six quavers group 3 + 3 in 6/8 to reveal two dotted beats.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [note(p(.g, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5), note(p(.b, .natural, 4), 0.5), note(p(.a, .natural, 4), 0.5)], tempoBPM: 112), takeaway: "Beam strictly to show the beat"),
                GuideVisualExample(id: "g5rb-58", title: "5/8 barlines", caption: "Count 5 quavers per bar: dotted crotchet + crotchet, then quaver + crotchet + crotchet.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: [note(p(.g, .natural, 4), 1.5), note(p(.b, .natural, 4), 1.0), note(p(.a, .natural, 4), 0.5, bar: true), note(p(.g, .natural, 4), 1.0), note(p(.a, .natural, 4), 1.0)], tempoBPM: 112), takeaway: "Convert everything to quaver units"),
                GuideVisualExample(id: "g5rb-br", title: "Breve & double dot", caption: "A breve fills 4/2 (8 crotchets); double-dotted minim + quaver = 4 crotchets.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 2), notes: [note(p(.g, .natural, 4), 8.0), note(p(.g, .natural, 4), 3.5, bar: true), note(p(.a, .natural, 4), 0.5), note(p(.b, .natural, 4), 4.0)], tempoBPM: 180), takeaway: "Breve = 8 crotchets · double dot = 1¾×"),
            ]

        // MARK: Grade 5 — Terms, Ornaments, Instruments & Context
        case "ornaments-to-sign-5":
            return [
                GuideVisualExample(id: "g5or-tr", title: "Trill (tr)", caption: "Alternates rapidly with the note above (shown here written out).", stave: StaveScore(clef: .treble, notes: [note(p(.g, .natural, 4), 0.22), note(p(.a, .natural, 4), 0.22), note(p(.g, .natural, 4), 0.22), note(p(.a, .natural, 4), 0.22), note(p(.g, .natural, 4), 0.22), note(p(.a, .natural, 4), 0.22), note(p(.g, .natural, 4), 0.7)], tempoBPM: 132), takeaway: "Long alternation = trill"),
                GuideVisualExample(id: "g5or-tn", title: "Turn (~)", caption: "Upper → main → lower → main wraps around the principal note.", stave: StaveScore(clef: .treble, notes: [note(p(.a, .natural, 4), 0.4), note(p(.g, .natural, 4), 0.4), note(p(.f, .natural, 4), 0.4), note(p(.g, .natural, 4), 0.8)], tempoBPM: 120), takeaway: "Above, main, below, main = turn"),
                GuideVisualExample(id: "g5or-gr", title: "Acciaccatura vs appoggiatura", caption: "Slashed grace note is crushed fast; unslashed takes half the main note.", stave: StaveScore(clef: .treble, notes: [note(p(.a, .natural, 4), 0.16), note(p(.g, .natural, 4), 1.2), note(p(.a, .natural, 4), 0.75, bar: true), note(p(.g, .natural, 4), 0.75)], tempoBPM: 132), takeaway: "Slash = crushed · no slash = on the beat"),
            ]
        case "italian-expression-5", "italian-dynamics-5":
            return [
                GuideVisualExample(id: "g5ie-dyn", title: "Fading to silence", caption: "Decrescendo moving from rich sonoro tone down through p to pp.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [note(p(.g, .natural, 4), 1.0, dyn: "f"), note(p(.f, .natural, 4), 1.0, dyn: "mf"), note(p(.e, .natural, 4), 1.0, dyn: "p"), note(p(.d, .natural, 4), 1.0, dyn: "pp")], tempoBPM: 76, tempoText: "Doloroso"), takeaway: "Morendo · smorzando · perdendosi · a niente"),
                GuideVisualExample(id: "g5ie-rfz", title: "Sudden reinforcement", caption: "rfz marks a sharp, sudden accent rather than a gradual fade.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.c, .natural, 5), 1.0, art: .accent, dyn: "rfz"), note(p(.g, .natural, 4), 1.0, dyn: "p")], tempoBPM: 88, tempoText: "Con spirito"), takeaway: "rfz = sudden accent"),
            ]
        case "german-terms-5":
            return [
                GuideVisualExample(id: "g5ge-slow", title: "Langsam & ruhig", caption: "Slow, peaceful phrasing — spot the core tempo and mood words.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [note(p(.e, .natural, 4), 1.5), note(p(.g, .natural, 4), 0.5), note(p(.f, .natural, 4), 1.0), note(p(.e, .natural, 4), 3.0, bar: true)], tempoBPM: 66, tempoText: "Langsam, ruhig"), takeaway: "Langsam = slow · ruhig = peaceful"),
                GuideVisualExample(id: "g5ge-fast", title: "Schnell & kräftig", caption: "Fast, strong, energetic articulation.", stave: StaveScore(clef: .treble, timeSignature: TimeSignature(2, 4), notes: [note(p(.c, .natural, 5), 0.5, art: .accent), note(p(.g, .natural, 4), 0.5), note(p(.e, .natural, 4), 0.5), note(p(.c, .natural, 5), 0.5)], tempoBPM: 132, tempoText: "Schnell, kräftig"), takeaway: "Schnell = fast · kräftig = strong"),
            ]
        case "instrument-clefs-5", "instruments-5":
            return [
                GuideVisualExample(id: "g5in-cl", title: "Cello / bassoon in tenor", caption: "High passage written cleanly on tenor clef (Middle C on line 4).", stave: StaveScore(clef: .tenor, notes: [note(p(.g, .natural, 3), 1.0), note(p(.a, .natural, 3), 1.0), note(p(.c, .natural, 4), 1.0, highlighted: true), note(p(.e, .natural, 4), 1.0)], tempoBPM: 96, instrumentProgram: "cello"), takeaway: "Cello, bassoon & trombone read tenor clef"),
                GuideVisualExample(id: "g5in-cl2", title: "B♭ clarinet timbre", caption: "Single-reed woodwind sounding a major 2nd lower than written.", stave: StaveScore(clef: .treble, notes: [note(p(.c, .natural, 4), 1.0), note(p(.e, .natural, 4), 1.0), note(p(.g, .natural, 4), 1.0), note(p(.c, .natural, 5), 1.0)], tempoBPM: 100, instrumentProgram: "clarinet"), takeaway: "Single reed = clarinet · double = oboe/bassoon"),
            ]
        case "music-in-context-5":
            return [
                repertoireExample(id: "g5x-1", title: "Reading a full score", caption: "Scan clef, key sig, time sig, bar numbers, and markings in order.", takeaway: "Follow the 4-step score checklist", excerptIndex: 8),
                repertoireExample(id: "g5x-2", title: "Comparing clefs & dynamics", caption: "Watch for ties, accidentals, and dynamic shifts across bars.", takeaway: "Apply key signature to every bar", excerptIndex: 9),
            ]
        default:
            return [
                repertoireExample(id: "\(lesson.id)-def1", title: "Score excerpt", caption: "Listen and trace the clef, key signature, and pulse.", takeaway: "Read left to right cleanly", excerptIndex: 0),
                repertoireExample(id: "\(lesson.id)-def2", title: "Second excerpt", caption: "Compare pitch movement, rhythm grouping, and dynamics.", takeaway: "Check key sig and time sig first", excerptIndex: 1),
            ]
        }
    }
}
