import Foundation

/// Supported ABRSM Online Music Theory exam grades (Grades 1–5, cumulative syllabus).
public enum ExamGrade: Int, Codable, CaseIterable, Sendable, Identifiable, Comparable {
    case grade1 = 1
    case grade2 = 2
    case grade3 = 3
    case grade4 = 4
    case grade5 = 5

    public var id: Int { rawValue }

    public static func < (lhs: ExamGrade, rhs: ExamGrade) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var title: String { "Grade \(rawValue)" }

    public var shortLabel: String { "Grade \(rawValue)" }

    public var subtitle: String {
        switch self {
        case .grade1: "Treble & bass · C, G, D, F major · simple time"
        case .grade2: "Triplets · A, B♭, E♭ major · A, E, D minor"
        case .grade3: "6/8, 9/8, 12/8 · octave transposition · M/m/P intervals"
        case .grade4: "Alto clef · 5♯/5♭ · double accidentals · primary triads"
        case .grade5: "Tenor clef · 6♯/6♭ · inversions & cadences · 75 marks"
        }
    }

    /// Official ABRSM online exam duration: 90 mins for Grades 1–3, 2 hours for Grades 4–5.
    public var mockDurationSeconds: Int {
        rawValue <= 3 ? 5400 : 7200
    }

    public var mockDurationLabel: String {
        rawValue <= 3 ? "90 MINUTES" : "2 HOURS"
    }
}

/// The seven sections of the 75-mark ABRSM Online Music Theory paper (Grades 1–5).
public enum Grade5Section: String, Codable, CaseIterable, Sendable, Identifiable {
    case keysAndScales = "scales_keys"
    case pitchAndTransposition = "pitch"
    case rhythm = "rhythm"
    case intervals = "intervals"
    case chordsAndCadences = "chords"
    case termsAndSigns = "terms_signs"
    case musicInContext = "context"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .keysAndScales: "Keys and scales"
        case .pitchAndTransposition: "Pitch and transposition"
        case .rhythm: "Rhythm"
        case .intervals: "Intervals"
        case .chordsAndCadences: "Chords and cadences"
        case .termsAndSigns: "Terms and signs"
        case .musicInContext: "Music in context"
        }
    }

    /// Exact mark allocation on the 75-mark Grade 5 paper.
    public var maxMarks: Int {
        switch self {
        case .keysAndScales: 15
        default: 10
        }
    }

    /// Per-section safe mastery floor (~70% rounded up: 11/15 for Keys & Scales, 7/10 for others = 53/75).
    public var masteryFloor: Int {
        switch self {
        case .keysAndScales: 11
        default: 7
        }
    }

    /// Display order matching the Readiness Dashboard.
    public static let dashboardOrder: [Grade5Section] = [
        .keysAndScales,
        .pitchAndTransposition,
        .rhythm,
        .intervals,
        .chordsAndCadences,
        .termsAndSigns,
        .musicInContext,
    ]
}

public enum ExamBand: String, Codable, Sendable {
    case belowPass = "Below Pass"
    case pass = "Pass"
    case merit = "Merit"
    case distinction = "Distinction"

    public static func forScore(_ score: Int, outOf total: Int = 75) -> ExamBand {
        guard total == 75 else {
            let pct = Double(score) / Double(max(1, total))
            if pct >= 65.0 / 75.0 { return .distinction }
            if pct >= 60.0 / 75.0 { return .merit }
            if pct >= 50.0 / 75.0 { return .pass }
            return .belowPass
        }
        if score >= 65 { return .distinction }
        if score >= 60 { return .merit }
        if score >= 50 { return .pass }
        return .belowPass
    }
}

public enum TerminologyStandard: String, Codable, CaseIterable, Sendable {
    case uk
    case us

    public func noteName(for ukName: String) -> String {
        guard self == .us else { return ukName }
        switch ukName.lowercased() {
        case "semibreve": return "whole note"
        case "minim": return "half note"
        case "crotchet": return "quarter note"
        case "quaver": return "eighth note"
        case "semiquaver": return "sixteenth note"
        case "demisemiquaver": return "thirty-second note"
        case "bar": return "measure"
        case "barline": return "bar line"
        default: return ukName
        }
    }

