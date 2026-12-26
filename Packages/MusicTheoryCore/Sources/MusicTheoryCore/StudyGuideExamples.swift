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
    static func key(_ id: String) -> KeySignature {
        KeySignature.from(id: id) ?? KeySignature(tonic: .c, mode: .major, accidentalsCount: 0)
    }

    static func p(_ letter: NoteLetter, _ acc: Accidental = .natural, _ oct: Int) -> Pitch {
        Pitch(letter: letter, accidental: acc, octave: oct)
    }

    static func note(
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

    static func rest(_ dur: Double, bar: Bool = false) -> StaveNote {
        StaveNote(pitches: [], duration: dur, isRest: true, barlineBefore: bar)
    }

    static func chord(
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

    static func repertoireExample(id: String, title: String, caption: String, takeaway: String, excerptIndex: Int) -> GuideVisualExample {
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
        if let g14 = grades1To4Examples(for: lesson.id) { return g14 }
        if let g5h = grade5HarmonyExamples(for: lesson.id) { return g5h }
        if let g5r = grade5PitchRhythmTermsExamples(for: lesson.id) { return g5r }
        return [
            repertoireExample(id: "\(lesson.id)-def1", title: "Score excerpt", caption: "Listen and trace the clef, key signature, and pulse.", takeaway: "Read left to right cleanly", excerptIndex: 0),
            repertoireExample(id: "\(lesson.id)-def2", title: "Second excerpt", caption: "Compare pitch movement, rhythm grouping, and dynamics.", takeaway: "Check key sig and time sig first", excerptIndex: 1),
            repertoireExample(id: "\(lesson.id)-def3", title: "Third excerpt", caption: "Spot articulation, ties, and final tonic confirmation.", takeaway: "Confirm bar numbers before answering", excerptIndex: 2),
        ]
    }
}
