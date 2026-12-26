import Foundation

// MARK: - Pitch & transposition (10 marks)

extension Grade5QuestionGenerator {
    static func clefReading(_ ctx: GenContext, _ rng: inout SeededRNG, keyed: Bool = false, clef requested: Clef? = nil) -> ExerciseQuestion {
        let clef: Clef = ctx.foundation
            ? rng.pick([.treble, .bass, .alto])
            : (requested ?? (rng.chance(0.6) ? .tenor : .alto))
        let pos = ctx.foundation ? rng.int(in: 0...8) : rng.int(in: -2...10)
        let natural = clef.pitch(atPosition: pos)
        let key: KeySignature? = keyed ? rng.pick(KeySignature.allGrade5Keys.filter { $0.accidentalsCount != 0 && $0.accidental(for: natural.letter) != .natural }) : nil
        let accidental: Accidental = key?.accidental(for: natural.letter)
            ?? ((!ctx.foundation && rng.chance(0.25)) ? rng.pick([.sharp, .flat]) : .natural)
        let target = Pitch(letter: natural.letter, accidental: accidental, octave: natural.octave)

        func misread(as other: Clef) -> String {
            Pitch(letter: other.pitch(atPosition: pos).letter, accidental: accidental, octave: 0).pitchClassName
        }
        let otherClefs = Clef.allCases.filter { $0 != clef }
        let preferred: Clef = switch clef {
        case .tenor: .alto
        case .alto: .tenor
        case .treble: .bass
        case .bass: .treble
        }
        let misreadNames = Dictionary(uniqueKeysWithValues: otherClefs.map { (misread(as: $0), $0) })
        var distractors: [String] = []
        if accidental != .natural { distractors.append(target.letter.rawValue) }
        distractors.append(misread(as: preferred))
        distractors += otherClefs.map(misread(as:))
        distractors += [1, -1, 2].map { Pitch(letter: NoteLetter.from(diatonicIndex: target.letter.diatonicIndex + $0), accidental: accidental, octave: 0).pitchClassName }

        let keyNote = key.map { " The key signature of \($0.displayName) makes every \(target.letter.rawValue) \(indefiniteArticle(for: target.pitchClassName)) \(target.pitchClassName)." } ?? ""
        let explanation = "In this clef, \(clef.anchorDescription). Counting lines and spaces from there gives \(target.pitchClassName).\(keyNote)"
        let anchorFirst = clef.anchorDescription.prefix(1).uppercased() + clef.anchorDescription.dropFirst()
        return QuestionFactory.make(
            id: "g5_pitch_clef_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "\(keyed ? "note_read_keyed" : "note_read"):\(clef.rawValue):\(target.letter.rawValue)\(target.octave)",
            prompt: "Name this note in the \(clef.title.lowercased()) clef.",
            stave: StaveScore(clef: clef, keySignature: key, notes: [StaveNote(pitches: [target], duration: 4.0)]),
            correct: target.pitchClassName,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: key != nil ? .keySignatureOmission : .clefMisread,
                explanation: explanation,
                socratic: key != nil
                    ? "Name the line or space first, then check whether the key signature changes that letter."
                    : "Check the clef first. Where does its anchor note sit on this stave?",
                chips: ["Find the clef's anchor", "Count lines and spaces", "Walk me through it"],
                perOption: { opt in
                    if opt == target.letter.rawValue && accidental != .natural {
                        return "You read the line or space correctly, but missed the \(accidental == .sharp ? "sharp" : "flat"). \(explanation)"
                    }
                    if let other = misreadNames[opt] {
                        return "\(opt) is what this note would be in the \(other.title.lowercased()) clef. \(anchorFirst), so the answer is \(target.pitchClassName)."
                    }
                    return nil
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: "alto_vs_tenor_clef",
            foundation: ctx.foundation,
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: target.pitchClassName
        )
    }

    static func transposingInstrument(_ ctx: GenContext, _ rng: inout SeededRNG, family: String? = nil) -> ExerciseQuestion {
        typealias Instrument = TheoryCalculator.TransposingInstrument
        let pool: [Instrument] = switch family {
        case "bb": [.clarinetBb, .trumpetBb]
        case "a": [.clarinetA]
        case "f": [.hornInF, .corAnglaisF]
        default: Instrument.allCases
        }
        let instrument = rng.pick(pool)
        let toWritten = rng.chance(0.5)
        let interval = instrument.writtenAboveConcert

        var given = Pitch(letter: .c, octave: 4)
        var result = instrument.writtenFromConcert(given)
        for _ in 0..<12 {
            let candidate = Pitch(letter: rng.pick(NoteLetter.allCases), accidental: rng.chance(0.6) ? .natural : rng.pick([.sharp, .flat]), octave: 4)
            let out = toWritten ? instrument.writtenFromConcert(candidate) : instrument.concertFromWritten(candidate)
            // Skip awkward spellings (E♯, B♯, F♭, C♭) on either side for readability.
            let awkward = { (p: Pitch) in (p.accidental == .sharp && [.e, .b].contains(p.letter)) || (p.accidental == .flat && [.f, .c].contains(p.letter)) }
            if abs(out.accidental.rawValue) <= 1 && !awkward(out) && !awkward(candidate) {
                given = candidate
                result = out
                break
            }
        }
        let steps = toWritten ? interval.diatonicSteps : -interval.diatonicSteps
        let semis = toWritten ? interval.semitones : -interval.semitones
        let wrongDirection = TheoryCalculator.transpose(given, diatonicSteps: -steps, semitones: -semis)
        let otherIntervals = Set(Instrument.allCases.map { $0.writtenAboveConcert.semitones }).subtracting([interval.semitones])
        let wrongInterval: [String] = Instrument.allCases
            .filter { otherIntervals.contains($0.writtenAboveConcert.semitones) }
            .map { other -> String in
                let o = other.writtenAboveConcert
                return TheoryCalculator.transpose(given, diatonicSteps: toWritten ? o.diatonicSteps : -o.diatonicSteps, semitones: toWritten ? o.semitones : -o.semitones).pitchClassName
            }
        let enharmonic = [1, -1].compactMap { Pitch.spelled(midi: result.midiNumber, onDiatonicStep: result.diatonicStep + $0, allowDouble: false)?.pitchClassName }
        let intervalName: String = switch interval.semitones {
        case 2: "major 2nd"
        case 3: "minor 3rd"
        default: "perfect 5th"
        }
        let concert = toWritten ? given : result
        let written = toWritten ? result : given
        let explanation = "The \(instrument.rawValue) sounds a \(intervalName) lower than written. Written \(written.pitchClassName) sounds as concert \(concert.pitchClassName)."
        let familyID: String = switch instrument {
        case .clarinetBb, .trumpetBb: "bb"
        case .clarinetA: "a"
        case .hornInF, .corAnglaisF: "f"
        }
        return QuestionFactory.make(
            id: "g5_pitch_trans_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "transpose_instrument:\(familyID)",
            prompt: toWritten
                ? "This is the concert pitch a \(instrument.rawValue) needs to sound. Which note should be written in its part?"
                : "This note is written in a part for \(instrument.rawValue). Which concert pitch actually sounds?",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [given], duration: 4.0)], instrumentProgram: instrument.audioProgram),
            correct: result.pitchClassName,
            distractors: [wrongDirection.pitchClassName] + enharmonic + wrongInterval + [given.pitchClassName],
            rng: &rng,
            feedback: .init(
                category: .transpositionDirection,
                explanation: explanation,
                socratic: toWritten
                    ? "Does a \(instrument.rawValue) sound higher or lower than written? So should the written note be higher or lower?"
                    : "Does a \(instrument.rawValue) sound higher or lower than its written note?",
                chips: ["Which way to move?", "Count the interval", "Walk me through it"],
                perOption: { opt in
                    if opt == wrongDirection.pitchClassName { return "That moves the note the wrong way. \(explanation)" }
                    if enharmonic.contains(opt) { return "\(opt) sounds right but uses the wrong letter name. A \(intervalName) must span the correct number of letters, so the answer is \(result.pitchClassName)." }
                    if opt == given.pitchClassName { return "This note still needs transposing. \(explanation)" }
                    return nil
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: "transposing_instruments_bb_a_f",
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: result.pitchClassName
        )
    }

