import CoreText
import MusicTheoryCore
import SwiftUI

/// SMuFL Unicode code points for Bravura.otf (SIL OFL 1.1).
public enum SMuFLGlyph {
    public static let brace = "\u{E000}"

    public static let gClef = "\u{E050}"
    public static let cClef = "\u{E05C}"
    public static let fClef = "\u{E062}"

    public static let accidentalFlat = "\u{E260}"
    public static let accidentalNatural = "\u{E261}"
    public static let accidentalSharp = "\u{E262}"
    public static let accidentalDoubleSharp = "\u{E263}"
    public static let accidentalDoubleFlat = "\u{E264}"

    public static let noteheadDoubleWhole = "\u{E0A0}"
    public static let noteheadWhole = "\u{E0A2}"
    public static let noteheadHalf = "\u{E0A3}"
    public static let noteheadBlack = "\u{E0A4}"

    public static let augDot = "\u{E1E7}"
    public static let flag8thUp = "\u{E240}"
    public static let flag8thDown = "\u{E241}"
    public static let flag16thUp = "\u{E242}"
    public static let flag16thDown = "\u{E243}"
    public static let flag32ndUp = "\u{E244}"
    public static let flag32ndDown = "\u{E245}"

    public static let restWhole = "\u{E4E3}"
    public static let restHalf = "\u{E4E4}"
    public static let restQuarter = "\u{E4E5}"
    public static let restEighth = "\u{E4E6}"
    public static let rest16th = "\u{E4E7}"
    public static let rest32nd = "\u{E4E8}"

    public static let ornamentTrill = "\u{E566}"
    public static let ornamentTurn = "\u{E567}"
    public static let ornamentShortTrill = "\u{E56C}" // upper mordent
    public static let ornamentMordent = "\u{E56D}"    // lower mordent
    public static let graceNoteAcciaccatura = "\u{E560}"
    public static let graceNoteAppoggiatura = "\u{E562}"

    public static let timeSigCommon = "\u{E08A}"
    public static let timeSigCutCommon = "\u{E08B}"
    public static let coda = "\u{E048}"
    public static let segno = "\u{E047}"
    public static let repeatRight = "\u{E041}"

    public static let noteWhole = "\u{E1D2}"
    public static let noteHalfUp = "\u{E1D3}"
    public static let noteQuarterUp = "\u{E1D5}"
    public static let note8thUp = "\u{E1D7}"
    public static let note16thUp = "\u{E1D9}"
    public static let note32ndUp = "\u{E1DB}"

    public static let fermataAbove = "\u{E4A0}"
    public static let articStaccatoAbove = "\u{E4A2}"
    public static let articAccentAbove = "\u{E4A4}"
    public static let articTenutoAbove = "\u{E4A6}"
    public static let articStaccatissimoAbove = "\u{E4A8}"
    public static let articMarcatoAbove = "\u{E4AC}"

    private static let timeSigDigits: [String] = [
        "\u{E080}", "\u{E081}", "\u{E082}", "\u{E083}", "\u{E084}",
        "\u{E085}", "\u{E086}", "\u{E087}", "\u{E088}", "\u{E089}",
    ]

    public static func timeSignatureGlyphs(for number: Int) -> String {
        String(number).compactMap { ch in
            guard let digit = ch.wholeNumberValue, (0...9).contains(digit) else { return nil }
            return timeSigDigits[digit]
        }.joined()
    }

    public static func glyph(for accidental: Accidental) -> String {
        switch accidental {
        case .doubleFlat: accidentalDoubleFlat
        case .flat: accidentalFlat
        case .natural: accidentalNatural
        case .sharp: accidentalSharp
        case .doubleSharp: accidentalDoubleSharp
        }
    }

    public static func glyph(for ornament: StaveOrnament) -> String? {
        switch ornament {
        case .trill: ornamentTrill
        case .turn: ornamentTurn
        case .upperMordent: ornamentShortTrill
        case .lowerMordent: ornamentMordent
        case .acciaccatura, .appoggiatura: nil
        }
    }

    public static func glyph(for articulation: StaveArticulation) -> String {
        switch articulation {
        case .staccato: articStaccatoAbove
        case .accent: articAccentAbove
        case .marcato: articMarcatoAbove
        case .tenuto: articTenutoAbove
        case .fermata: fermataAbove
        }
    }
}

public enum BravuraFontLoader {
    private static let registerOnce: Void = {
        let candidateBundles = [Bundle.main, Bundle(for: BundleToken.self)]
        for bundle in candidateBundles {
            if let url = bundle.url(forResource: "Bravura", withExtension: "otf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
                return
            }
        }
    }()

    public static func ensureRegistered() {
        _ = registerOnce
    }

    public static func font(size: CGFloat) -> Font {
        ensureRegistered()
        return .custom("Bravura", size: size)
    }

    private final class BundleToken {}
}
