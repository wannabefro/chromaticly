import Foundation

/// The seven sections of the 75-mark ABRSM Grade 5 Online Music Theory paper.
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
}
