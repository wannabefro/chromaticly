import Foundation

public enum KeyMode: String, Codable, Sendable {
    case major
    case minor
}

public struct KeySignature: Codable, Hashable, Sendable, Identifiable {
    public let tonic: NoteLetter
    public let tonicAccidental: Accidental
    public let mode: KeyMode
    /// Positive = sharps (1...6), negative = flats (-1...-6), 0 = C major / A minor.
    public let accidentalsCount: Int

    public init(tonic: NoteLetter, tonicAccidental: Accidental = .natural, mode: KeyMode, accidentalsCount: Int) {
        self.tonic = tonic
        self.tonicAccidental = tonicAccidental
        self.mode = mode
        self.accidentalsCount = accidentalsCount
    }

    public var id: String { "\(tonic.rawValue)\(tonicAccidental.asciiSymbol)_\(mode.rawValue)" }

    public var displayName: String {
        let acc = tonicAccidental == .natural ? "" : tonicAccidental.symbol
        return "\(tonic.rawValue)\(acc) \(mode.rawValue)"
    }

    public static let sharpOrder: [NoteLetter] = [.f, .c, .g, .d, .a, .e, .b]
    public static let flatOrder: [NoteLetter] = [.b, .e, .a, .d, .g, .c, .f]

    /// The accidental applied to each letter by this key signature.
    public func accidental(for letter: NoteLetter) -> Accidental {
        if accidentalsCount > 0 {
            let active = Set(Self.sharpOrder.prefix(accidentalsCount))
            return active.contains(letter) ? .sharp : .natural
        } else if accidentalsCount < 0 {
            let active = Set(Self.flatOrder.prefix(-accidentalsCount))
            return active.contains(letter) ? .flat : .natural
        }
        return .natural
    }

    /// All ABRSM Grades 1–5 Major keys (up to 6 sharps / 6 flats).
    public static let allGrade5MajorKeys: [KeySignature] = [
        KeySignature(tonic: .c, tonicAccidental: .natural, mode: .major, accidentalsCount: 0),
        KeySignature(tonic: .g, tonicAccidental: .natural, mode: .major, accidentalsCount: 1),
        KeySignature(tonic: .d, tonicAccidental: .natural, mode: .major, accidentalsCount: 2),
        KeySignature(tonic: .a, tonicAccidental: .natural, mode: .major, accidentalsCount: 3),
        KeySignature(tonic: .e, tonicAccidental: .natural, mode: .major, accidentalsCount: 4),
        KeySignature(tonic: .b, tonicAccidental: .natural, mode: .major, accidentalsCount: 5),
        KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .major, accidentalsCount: 6),
        KeySignature(tonic: .f, tonicAccidental: .natural, mode: .major, accidentalsCount: -1),
        KeySignature(tonic: .b, tonicAccidental: .flat, mode: .major, accidentalsCount: -2),
        KeySignature(tonic: .e, tonicAccidental: .flat, mode: .major, accidentalsCount: -3),
        KeySignature(tonic: .a, tonicAccidental: .flat, mode: .major, accidentalsCount: -4),
        KeySignature(tonic: .d, tonicAccidental: .flat, mode: .major, accidentalsCount: -5),
        KeySignature(tonic: .g, tonicAccidental: .flat, mode: .major, accidentalsCount: -6),
    ]

    /// All ABRSM Grades 1–5 Minor keys (up to 6 sharps / 6 flats).
    public static let allGrade5MinorKeys: [KeySignature] = [
        KeySignature(tonic: .a, tonicAccidental: .natural, mode: .minor, accidentalsCount: 0),
        KeySignature(tonic: .e, tonicAccidental: .natural, mode: .minor, accidentalsCount: 1),
        KeySignature(tonic: .b, tonicAccidental: .natural, mode: .minor, accidentalsCount: 2),
        KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 3),
        KeySignature(tonic: .c, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 4),
        KeySignature(tonic: .g, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 5),
        KeySignature(tonic: .d, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 6),
        KeySignature(tonic: .d, tonicAccidental: .natural, mode: .minor, accidentalsCount: -1),
        KeySignature(tonic: .g, tonicAccidental: .natural, mode: .minor, accidentalsCount: -2),
        KeySignature(tonic: .c, tonicAccidental: .natural, mode: .minor, accidentalsCount: -3),
        KeySignature(tonic: .f, tonicAccidental: .natural, mode: .minor, accidentalsCount: -4),
        KeySignature(tonic: .b, tonicAccidental: .flat, mode: .minor, accidentalsCount: -5),
        KeySignature(tonic: .e, tonicAccidental: .flat, mode: .minor, accidentalsCount: -6),
    ]

    public static let allGrade5Keys: [KeySignature] = allGrade5MajorKeys + allGrade5MinorKeys

    /// Cumulative ABRSM Major keys for Grades 1–5.
    public static func majorKeys(for grade: ExamGrade) -> [KeySignature] {
        let maxCount: Int = switch grade {
        case .grade1: 2 // C, G, D (+2), F (-1)
        case .grade2: 3
        case .grade3: 4
        case .grade4: 5
        case .grade5: 6
        }
        if grade == .grade1 {
            return allGrade5MajorKeys.filter { [0, 1, 2, -1].contains($0.accidentalsCount) }
        }
        return allGrade5MajorKeys.filter { abs($0.accidentalsCount) <= maxCount }
    }

    /// Cumulative ABRSM Minor keys for Grades 1–5 (Grade 1 has no minor keys).
    public static func minorKeys(for grade: ExamGrade) -> [KeySignature] {
        switch grade {
        case .grade1:
            return []
        case .grade2:
            return allGrade5MinorKeys.filter { [0, 1, -1].contains($0.accidentalsCount) }
        case .grade3:
            return allGrade5MinorKeys.filter { abs($0.accidentalsCount) <= 4 }
        case .grade4:
            return allGrade5MinorKeys.filter { abs($0.accidentalsCount) <= 5 }
        case .grade5:
            return allGrade5MinorKeys
        }
    }

    public static func keys(for grade: ExamGrade) -> [KeySignature] {
        majorKeys(for: grade) + minorKeys(for: grade)
    }

    /// Relative minor for a major key (and vice versa).
    public var relativePair: KeySignature? {
        let pool = mode == .major ? Self.allGrade5MinorKeys : Self.allGrade5MajorKeys
        return pool.first { $0.accidentalsCount == accidentalsCount }
    }
}

