import Foundation
import Testing
@testable import NotationKit
@testable import MusicTheoryCore

@Suite("NotationKit")
struct NotationKitTests {
    @Test("Clef staff positions place Middle C on line 3 for Alto and line 4 for Tenor")
    func middleCPlacement() {
        #expect(Clef.alto.staffPosition(for: .middleC) == 4)  // 3rd line (0,2,4,6,8)
        #expect(Clef.tenor.staffPosition(for: .middleC) == 6) // 4th line (0,2,4,6,8)
        #expect(Clef.treble.staffPosition(for: .middleC) == -2) // 1 ledger line below
        #expect(Clef.bass.staffPosition(for: .middleC) == 10)   // 1 ledger line above
    }

    @Test("Tenor clef sharp key signature places F# on 2nd line (pos 2) and never drops below the stave")
    func tenorClefKeySignatures() {
        let sixSharps = KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .major, accidentalsCount: 6)
        let tenorPositions = StaveLayout.keySignatureStaffPositions(for: sixSharps, clef: .tenor)
        // F3(2), C4(6), G3(3), D4(7), A3(4), E4(8)
        #expect(tenorPositions == [2, 6, 3, 7, 4, 8])
        #expect(tenorPositions.allSatisfy { $0 >= 0 && $0 <= 9 })

