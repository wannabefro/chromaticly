import Foundation

public enum NoteLetter: String, Codable, CaseIterable, Sendable {
    case c = "C", d = "D", e = "E", f = "F", g = "G", a = "A", b = "B"

    public var diatonicIndex: Int {
        switch self {
        case .c: 0
        case .d: 1
        case .e: 2
        case .f: 3
        case .g: 4
        case .a: 5
        case .b: 6
        }
    }

    public var naturalSemitone: Int {
        switch self {
        case .c: 0
        case .d: 2
        case .e: 4
        case .f: 5
        case .g: 7
        case .a: 9
        case .b: 11
        }
    }

    public static func from(diatonicIndex: Int) -> NoteLetter {
        let mod = ((diatonicIndex % 7) + 7) % 7
        return allCases[mod]
    }
}

public enum Accidental: Int, Codable, CaseIterable, Sendable {
    case doubleFlat = -2
    case flat = -1
    case natural = 0
    case sharp = 1
    case doubleSharp = 2

    public var symbol: String {
        switch self {
        case .doubleFlat: "𝄫"
        case .flat: "♭"
        case .natural: "♮"
        case .sharp: "♯"
        case .doubleSharp: "𝄪"
        }
    }

    public var asciiSymbol: String {
        switch self {
        case .doubleFlat: "bb"
        case .flat: "b"
        case .natural: ""
        case .sharp: "#"
        case .doubleSharp: "x"
        }
    }
}

public struct Pitch: Codable, Hashable, Sendable, Comparable {
    public let letter: NoteLetter
    public let accidental: Accidental
    public let octave: Int

    public init(letter: NoteLetter, accidental: Accidental = .natural, octave: Int) {
        self.letter = letter
        self.accidental = accidental
        self.octave = octave
    }

    /// MIDI note number where C4 (Middle C) = 60.
    public var midiNumber: Int {
        (octave + 1) * 12 + letter.naturalSemitone + accidental.rawValue
    }

    /// Continuous diatonic step where C4 = 28 (4 * 7 + 0).
    public var diatonicStep: Int {
        octave * 7 + letter.diatonicIndex
    }

    public var displayName: String {
        "\(letter.rawValue)\(accidental == .natural ? "" : accidental.symbol)\(octave)"
    }

    public var pitchClassName: String {
        "\(letter.rawValue)\(accidental == .natural ? "" : accidental.symbol)"
    }

    public static func < (lhs: Pitch, rhs: Pitch) -> Bool {
        lhs.midiNumber < rhs.midiNumber
    }

    public static let middleC = Pitch(letter: .c, accidental: .natural, octave: 4)
}

public enum Clef: String, Codable, CaseIterable, Sendable, Identifiable {
    case treble
    case alto
    case tenor
    case bass

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .treble: "Treble"
        case .alto: "Alto"
        case .tenor: "Tenor"
        case .bass: "Bass"
        }
    }

    /// Diatonic step (C4 = 28) of the bottom line of the 5-line stave.
    public var bottomLineDiatonicStep: Int {
        switch self {
        case .treble: 30 // E4 (C4 = 28 -> -2)
        case .alto: 24   // F3 = 3*7+3 = 24 (C4 = 28 -> +4, 3rd line)
        case .tenor: 22  // D3 = 3*7+1 = 22 (C4 = 28 -> +6, 4th line)
        case .bass: 18   // G2 = 2*7+4 = 18 (C4 = 28 -> +10, 1 ledger above)
        }
    }

    /// Staff line index (0 = bottom line ... 4 = top line) where Middle C (C4 = 28) sits.
    /// Returns nil for treble/bass where C4 sits on a ledger line outside the 5-line stave.
    public var middleCLineIndex: Double? {
        switch self {
        case .treble: -1.0 // one ledger line below
        case .alto: 2.0    // 3rd line
        case .tenor: 3.0   // 4th line
        case .bass: 5.0    // one ledger line above
        }
    }

    /// Staff position in half-steps (line/space) relative to bottom line = 0.
    public func staffPosition(for pitch: Pitch) -> Int {
        pitch.diatonicStep - bottomLineDiatonicStep
    }
}