    static func enharmonic(_ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        let accidental: Accidental = rng.pick([.sharp, .flat, .doubleSharp, .doubleFlat])
        let given = Pitch(letter: rng.pick(NoteLetter.allCases), accidental: accidental, octave: 4)
        let candidates = [-1, 1, -2, 2].compactMap { Pitch.spelled(midi: given.midiNumber, onDiatonicStep: given.diatonicStep + $0) }
        let answer = candidates.min { abs($0.accidental.rawValue) < abs($1.accidental.rawValue) } ?? given
        var wrong: [String] = []
        for acc in Accidental.allCases where acc != given.accidental {
            wrong.append(Pitch(letter: given.letter, accidental: acc, octave: 4).pitchClassName)
        }
        for delta in [-1, 1] {
            if let p = Pitch.spelled(midi: given.midiNumber + delta, onDiatonicStep: answer.diatonicStep, allowDouble: false) {
                wrong.append(p.pitchClassName)
            }
        }
        let safeWrong = wrong.filter { name in
            !candidates.contains { $0.pitchClassName == name } && name != given.pitchClassName
        }
        let accText: String = switch accidental {
        case .doubleSharp: "A double sharp raises a note by two semitones"
        case .doubleFlat: "A double flat lowers a note by two semitones"
        case .sharp: "A sharp raises a note by one semitone"
        default: "A flat lowers a note by one semitone"
        }
        return QuestionFactory.make(
            id: "g5_enharmonic_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: "enharmonic:\(given.letter.rawValue)\(given.accidental.asciiSymbol)",
            prompt: "Which note is enharmonically equivalent to \(given.pitchClassName)?",
            stave: StaveScore(clef: .treble, notes: [StaveNote(pitches: [given], duration: 4.0, printedAccidental: given.accidental)]),
            correct: answer.pitchClassName,
            distractors: safeWrong.shuffled(using: &rng),
            rng: &rng,
            feedback: .init(
                category: .enharmonicMisspelling,
                explanation: "\(accText), so \(given.pitchClassName) is the same key on the keyboard as \(answer.pitchClassName).",
                socratic: "Picture the keyboard. E–F and B–C have no black key between them.",
                chips: ["Count semitones", "Picture the keyboard", "Walk me through it"],
                highlightNoteIndex: 0
            ),
            confusableGroupID: "enharmonics_double_acc",
            reason: ctx.reason,
            interactionMode: .pitchProduction,
            expectedPitchName: answer.pitchClassName
        )
    }