        let sixFlats = KeySignature(tonic: .g, tonicAccidental: .flat, mode: .major, accidentalsCount: -6)
        let tenorFlats = StaveLayout.keySignatureStaffPositions(for: sixFlats, clef: .tenor)
        // B3(5), E4(8), A3(4), D4(7), G3(3), C4(6)
        #expect(tenorFlats == [5, 8, 4, 7, 3, 6])
    }

    @Test("Treble, bass, and alto key signature positions match canonical ABRSM engraving")
    func trebleBassAltoKeySignatures() {
        let sevenSharps = KeySignature(tonic: .c, tonicAccidental: .sharp, mode: .major, accidentalsCount: 7)
        #expect(StaveLayout.keySignatureStaffPositions(for: sevenSharps, clef: .treble) == [8, 5, 9, 6, 3, 7, 4])
        #expect(StaveLayout.keySignatureStaffPositions(for: sevenSharps, clef: .bass) == [6, 3, 7, 4, 1, 5, 2])
        #expect(StaveLayout.keySignatureStaffPositions(for: sevenSharps, clef: .alto) == [7, 4, 8, 5, 2, 6, 3])
    }

    @Test("Harmonic interval accidentals resolve independently per pitch and avoid collisions")
    func intervalAccidentalsAndCollisions() {
        let lower = Pitch(letter: .b, accidental: .flat, octave: 4)
        let upper = Pitch(letter: .c, accidental: .sharp, octave: 5)
        let score = StaveScore(clef: .treble, notes: [StaveNote(pitches: [lower, upper], duration: 4.0)])

        let resolved = StaveLayout.resolvedAccidentals(for: score)
        #expect(resolved == [[.flat, .sharp]])

        let positions = [Clef.treble.staffPosition(for: lower), Clef.treble.staffPosition(for: upper)]
        let headOffsets = StaveLayout.noteheadHorizontalOffsets(positions: positions, stemDown: true)
        #expect(headOffsets == [-1.0, 0.0])

        let cols = StaveLayout.accidentalColumns(positions: positions, accidentals: resolved[0])
        #expect(cols[0] != cols[1])
    }

    @Test("beamGroups pairs quavers in simple time, groups threes in compound time, and breaks on rests")
    func quaverBeamGroups() {
        let q = StaveNote(pitches: [Pitch(letter: .c, octave: 5)], duration: 0.5)
        let crotchet = StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 1.0)
        let rest = StaveNote(pitches: [], duration: 0.5, isRest: true)

        let simple = StaveScore(clef: .treble, timeSignature: TimeSignature(3, 4), notes: [q, q, q, q, crotchet])
        #expect(StaveLayout.beamGroups(for: simple) == [0..<2, 2..<4])

        let compound = StaveScore(clef: .treble, timeSignature: TimeSignature(6, 8), notes: [q, q, q, q, q, q])
        #expect(StaveLayout.beamGroups(for: compound) == [0..<3, 3..<6])

        let broken = StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [q, rest, q, q, crotchet, q])
        #expect(StaveLayout.beamGroups(for: broken) == [2..<4])
    }

    @Test("Stave accessibility description describes accidentals without spoiling key names")
    func accessibilityDoesNotSpoilKey() {
        let aMajor = KeySignature(tonic: .a, mode: .major, accidentalsCount: 3)
        let fSharpMajor = KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .major, accidentalsCount: 6)
        let cMajor = KeySignature(tonic: .c, mode: .major, accidentalsCount: 0)

        let descA = StaveLayout.accessibilityDescription(for: StaveScore(clef: .tenor, keySignature: aMajor, notes: []))
        #expect(descA == "Tenor clef, 3 sharps")
        #expect(!descA.contains("A major"))

        let descF = StaveLayout.accessibilityDescription(for: StaveScore(clef: .bass, keySignature: fSharpMajor, notes: []))
        #expect(descF == "Bass clef, 6 sharps")
        #expect(!descF.contains("F♯ major"))

        let descC = StaveLayout.accessibilityDescription(for: StaveScore(clef: .treble, keySignature: cMajor, notes: []))
        #expect(descC == "Treble clef, no sharps or flats")
    }

    @Test("Barline resets accidental state and breaks beams and tuplets")
    func barlineResetsAndBreaks() {
        let fSharp = Pitch(letter: .f, accidental: .sharp, octave: 5)
        let q1 = StaveNote(pitches: [fSharp], duration: 0.5, tupletNumber: 3)
        let q2 = StaveNote(pitches: [fSharp], duration: 0.5, tupletNumber: 3)
        let q3 = StaveNote(pitches: [fSharp], duration: 0.5, barlineBefore: true, tupletNumber: 3)
        let q4 = StaveNote(pitches: [fSharp], duration: 0.5, tupletNumber: 3)

        let notes = [q1, q2, q3, q4]
        let score = StaveScore(clef: .treble, notes: notes)

        // Barline resets accidental state so bar 2 reprints the sharp
        #expect(StaveLayout.resolvedAccidentals(for: score) == [[.sharp], [nil], [.sharp], [nil]])
        // Barline splits beam groups and tuplet runs
        #expect(StaveLayout.beamGroups(for: score) == [0..<2, 2..<4])
        let runs = StaveLayout.tupletRuns(notes: notes)
        #expect(runs.count == 2)
        #expect(runs[0].range == 0..<2 && runs[0].number == 3)
        #expect(runs[1].range == 2..<4 && runs[1].number == 3)
        // Bar numbering starts at 1
        #expect(StaveLayout.barNumbers(notes: notes) == [0: 1, 2: 2])
    }

    @Test("beamBreakBefore splits 8th/16th beams and beamCount classifies subdivisions")
    func beamBreaksAndCounts() {
        let s16 = StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 0.25)
        let s16Break = StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 0.25, beamBreakBefore: true)
        let score = StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [s16, s16, s16Break, s16])

        #expect(StaveLayout.beamGroups(for: score) == [0..<2, 2..<4])
        #expect(StaveLayout.beamCount(forDuration: 0.5) == 1)
        #expect(StaveLayout.beamCount(forDuration: 0.25) == 2)
        #expect(StaveLayout.beamCount(forDuration: 0.375) == 2)
        #expect(StaveLayout.beamCount(forDuration: 0.75) == 1)
        #expect(StaveLayout.beamCount(forDuration: 0.125) == 3)
        #expect(StaveLayout.beamCount(forDuration: 1.0) == 0)
    }

    @Test("beamGroups follows irregular 5/8, 7/8, compound /16, 3/8, and dotted-quaver + semiquaver grids")
    func irregularCompoundAndPartialBeamGroups() {
        let g4 = Pitch(letter: .g, octave: 4)
        let q = StaveNote(pitches: [g4], duration: 0.5)
        let s16 = StaveNote(pitches: [g4], duration: 0.25)
        let dq = StaveNote(pitches: [g4], duration: 0.75)

        let fiveEight = StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: Array(repeating: q, count: 5))
        #expect(StaveLayout.beamGroups(for: fiveEight) == [0..<3, 3..<5])

        let sevenEight = StaveScore(clef: .treble, timeSignature: TimeSignature(7, 8), notes: Array(repeating: q, count: 7))
        #expect(StaveLayout.beamGroups(for: sevenEight) == [0..<3, 3..<5, 5..<7])

        let sixSixteen = StaveScore(clef: .treble, timeSignature: TimeSignature(6, 16), notes: Array(repeating: s16, count: 6))
        #expect(StaveLayout.beamGroups(for: sixSixteen) == [0..<3, 3..<6])

        let threeEight = StaveScore(clef: .treble, timeSignature: TimeSignature(3, 8), notes: Array(repeating: q, count: 3))
        #expect(StaveLayout.beamGroups(for: threeEight) == [0..<3])

        let dottedFourFour = StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: [dq, s16, q, q])
        #expect(StaveLayout.beamGroups(for: dottedFourFour) == [0..<2, 2..<4])
    }

    @Test("Common time, cut time, and marcato map to distinct SMuFL glyphs")
    func timeSignatureStylesAndMarcatoGlyphs() throws {
        #expect(SMuFLGlyph.glyph(for: .marcato) == SMuFLGlyph.articMarcatoAbove)
        #expect(SMuFLGlyph.glyph(for: .marcato) != SMuFLGlyph.glyph(for: .accent))
        #expect(SMuFLGlyph.timeSigCommon == "\u{E08A}")
        #expect(SMuFLGlyph.timeSigCutCommon == "\u{E08B}")
        #expect(SMuFLGlyph.graceNoteAcciaccatura != SMuFLGlyph.graceNoteAppoggiatura)

        let common = TimeSignature(4, 4, style: .commonTime)
        #expect(common.style == .commonTime)
        let decodedLegacy = try JSONDecoder().decode(TimeSignature.self, from: Data(#"{"numerator":4,"denominator":4}"#.utf8))
        #expect(decodedLegacy.style == .numeric)
    }

    @Test("Dense single-bar scales wrap into two tetrachord systems on compact widths only")
    func denseSingleBarWrapping() {
        let cMajor = KeySignature(tonic: .c, mode: .major, accidentalsCount: 0)
        let eightNotes = (0..<8).map { idx in
            StaveNote(pitches: [Pitch(letter: NoteLetter.from(diatonicIndex: idx), octave: 4 + (idx == 7 ? 1 : 0))], duration: 4.0)
        }
        let scale = StaveScore(clef: .treble, keySignature: cMajor, notes: eightNotes)
        #expect(StaveLayout.shouldWrapDenseSingleBar(score: scale, availableWidth: 330) == true)
        #expect(StaveLayout.shouldWrapDenseSingleBar(score: scale, availableWidth: 600) == false)

        let split8 = StaveLayout.splitSingleBarIntoTwoSystems(notes: eightNotes)
        #expect(split8.map { $0.notes.count } == [4, 4])

        let thirteenNotes = Array(repeating: eightNotes[0], count: 13)
        let split13 = StaveLayout.splitSingleBarIntoTwoSystems(notes: thirteenNotes)
        #expect(split13.map { $0.notes.count } == [7, 6])
    }
}