    private static let usReplacements: [(regex: NSRegularExpression, replacement: String)] = {
        let pairs: [(String, String)] = [
            (#"\bdemisemiquaver rests\b"#, "thirty-second rests"),
            (#"\bdemisemiquaver rest\b"#, "thirty-second rest"),
            (#"\bsemiquaver rests\b"#, "sixteenth rests"),
            (#"\bsemiquaver rest\b"#, "sixteenth rest"),
            (#"\bquaver rests\b"#, "eighth rests"),
            (#"\bbreve\s*\(double whole note\)"#, "double whole note"),
            (#"\bdemisemiquavers\s*\(32nd notes\)"#, "thirty-second notes"),
            (#"\bdotted-crotchet beats\b"#, "dotted-quarter beats"),
            (#"\bdotted-crotchet beat\b"#, "dotted-quarter beat"),
            (#"\bcrotchet beats\b"#, "quarter-note beats"),
            (#"\bcrotchet beat\b"#, "quarter-note beat"),
            (#"\bquaver beats\b"#, "eighth-note beats"),
            (#"\bquaver beat\b"#, "eighth-note beat"),
            (#"\bminim beats\b"#, "half-note beats"),
            (#"\bminim-beat\b"#, "half-note-beat"),
            (#"\bminim beat\b"#, "half-note beat"),
            (#"\bquaver rest\b"#, "eighth rest"),
            (#"\bcrotchet rests\b"#, "quarter rests"),
            (#"\bcrotchet rest\b"#, "quarter rest"),
            (#"\bminim rests\b"#, "half rests"),
            (#"\bminim rest\b"#, "half rest"),
            (#"\bsemibreve rests\b"#, "whole rests"),
            (#"\bsemibreve rest\b"#, "whole rest"),
            (#"\bdemisemiquavers\b"#, "thirty-second notes"),
            (#"\bdemisemiquaver\b"#, "thirty-second note"),
            (#"\bsemiquavers\b"#, "sixteenth notes"),
            (#"\bsemiquaver\b"#, "sixteenth note"),
            (#"\bquavers\b"#, "eighth notes"),
            (#"\bquaver\b"#, "eighth note"),
            (#"\bcrotchets\b"#, "quarter notes"),
            (#"\bcrotchet\b"#, "quarter note"),
            (#"\bminims\b"#, "half notes"),
            (#"\bminim\b"#, "half note"),
            (#"\bsemibreves\b"#, "whole notes"),
            (#"\bsemibreve\b"#, "whole note"),
            (#"\bbreves\b"#, "double whole notes"),
            (#"(?<!alla\s)\bbreve\b"#, "double whole note"),
            (#"\b1st & 2nd time bars\b"#, "1st & 2nd endings"),
            (#"\b1st & 2nd time bar\b"#, "1st & 2nd ending"),
            (#"\b1st/2nd time bars\b"#, "1st/2nd endings"),
            (#"\b1st/2nd time bar\b"#, "1st/2nd ending"),
            (#"\bfirst-time bars\b"#, "first endings"),
            (#"\bfirst-time bar\b"#, "first ending"),
            (#"\bsecond-time bars\b"#, "second endings"),
            (#"\bsecond-time bar\b"#, "second ending"),
            (#"\bwhole-bar rests\b"#, "whole-measure rests"),
            (#"\bwhole-bar rest\b"#, "whole-measure rest"),
            (#"\bmulti-bar rests\b"#, "multi-measure rests"),
            (#"\bmulti-bar rest\b"#, "multi-measure rest"),
            (#"\bstaves\b"#, "staves"),
            (#"\bstave\b"#, "staff"),
            (#"\bbarlines\b"#, "bar lines"),
            (#"\bbarline\b"#, "bar line"),
            (#"\bbars\b"#, "measures"),
            (#"\bbar\b(?!\s+lines?\b)"#, "measure"),
            (#"\ba(?=\s+eighth\b)"#, "an"),
        ]
        return pairs.compactMap { pattern, rep in
            (try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])).map { ($0, rep) }
        }
    }()

    public func localize(_ text: String) -> String {
        guard self == .us, !text.isEmpty else { return text }
        var output = text
        for (regex, replacement) in Self.usReplacements {
            let ns = output as NSString
            let matches = regex.matches(in: output, range: NSRange(location: 0, length: ns.length))
            guard !matches.isEmpty else { continue }
            var mutable = output
            for match in matches.reversed() {
                guard let range = Range(match.range, in: mutable) else { continue }
                let matched = mutable[range]
                let rep: String = if matched.first?.isUppercase == true {
                    replacement.prefix(1).uppercased() + replacement.dropFirst()
                } else {
                    replacement
                }
                mutable.replaceSubrange(range, with: rep)
            }
            output = mutable
        }
        return output
    }
}
