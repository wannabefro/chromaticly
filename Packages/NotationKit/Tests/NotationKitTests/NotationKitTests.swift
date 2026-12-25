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

    @Test("Tenor clef sharp key signature places F# on bottom space (pos 2) and never drops below the stave")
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
}