    static func clefTransposition(_ ctx: GenContext, _ rng: inout SeededRNG, clefs: [Clef] = Clef.allCases) -> ExerciseQuestion {
        // Fallback: tenor-clef Middle C → treble clef, 1st ledger line below.
        var (source, target, sourcePos, targetPos, shift) = clefs.contains(.tenor) ? (Clef.tenor, Clef.treble, 6, -2, 0) : (Clef.bass, Clef.treble, 10, -2, 0)
        for _ in 0..<24 {
            let s = rng.pick(clefs)
            let t = rng.pick(clefs.filter { $0 != s })
            let sh = rng.chance(0.7) ? 0 : rng.pick([-1, 1])
            let sp = rng.int(in: -1...9)
            let tp = s.bottomLineDiatonicStep + sp + sh * 7 - t.bottomLineDiatonicStep
            if (-2...10).contains(tp) && tp != sp {
                (source, target, sourcePos, targetPos, shift) = (s, t, sp, tp, sh)
                break
            }
        }
        let pitch = source.pitch(atPosition: sourcePos)
        let moved = target.pitch(atPosition: targetPos)
        func option(_ pos: Int) -> String { "\(target.title) clef, \(Clef.describe(position: pos))" }
        let samePlace = option(sourcePos)
        let distractors = [samePlace, option(targetPos + 7), option(targetPos - 7), option(targetPos + 1), option(targetPos - 1), option(targetPos + 2)]
        let relation = switch shift {
        case 1: "one octave higher than"
        case -1: "one octave lower than"
        default: "at the same pitch as"
        }
        return QuestionFactory.make(
            id: "g5_clef_trans_\(ctx.seed)",
            section: .pitchAndTransposition,
            atomID: shift == 0 ? "transpose:clef" : "transpose:octave",
            prompt: "Place a note \(relation) this \(source.title.lowercased())-clef note on the \(target.title.lowercased()) stave.",
            stave: StaveScore(clef: source, notes: [StaveNote(pitches: [pitch], duration: 4.0)]),
            correct: option(targetPos),
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .clefMisread,
                explanation: "This note is \(pitch.displayName), so you need \(moved.displayName). In the \(target.title.lowercased()) clef, \(target.anchorDescription), so \(moved.displayName) goes on the \(Clef.describe(position: targetPos)).",
                socratic: "Name the note and its octave first (Middle C = C4), then place that exact pitch on the target stave.",
                chips: ["Name the note + octave", "Anchor on Middle C", "Walk me through it"],
                perOption: { opt in
                    opt == samePlace
                        ? "That copies the same line or space, but a different clef changes the pitch. You need \(moved.displayName), which is on the \(Clef.describe(position: targetPos))."
                        : nil
                },
                highlightNoteIndex: 0
            ),
            confusableGroupID: "alto_vs_tenor_clef",
            reason: ctx.reason,
            interactionMode: .staveNotePlacement,
            staveNoteTarget: StaveNoteTarget(
                targetClef: target,
                keySignature: nil,
                expectedStaffPosition: targetPos,
                expectedPitch: moved,
                initialStaffPosition: 4,
                sourceStaffPosition: sourcePos
            )
        )
    }
}
