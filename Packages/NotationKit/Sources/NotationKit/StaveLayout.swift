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
        resolvedAccidentals(notes: score.notes, keySignature: score.keySignature)
    }

    public static func resolvedAccidentals(notes: [StaveNote], keySignature: KeySignature?) -> [[Accidental?]] {
        var barState: [PitchSlot: Accidental] = [:]
        var result: [[Accidental?]] = []
        result.reserveCapacity(notes.count)

        for note in notes {
            if note.barlineBefore {
                barState.removeAll()
            }
            if note.isRest || note.pitches.isEmpty {
                result.append([])
                continue
            }

            var noteAccidentals: [Accidental?] = []
            noteAccidentals.reserveCapacity(note.pitches.count)

            for pitch in note.pitches {
                let slot = PitchSlot(letter: pitch.letter, octave: pitch.octave)
                let keyDefault = keySignature?.accidental(for: pitch.letter) ?? .natural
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

    /// Groups consecutive single-pitch non-rest sub-crotchet notes (8th, 16th, 32nd) into beat-sized beam groups.
    /// Respects explicit `beamBreakBefore`, `barlineBefore`, and tuplet boundaries.
    public static func beamGroups(for score: StaveScore) -> [Range<Int>] {
        beamGroups(notes: score.notes, timeSignature: score.timeSignature)
    }

    public static func beamGroups(notes: [StaveNote], timeSignature: TimeSignature?) -> [Range<Int>] {
        let isBeamable: (StaveNote) -> Bool = { note in
            !note.isRest && note.pitches.count == 1 && note.duration > 0.05 && note.duration < 0.9
        }
        let boundaries = beamGroupBoundaries(for: timeSignature)
        var groupIndexByNote = Array(repeating: 0, count: notes.count)
        var barElapsed = 0.0
        for idx in notes.indices {
            if idx > 0 && notes[idx].barlineBefore {
                barElapsed = 0.0
            }
            groupIndexByNote[idx] = beamGroupIndex(at: barElapsed, boundaries: boundaries)
            barElapsed += notes[idx].duration
        }

        var groups: [Range<Int>] = []
        var i = 0
        while i < notes.count {
            guard isBeamable(notes[i]) else {
                i += 1
                continue
            }
            let tuplet = notes[i].tupletNumber
            let startGroup = groupIndexByNote[i]
            var end = i + 1
            while end < notes.count
                && !notes[end].barlineBefore
                && !notes[end].beamBreakBefore
                && isBeamable(notes[end])
                && notes[end].tupletNumber == tuplet
                && (tuplet != nil ? (end - i) < tuplet! : groupIndexByNote[end] == startGroup) {
                end += 1
            }
            if end - i >= 2 {
                groups.append(i..<end)
            }
            i = end
        }
        return groups
    }

    private static func beamGroupBoundaries(for timeSignature: TimeSignature?) -> [Double]? {
        guard let ts = timeSignature else { return nil }
        switch (ts.numerator, ts.denominator) {
        case (6, 8): return [1.5, 3.0]
        case (9, 8): return [1.5, 3.0, 4.5]
        case (12, 8): return [1.5, 3.0, 4.5, 6.0]
        case (6, 16): return [0.75, 1.5]
        case (9, 16): return [0.75, 1.5, 2.25]
        case (12, 16): return [0.75, 1.5, 2.25, 3.0]
        case (5, 8): return [1.5, 2.5]
        case (7, 8): return [1.5, 2.5, 3.5]
        case (3, 8): return [1.5]
        default: return nil
        }
    }

    private static func beamGroupIndex(at barElapsed: Double, boundaries: [Double]?) -> Int {
        let eps = 1e-4
        guard let boundaries else {
            return Int(floor((barElapsed + eps) / 1.0))
        }
        for (idx, boundary) in boundaries.enumerated() where barElapsed < boundary - eps {
            return idx
        }
        return boundaries.count
    }

    /// Groups consecutive notes sharing the same non-nil `tupletNumber` without crossing barlines.
    public static func tupletRuns(notes: [StaveNote]) -> [(range: Range<Int>, number: Int)] {
        var runs: [(Range<Int>, Int)] = []
        var i = 0
        while i < notes.count {
            guard let num = notes[i].tupletNumber else {
                i += 1
                continue
            }
            var end = i + 1
            while end < notes.count && !notes[end].barlineBefore && notes[end].tupletNumber == num {
                end += 1
            }
            if end - i >= 2 {
                runs.append((i..<end, num))
            }
            i = end
        }
        return runs
    }

    /// Maps the first note index of each bar (`0` and every `barlineBefore == true`) to 1-based bar numbers
    /// when the score contains at least one internal barline or starts beyond bar 1.
    public static func barNumbers(notes: [StaveNote], startingAt: Int = 1) -> [Int: Int] {
        guard !notes.isEmpty, (startingAt > 1 || notes.contains(where: \.barlineBefore)) else { return [:] }
        var map: [Int: Int] = [0: startingAt]
        var bar = startingAt
        for i in 1..<notes.count where notes[i].barlineBefore {
            bar += 1
            map[i] = bar
        }
        return map
    }

    /// A slice of a multi-bar score representing one engraved horizontal system.
    public struct SystemSlice: Sendable {
        public let notes: [StaveNote]
        public let startingBarNumber: Int
        public let noteIndexOffset: Int
    }

    /// Splits a multi-bar `notes` array into systems of at most `maxBarsPerSystem` bars,
    /// stripping `barlineBefore` on each continuation system's leading note.
    public static func splitIntoSystems(notes: [StaveNote], maxBarsPerSystem: Int) -> [SystemSlice] {
        guard !notes.isEmpty, maxBarsPerSystem > 0 else { return [] }
        var barStarts: [Int] = [0]
        for idx in 1..<notes.count where notes[idx].barlineBefore {
            barStarts.append(idx)
        }
        guard barStarts.count > maxBarsPerSystem else {
            return [SystemSlice(notes: notes, startingBarNumber: 1, noteIndexOffset: 0)]
        }

        var slices: [SystemSlice] = []
        var barOffset = 0
        while barOffset < barStarts.count {
            let startIdx = barStarts[barOffset]
            let endBarOffset = min(barStarts.count, barOffset + maxBarsPerSystem)
            let endIdx = endBarOffset < barStarts.count ? barStarts[endBarOffset] : notes.count
            var sliceNotes = Array(notes[startIdx..<endIdx])
            if barOffset > 0, let first = sliceNotes.first, first.barlineBefore {
                sliceNotes[0] = StaveNote(
                    pitches: first.pitches,
                    duration: first.duration,
                    isRest: first.isRest,
                    printedAccidental: first.printedAccidental,
                    isHighlighted: first.isHighlighted,
                    barlineBefore: false,
                    ornament: first.ornament,
                    articulation: first.articulation,
                    annotation: first.annotation,
                    tupletNumber: first.tupletNumber,
                    tiedToNext: first.tiedToNext,
                    beamBreakBefore: first.beamBreakBefore,
                    dynamicMark: first.dynamicMark
                )
            }
            slices.append(SystemSlice(
                notes: sliceNotes,
                startingBarNumber: barOffset + 1,
                noteIndexOffset: startIdx
            ))
            barOffset = endBarOffset
        }
        return slices
    }

    /// Wraps dense single-bar scores (such as 8-note scales) into two systems on compact widths.
    public static func shouldWrapDenseSingleBar(score: StaveScore, availableWidth: CGFloat) -> Bool {
        guard score.notes.count >= 7,
              !score.notes.contains(where: \.barlineBefore),
              score.secondaryNotes == nil else {
            return false
        }
        let headerReserve = 52.0
            + CGFloat(abs(score.keySignature?.accidentalsCount ?? 0)) * 9.5
            + (score.timeSignature != nil ? 22.0 : 0.0)
        return (availableWidth - 28.0 - headerReserve) / CGFloat(score.notes.count) < 35.0
    }

    /// Splits a single-bar `notes` array evenly into two horizontal systems (e.g. 8 → [4, 4], 13 → [7, 6]).
    public static func splitSingleBarIntoTwoSystems(notes: [StaveNote]) -> [SystemSlice] {
        guard notes.count >= 2 else {
            return notes.isEmpty ? [] : [SystemSlice(notes: notes, startingBarNumber: 1, noteIndexOffset: 0)]
        }
        let mid = (notes.count + 1) / 2
        return [
            SystemSlice(notes: Array(notes[0..<mid]), startingBarNumber: 1, noteIndexOffset: 0),
            SystemSlice(notes: Array(notes[mid..<notes.count]), startingBarNumber: 1, noteIndexOffset: mid),
        ]
    }

    /// Duration-weighted horizontal note positions with balanced barline breathing room
    /// and extra clearance before printed accidentals.
    public static func rhythmicNotePositions(
        notes: [StaveNote],
        resolvedAccidentals: [[Accidental?]],
        noteAreaStart: CGFloat,
        rightMargin: CGFloat,
        staffSpacing: CGFloat,
        hasClosingBarline: Bool,
        showFinalBarline: Bool
    ) -> (noteXs: [CGFloat], barlineXs: [Int: CGFloat]) {
        guard !notes.isEmpty else { return ([], [:]) }

        let weights: [CGFloat] = notes.map { note in
            CGFloat(pow(max(0.25, note.duration), 0.42))
        }
        let totalWeight = max(0.1, weights.reduce(0, +))

        let preBarGap = staffSpacing * 0.55
        let postBarGap = staffSpacing * 1.15
        let accBarExtra = staffSpacing * 0.85
        let midBarAccExtra = staffSpacing * 0.55
        let breveExtra = staffSpacing * 0.8
        let rightPad = staffSpacing * ((hasClosingBarline || showFinalBarline) ? 1.45 : 0.95)

        var fixedExtra: CGFloat = 0
        var hasAccByIndex: [Bool] = []
        for idx in notes.indices {
            let hasAcc = idx < resolvedAccidentals.count && resolvedAccidentals[idx].contains { $0 != nil }
            hasAccByIndex.append(hasAcc)
            if idx > 0 && notes[idx].barlineBefore {
                fixedExtra += preBarGap + postBarGap + (hasAcc ? accBarExtra : 0)
            } else if hasAcc && idx > 0 {
                fixedExtra += midBarAccExtra
            }
            if idx > 0 && notes[idx - 1].duration >= 7.5 {
                fixedExtra += breveExtra
            }
        }

        let elasticWidth = max(CGFloat(notes.count) * staffSpacing * 1.15, rightMargin - noteAreaStart - rightPad - fixedExtra)
        let scale = elasticWidth / totalWeight

        var noteXs: [CGFloat] = []
        var barlineXs: [Int: CGFloat] = [:]
        var cursor = noteAreaStart

        for idx in notes.indices {
            let slotW = weights[idx] * scale
            if idx > 0 && notes[idx].barlineBefore {
                cursor += preBarGap
                barlineXs[idx] = cursor
                cursor += postBarGap + (hasAccByIndex[idx] ? accBarExtra : 0)
            } else if hasAccByIndex[idx] && idx > 0 {
                cursor += midBarAccExtra
            }
            if idx > 0 && notes[idx - 1].duration >= 7.5 {
                cursor += breveExtra
            }
            // Place notehead at the left-balanced optical center of its rhythmic slot.
            noteXs.append(cursor + slotW * 0.42)
            cursor += slotW
        }

        return (noteXs, barlineXs)
    }

    /// Beam count (1 = 8th, 2 = 16th, 3 = 32nd) for a note duration.
    public static func beamCount(forDuration duration: Double) -> Int {
        if duration <= 0.175 { return 3 }
        if duration <= 0.4 { return 2 }
        if duration < 0.9 { return 1 }
        return 0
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
