import Foundation

extension Accidental {
    var raised: Accidental? { Accidental(rawValue: rawValue + 1) }
    var lowered: Accidental? { Accidental(rawValue: rawValue - 1) }
}

/// Returns `"an"` or `"a"` for musical terms, interval names, and spoken note letters (A, E, F).
func indefiniteArticle(for phrase: String) -> String {
    let trimmed = phrase.trimmingCharacters(in: .whitespacesAndNewlines)
    guard let first = trimmed.first else { return "a" }
    let lower = trimmed.lowercased()
    if lower.hasPrefix("unison") || lower.hasPrefix("one") { return "a" }
    if ["a", "e", "i", "o", "u"].contains(String(first).lowercased()) { return "an" }
    // Spoken letter name "F" ("eff") takes "an" when standing as a pitch name.
    if first == "F" {
        let rest = trimmed.dropFirst()
        if rest.isEmpty || rest.first.map({ ["♯", "♭", "♮", "𝄪", "𝄫", "#", "b"].contains($0) }) == true {
            return "an"
        }
    }
    return "a"
}

extension Pitch {
    /// Pitch class that always prints its accidental, including ♮ (e.g. "D♮").
    var explicitName: String { "\(letter.rawValue)\(accidental.symbol)" }

    static func fromDiatonicStep(_ step: Int, accidental: Accidental = .natural) -> Pitch {
        let octave = Int(floor(Double(step) / 7.0))
        return Pitch(letter: NoteLetter.from(diatonicIndex: step), accidental: accidental, octave: octave)
    }

    /// Spells `midi` on the given diatonic step, or nil when it needs more than a double accidental.
    static func spelled(midi: Int, onDiatonicStep step: Int, allowDouble: Bool = true) -> Pitch? {
        let natural = Pitch.fromDiatonicStep(step)
        let raw = midi - natural.midiNumber
        guard let acc = Accidental(rawValue: raw), allowDouble || abs(raw) <= 1 else { return nil }
        return Pitch(letter: natural.letter, accidental: acc, octave: natural.octave)
    }
}

extension KeySignature {
    static func from(id: String) -> KeySignature? {
        allGrade5Keys.first { $0.id == id }
    }

    var tonicName: String {
        "\(tonic.rawValue)\(tonicAccidental == .natural ? "" : tonicAccidental.symbol)"
    }

    var tonicASCII: String { "\(tonic.rawValue)\(tonicAccidental.asciiSymbol)" }

    var accidentalSummary: String {
        let n = abs(accidentalsCount)
        if n == 0 { return "no sharps or flats" }
        return "\(n) \(accidentalsCount > 0 ? (n == 1 ? "sharp" : "sharps") : (n == 1 ? "flat" : "flats"))"
    }

    static let degreeNames = ["Tonic", "Supertonic", "Mediant", "Subdominant", "Dominant", "Submediant", "Leading note"]

    func letter(ofDegree degree: Int) -> NoteLetter {
        NoteLetter.from(diatonicIndex: tonic.diatonicIndex + degree - 1)
    }

    /// Degree accidental from the key signature, optionally raised a semitone (minor 6th/7th).
    func accidental(ofDegree degree: Int, raised: Bool = false) -> Accidental {
        let base = accidental(for: letter(ofDegree: degree))
        return raised ? (base.raised ?? base) : base
    }

    func pitch(ofDegree degree: Int, tonicOctave: Int, raised: Bool = false) -> Pitch {
        let step = tonicOctave * 7 + tonic.diatonicIndex + degree - 1
        return Pitch.fromDiatonicStep(step, accidental: accidental(ofDegree: degree, raised: raised))
    }

    /// Same mode, same number of accidentals but sharps↔flats (e.g. E major ↔ A♭ major).
    var sharpFlatTwin: KeySignature? {
        guard accidentalsCount != 0 else { return nil }
        return Self.allGrade5Keys.first { $0.mode == mode && $0.accidentalsCount == -accidentalsCount }
    }

    func neighbour(by delta: Int) -> KeySignature? {
        Self.allGrade5Keys.first { $0.mode == mode && $0.accidentalsCount == accidentalsCount + delta }
    }

