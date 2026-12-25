import Foundation
import MusicTheoryCore

/// Pure, testable engraving layout rules following ABRSM / Elaine Gould (*Behind Bars*) standards.
public enum StaveLayout {
    /// Canonical staff positions (0 = bottom line ... 8 = top line, 9 = space above top line)
    /// for up to 7 sharps (F C G D A E B) or 7 flats (B E A D G C F) in each clef.
    public static func keySignatureStaffPositions(for keySignature: KeySignature, clef: Clef) -> [Int] {
        let count = min(7, abs(keySignature.accidentalsCount))
        guard count > 0 else { return [] }
        let isSharp = keySignature.accidentalsCount > 0
        let table: [Int] = switch (clef, isSharp) {
        case (.treble, true):  [8, 5, 9, 6, 3, 7, 4] // F5 C5 G5 D5 A4 E5 B4
        case (.treble, false): [4, 7, 3, 6, 2, 5, 1] // B4 E5 A4 D5 G4 C5 F4
        case (.bass, true):    [6, 3, 7, 4, 1, 5, 2] // F3 C3 G3 D3 A2 E3 B2
        case (.bass, false):   [2, 5, 1, 4, 0, 3, -1] // B2 E3 A2 D3 G2 C3 F2
        case (.alto, true):    [7, 4, 8, 5, 2, 6, 3] // F4 C4 G4 D4 A3 E4 B3
        case (.alto, false):   [3, 6, 2, 5, 1, 4, 0] // B3 E4 A3 D4 G3 C4 F3
        case (.tenor, true):   [2, 6, 3, 7, 4, 8, 5] // F3 C4 G3 D4 A3 E4 B3
        case (.tenor, false):  [5, 8, 4, 7, 3, 6, 2] // B3 E4 A3 D4 G3 C4 F3
        }
        return Array(table.prefix(count))
    }

    private struct PitchSlot: Hashable {
        let letter: NoteLetter
        let octave: Int
    }

    /// Resolves which accidental (if any) must be engraved before each pitch in each note,
    /// accounting for the key signature, explicit single-note overrides, and bar-level accidental state.
    public static func resolvedAccidentals(for score: StaveScore) -> [[Accidental?]] {
        var barState: [PitchSlot: Accidental] = [:]
        var result: [[Accidental?]] = []
        result.reserveCapacity(score.notes.count)

        for note in score.notes {
            if note.isRest || note.pitches.isEmpty {
                result.append([])
                continue
            }

            var noteAccidentals: [Accidental?] = []
            noteAccidentals.reserveCapacity(note.pitches.count)

            for pitch in note.pitches {
                let slot = PitchSlot(letter: pitch.letter, octave: pitch.octave)
                let keyDefault = score.keySignature?.accidental(for: pitch.letter) ?? .natural
                let active = barState[slot] ?? keyDefault

                if note.pitches.count == 1, let explicit = note.printedAccidental {
                    noteAccidentals.append(explicit)
                    barState[slot] = explicit
                } else if pitch.accidental != active {
                    noteAccidentals.append(pitch.accidental)
                    barState[slot] = pitch.accidental
                } else {
                    noteAccidentals.append(nil)
                }
            }
            result.append(noteAccidentals)
        }
        return result
    }

    /// Returns horizontal notehead offset multipliers (in notehead-widths) for pitches in a chord/interval
    /// so diatonic 2nds sit cleanly side-by-side instead of colliding.
    public static func noteheadHorizontalOffsets(positions: [Int], stemDown: Bool) -> [CGFloat] {
        guard positions.count > 1 else {
            return Array(repeating: 0, count: positions.count)
        }
        let indexed = positions.enumerated().sorted { $0.element < $1.element }
        var offsets = Array(repeating: CGFloat(0), count: positions.count)

        if stemDown {
            var prevShifted = false
            for i in stride(from: indexed.count - 2, through: 0, by: -1) {
                let upper = indexed[i + 1]
                let lower = indexed[i]
                if upper.element - lower.element <= 1 && !prevShifted {
                    offsets[lower.offset] = -1.0
                    prevShifted = true
                } else {
                    prevShifted = false
                }
            }
        } else {
            var prevShifted = false
            for i in 1..<indexed.count {
                let lower = indexed[i - 1]
                let upper = indexed[i]
                if upper.element - lower.element <= 1 && !prevShifted {
                    offsets[upper.offset] = 1.0
                    prevShifted = true
                } else {
                    prevShifted = false
                }
            }
        }
        return offsets
    }

    /// Returns horizontal column indices (0 = closest to notehead, 1 = shifted left, etc.)
    /// so accidentals on close pitches in a chord/interval never overlap vertically.
    public static func accidentalColumns(positions: [Int], accidentals: [Accidental?]) -> [Int] {
        var columns = Array(repeating: 0, count: positions.count)
        let activeIndices = positions.indices
            .filter { accidentals[$0] != nil }
            .sorted { positions[$0] > positions[$1] } // top-down placement

        var occupiedInColumn: [[Int]] = []
        for idx in activeIndices {
            let pos = positions[idx]
            var placedColumn = 0
            while true {
                if placedColumn >= occupiedInColumn.count {
                    occupiedInColumn.append([pos])
                    break
                }
                // Two accidentals collide vertically if within 5 half-steps of each other in the same column
                let collides = occupiedInColumn[placedColumn].contains { abs($0 - pos) <= 5 }
                if !collides {
                    occupiedInColumn[placedColumn].append(pos)
                    break
                }
                placedColumn += 1
            }
            columns[idx] = placedColumn
        }
        return columns
    }

    /// Groups consecutive single-pitch non-rest quavers into beat-sized beam groups.
    /// Uses groups of 3 in compound metres (6/8, 9/8, 12/8) and pairs of 2 otherwise.
    public static func beamGroups(for score: StaveScore) -> [Range<Int>] {
        let isCompound = score.timeSignature.map {
            ($0.numerator == 6 || $0.numerator == 9 || $0.numerator == 12) && $0.denominator == 8
        } ?? false
        let maxGroupSize = isCompound ? 3 : 2
        let isBeamable: (StaveNote) -> Bool = { note in
            !note.isRest && note.pitches.count == 1 && note.duration > 0.35 && note.duration < 0.9
        }

        var groups: [Range<Int>] = []
        var i = 0
        while i < score.notes.count {
            guard isBeamable(score.notes[i]) else {
                i += 1
                continue
            }
            var end = i + 1
            while end < score.notes.count && isBeamable(score.notes[end]) && (end - i) < maxGroupSize {
                end += 1
            }
            if end - i >= 2 {
                groups.append(i..<end)
            }
            i = end
        }
        return groups
    }

    /// Accessible description of what is visually engraved on the stave without spoiling key names.
    public static func accessibilityDescription(for score: StaveScore) -> String {
        let clefPart = "\(score.clef.title) clef"
        let keyPart: String = score.keySignature.map { key in
            let n = abs(key.accidentalsCount)
            if n == 0 { return ", no sharps or flats" }
            let word = key.accidentalsCount > 0 ? (n == 1 ? "sharp" : "sharps") : (n == 1 ? "flat" : "flats")
            return ", \(n) \(word)"
        } ?? ""
        let timePart = score.timeSignature.map { ", \($0.display) time signature" } ?? ""
        return "\(clefPart)\(keyPart)\(timePart)"
    }
}