public enum ScaleVariant: String, Codable, Sendable {
    case major
    case harmonicMinor = "harmonic minor"
    case melodicMinorAscending = "melodic minor"
}

public enum TheoryCalculator {
    /// Computes the exact ABRSM interval name between two pitches (supports simple & compound up to 15th).
    public static func intervalName(from lower: Pitch, to upper: Pitch) -> String {
        let (lo, hi) = (lower.diatonicStep, lower.midiNumber) <= (upper.diatonicStep, upper.midiNumber) ? (lower, upper) : (upper, lower)
        let diatonicDistance = hi.diatonicStep - lo.diatonicStep + 1 // 1 = unison, 8 = octave, 9 = 9th
        let semitones = hi.midiNumber - lo.midiNumber

        let isCompound = diatonicDistance > 8
        let simpleNumber = isCompound ? ((diatonicDistance - 1) % 7) + 1 : diatonicDistance
        let simpleSemitones = isCompound ? semitones - 12 * ((diatonicDistance - 1) / 7) : semitones

        let quality = intervalQuality(number: simpleNumber, semitones: simpleSemitones)
        let numberLabel = ordinal(diatonicDistance)
        if isCompound {
            return "\(quality) \(numberLabel)"
        }
        return "\(quality) \(numberLabel)"
    }

    private static func intervalQuality(number: Int, semitones: Int) -> String {
        // Expected major/perfect semitones for 1..8
        let expected: [Int: Int] = [1: 0, 2: 2, 3: 4, 4: 5, 5: 7, 6: 9, 7: 11, 8: 12]
        let isPerfectFamily = [1, 4, 5, 8].contains(number)
        let base = expected[number] ?? 0
        let diff = semitones - base

        if isPerfectFamily {
            switch diff {
            case 0: return "Perfect"
            case 1: return "Augmented"
            case 2: return "Doubly augmented"
            case -1: return "Diminished"
            case -2: return "Doubly diminished"
            default: return "Chromatic"
            }
        } else {
            switch diff {
            case 0: return "Major"
            case -1: return "Minor"
            case -2: return "Diminished"
            case 1: return "Augmented"
            default: return "Chromatic"
            }
        }
    }

    private static func ordinal(_ n: Int) -> String {
        switch n {
        case 1: "unison"
        case 2: "2nd"
        case 3: "3rd"
        case 8: "octave"
        default: "\(n)th"
        }
    }

    /// Transposes a pitch by an exact diatonic interval and semitone offset (preserves enharmonic spelling).
    public static func transpose(
        _ pitch: Pitch,
        diatonicSteps: Int,
        semitones: Int
    ) -> Pitch {
        let newDiatonic = pitch.diatonicStep + diatonicSteps
        let newLetter = NoteLetter.from(diatonicIndex: newDiatonic)
        let newOctave = Int(floor(Double(newDiatonic) / 7.0))
        let targetMidi = pitch.midiNumber + semitones
        let naturalMidi = (newOctave + 1) * 12 + newLetter.naturalSemitone
        let accRaw = targetMidi - naturalMidi
        let acc = Accidental(rawValue: accRaw) ?? .natural
        return Pitch(letter: newLetter, accidental: acc, octave: newOctave)
    }

    /// Transposing instrument concert <-> written pitch helper (ABRSM Grade 5: Bb, A, F).
    public enum TransposingInstrument: String, Codable, CaseIterable, Sendable, Identifiable {
        case clarinetBb = "Clarinet in B♭"
        case trumpetBb = "Trumpet in B♭"
        case clarinetA = "Clarinet in A"
        case hornInF = "Horn in F"
        case corAnglaisF = "Cor Anglais in F"

        public var id: String { rawValue }

        /// Interval from concert pitch UP to written pitch.
        public var writtenAboveConcert: (diatonicSteps: Int, semitones: Int) {
            switch self {
            case .clarinetBb, .trumpetBb: return (1, 2) // Major 2nd higher
            case .clarinetA: return (2, 3)              // Minor 3rd higher
            case .hornInF, .corAnglaisF: return (4, 7)  // Perfect 5th higher
            }
        }

        public func writtenFromConcert(_ concert: Pitch) -> Pitch {
            transpose(concert, diatonicSteps: writtenAboveConcert.diatonicSteps, semitones: writtenAboveConcert.semitones)
        }

        public func concertFromWritten(_ written: Pitch) -> Pitch {
            transpose(written, diatonicSteps: -writtenAboveConcert.diatonicSteps, semitones: -writtenAboveConcert.semitones)
        }
    }
}