    /// Close-position triad on `degree` (1-based); V in minor keys uses the raised leading note.
    /// `inversion`: 0 = root (a), 1 = first (b), 2 = second (c). Bass is placed on `bassStep`'s octave region.
    func triad(degree: Int, inversion: Int, bassNear targetStep: Int) -> [Pitch] {
        let toneDegrees = [degree, degree + 2, degree + 4].map { (($0 - 1) % 7) + 1 }
        let ordered = (0..<3).map { toneDegrees[($0 + inversion) % 3] }
        var pitches: [Pitch] = []
        var previousStep: Int?
        for toneDegree in ordered {
            let letterIndex = letter(ofDegree: toneDegree).diatonicIndex
            var step: Int
            if let prev = previousStep {
                step = prev + 1
                while ((step % 7) + 7) % 7 != letterIndex { step += 1 }
            } else {
                step = targetStep - 3
                while ((step % 7) + 7) % 7 != letterIndex { step += 1 }
            }
            let raise = mode == .minor && toneDegree == 7
            pitches.append(Pitch.fromDiatonicStep(step, accidental: accidental(ofDegree: toneDegree, raised: raise)))
            previousStep = step
        }
        return pitches
    }
}

extension TheoryCalculator {
    static let perfectFamilySimpleNumbers: Set<Int> = [1, 4, 5, 8]

    static func isPerfectFamily(_ number: Int) -> Bool {
        let simple = number > 8 ? ((number - 1) % 7) + 1 : number
        return perfectFamilySimpleNumbers.contains(simple)
    }

    static func qualities(forNumber number: Int) -> [String] {
        isPerfectFamily(number) ? ["Perfect", "Augmented", "Diminished"] : ["Major", "Minor", "Augmented", "Diminished"]
    }

    static func intervalLabel(quality: String, number: Int) -> String {
        "\(quality) \(ordinalLabel(number))"
    }

    static func ordinalLabel(_ n: Int) -> String {
        switch n {
        case 1: "unison"
        case 2: "2nd"
        case 3: "3rd"
        case 8: "octave"
        default: "\(n)th"
        }
    }

    /// Semitone size of a quality + number (supports compound intervals up to a 15th).
    static func semitones(quality: String, number: Int) -> Int? {
        let base: [Int: Int] = [1: 0, 2: 2, 3: 4, 4: 5, 5: 7, 6: 9, 7: 11, 8: 12]
        let simple = number > 8 ? ((number - 1) % 7) + 1 : number
        let octaves = number > 8 ? (number - 1) / 7 : 0
        guard let b = base[simple] else { return nil }
        let offset: Int? = isPerfectFamily(number)
            ? ["Perfect": 0, "Augmented": 1, "Diminished": -1][quality]
            : ["Major": 0, "Minor": -1, "Augmented": 1, "Diminished": -2][quality]
        guard let offset else { return nil }
        return b + offset + 12 * octaves
    }
}

extension TheoryCalculator.TransposingInstrument {
    /// Playback/label program for the stave ("Hear on …").
    var audioProgram: String {
        switch self {
        case .clarinetBb, .clarinetA: "clarinet"
        case .trumpetBb: "trumpet"
        case .hornInF: "horn"
        case .corAnglaisF: "cor anglais"
        }
    }
}

extension Array {
    var nilIfEmpty: Self? { isEmpty ? nil : self }
}

extension Clef {
    /// Plain-English stave location for a staff position (0 = bottom line … 8 = top line).
    public static func describe(position pos: Int) -> String {
        func nth(_ n: Int) -> String {
            switch n {
            case 1: "1st"
            case 2: "2nd"
            case 3: "3rd"
            default: "\(n)th"
            }
        }
        switch pos {
        case 0, 2, 4, 6, 8: return "\(nth(pos / 2 + 1)) line"
        case 1, 3, 5, 7: return "\(nth(pos / 2 + 1)) space"
        case -1: return "space just below the stave"
        case 9: return "space just above the stave"
        case let p where p < -1 && p % 2 == 0: return "\(nth(-p / 2)) ledger line below"
        case let p where p < -1: return "space below \(nth((-p - 1) / 2)) ledger line"
        case let p where p % 2 == 0: return "\(nth((p - 8) / 2)) ledger line above"
        default: return "space above \(nth((pos - 9) / 2)) ledger line"
        }
    }

    public func pitch(atPosition pos: Int, accidental: Accidental = .natural) -> Pitch {
        Pitch.fromDiatonicStep(bottomLineDiatonicStep + pos, accidental: accidental)
    }

    /// One-line reading anchor used in explanations.
    var anchorDescription: String {
        switch self {
        case .treble: "the 2nd line is the G above Middle C (G4)"
        case .bass: "the 4th line is the F below Middle C (F3)"
        case .alto: "the middle (3rd) line is Middle C"
        case .tenor: "the 4th line is Middle C"
        }
    }
}

extension DeckTerm {
    /// Matches the slug convention used by curriculum atom IDs (e.g. "mässig" → "m_ssig").
    var slug: String { Self.slug(for: term) }

    /// " (Italian)" etc.; signs are named in English, so they get no language tag.
    var languageNote: String { category == "signs" ? "" : " (\(language))" }

    static func slug(for label: String) -> String {
        label
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))
    }
}
