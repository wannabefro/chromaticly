import CoreText
import Foundation
import MusicTheoryCore
import SwiftUI

/// SMuFL Unicode code points for Bravura.otf (SIL OFL 1.1).
public enum SMuFLGlyph {
    public static let gClef = "\u{E050}"
    public static let cClef = "\u{E05C}"
    public static let fClef = "\u{E062}"

    public static let accidentalFlat = "\u{E260}"
    public static let accidentalNatural = "\u{E261}"
    public static let accidentalSharp = "\u{E262}"
    public static let accidentalDoubleSharp = "\u{E263}"
    public static let accidentalDoubleFlat = "\u{E264}"

    public static let noteheadWhole = "\u{E0A2}"
    public static let noteheadHalf = "\u{E0A3}"
    public static let noteheadBlack = "\u{E0A4}"

    public static let restWhole = "\u{E4E3}"
    public static let restHalf = "\u{E4E4}"
    public static let restQuarter = "\u{E4E5}"
    public static let restEighth = "\u{E4E6}"

    public static func glyph(for accidental: Accidental) -> String {
        switch accidental {
        case .doubleFlat: accidentalDoubleFlat
        case .flat: accidentalFlat
        case .natural: accidentalNatural
        case .sharp: accidentalSharp
        case .doubleSharp: accidentalDoubleSharp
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

/// Crisp, mobile-first Bravura SMuFL stave renderer on a pure white card.
/// Supports clefs, key signatures, time signatures, harmonic/melodic notes, ledger lines,
/// and the amber diagnostic glow ring on error recovery.
public struct StaveView: View {
    public let score: StaveScore
    public let showDiagnosticHighlight: Bool
    public let accentColor: Color
    public let highlightColor: Color

    public init(
        score: StaveScore,
        showDiagnosticHighlight: Bool = false,
        accentColor: Color = Color(red: 0.118, green: 0.310, blue: 0.839),
        highlightColor: Color = Color(red: 0.902, green: 0.569, blue: 0.129)
    ) {
        self.score = score
        self.showDiagnosticHighlight = showDiagnosticHighlight
        self.accentColor = accentColor
        self.highlightColor = highlightColor
        BravuraFontLoader.ensureRegistered()
    }

    public var body: some View {
        Canvas { context, size in
            let staffSpacing: CGFloat = min(14, max(10, size.height / 11.5))
            let halfStep = staffSpacing / 2.0
            let staffHeight = staffSpacing * 4.0
            let topLineY = (size.height - staffHeight) / 2.0
            let bottomLineY = topLineY + staffHeight
            let leftMargin: CGFloat = 20
            let rightMargin: CGFloat = size.width - 20

            // 1. Five crisp staff lines
            let inkColor = Color(red: 0.09, green: 0.10, blue: 0.12)
            for line in 0..<5 {
                let y = bottomLineY - CGFloat(line) * staffSpacing
                var path = Path()
                path.move(to: CGPoint(x: leftMargin, y: y))
                path.addLine(to: CGPoint(x: rightMargin, y: y))
                context.stroke(path, with: .color(inkColor.opacity(0.85)), lineWidth: 1.2)
            }

            var cursorX: CGFloat = leftMargin + 22

            // 2. Clef
            let clefGlyph: String
            let clefLineOffset: CGFloat
            switch score.clef {
            case .treble:
                clefGlyph = SMuFLGlyph.gClef
                clefLineOffset = 1 // G4 line (2nd from bottom)
            case .alto:
                clefGlyph = SMuFLGlyph.cClef
                clefLineOffset = 2 // middle line
            case .tenor:
                clefGlyph = SMuFLGlyph.cClef
                clefLineOffset = 3 // 4th line
            case .bass:
                clefGlyph = SMuFLGlyph.fClef
                clefLineOffset = 3 // F3 line (4th from bottom)
            }

            let clefY = bottomLineY - clefLineOffset * staffSpacing
            let smuflSize = staffSpacing * 4.0
            context.draw(
                Text(clefGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(inkColor),
                at: CGPoint(x: cursorX, y: clefY),
                anchor: .center
            )
            cursorX += 36

            // 3. Key Signature
            if let keySig = score.keySignature, keySig.accidentalsCount != 0 {
                let isSharps = keySig.accidentalsCount > 0
                let count = abs(keySig.accidentalsCount)
                let letters = isSharps
                    ? Array(KeySignature.sharpOrder.prefix(count))
                    : Array(KeySignature.flatOrder.prefix(count))
                let accGlyph = isSharps ? SMuFLGlyph.accidentalSharp : SMuFLGlyph.accidentalFlat

                for (idx, letter) in letters.enumerated() {
                    let pos = keySigStaffPosition(letter: letter, clef: score.clef, isSharp: isSharps)
                    let y = bottomLineY - CGFloat(pos) * halfStep

                    if showDiagnosticHighlight, score.highlightKeySigIndex == idx {
                        let ring = Path(ellipseIn: CGRect(x: cursorX - 14, y: y - 14, width: 28, height: 28))
                        context.fill(ring, with: .color(highlightColor.opacity(0.16)))
                        context.stroke(ring, with: .color(highlightColor), lineWidth: 2.2)
                    }

                    context.draw(
                        Text(accGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(inkColor),
                        at: CGPoint(x: cursorX, y: y),
                        anchor: .center
                    )
                    cursorX += 15
                }
                cursorX += 10
            }

            // 4. Time Signature (if present)
            if let ts = score.timeSignature {
                let tsFont = Font.system(size: staffSpacing * 1.75, weight: .bold, design: .serif)
                context.draw(
                    Text("\(ts.numerator)").font(tsFont).foregroundStyle(inkColor),
                    at: CGPoint(x: cursorX + 6, y: topLineY + staffSpacing),
                    anchor: .center
                )
                context.draw(
                    Text("\(ts.denominator)").font(tsFont).foregroundStyle(inkColor),
                    at: CGPoint(x: cursorX + 6, y: topLineY + staffSpacing * 3),
                    anchor: .center
                )
                cursorX += 30
            }

            // 5. Notes / Intervals / Chords
            guard !score.notes.isEmpty else { return }
            let availableWidth = max(40, rightMargin - cursorX - 24)
            let stepX = availableWidth / CGFloat(max(1, score.notes.count))

            for (idx, note) in score.notes.enumerated() {
                let noteX = cursorX + stepX * (CGFloat(idx) + 0.45)

                if note.isRest {
                    let restGlyph = note.duration >= 2.0 ? SMuFLGlyph.restHalf : SMuFLGlyph.restQuarter
                    context.draw(
                        Text(restGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(inkColor),
                        at: CGPoint(x: noteX, y: topLineY + staffSpacing * 2),
                        anchor: .center
                    )
                    continue
                }

                let positions = note.pitches.map { score.clef.staffPosition(for: $0) }
                let minPos = positions.min() ?? 0
                let maxPos = positions.max() ?? 0

                // Ledger lines below bottom line (pos <= -2) and above top line (pos >= 10)
                if minPos <= -2 {
                    for p in stride(from: -2, through: minPos, by: -2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: noteX - 11, y: ly))
                        lPath.addLine(to: CGPoint(x: noteX + 11, y: ly))
                        context.stroke(lPath, with: .color(inkColor), lineWidth: 1.2)
                    }
                }
                if maxPos >= 10 {
                    for p in stride(from: 10, through: maxPos, by: 2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: noteX - 11, y: ly))
                        lPath.addLine(to: CGPoint(x: noteX + 11, y: ly))
                        context.stroke(lPath, with: .color(inkColor), lineWidth: 1.2)
                    }
                }

                let noteheadGlyph: String = if note.duration >= 4.0 {
                    SMuFLGlyph.noteheadWhole
                } else if note.duration >= 2.0 {
                    SMuFLGlyph.noteheadHalf
                } else {
                    SMuFLGlyph.noteheadBlack
                }

                for pitch in note.pitches {
                    let pos = score.clef.staffPosition(for: pitch)
                    let y = bottomLineY - CGFloat(pos) * halfStep

                    if let printed = note.printedAccidental, printed != .natural {
                        context.draw(
                            Text(SMuFLGlyph.glyph(for: printed))
                                .font(BravuraFontLoader.font(size: smuflSize))
                                .foregroundStyle(inkColor),
                            at: CGPoint(x: noteX - 16, y: y),
                            anchor: .center
                        )
                    }

                    context.draw(
                        Text(noteheadGlyph)
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(inkColor),
                        at: CGPoint(x: noteX, y: y),
                        anchor: .center
                    )
                }

                // Stem for non-semibreve notes
                if note.duration < 4.0 {
                    let topY = bottomLineY - CGFloat(maxPos) * halfStep
                    let bottomY = bottomLineY - CGFloat(minPos) * halfStep
                    let stemDown = maxPos >= 4
                    var stem = Path()
                    if stemDown {
                        stem.move(to: CGPoint(x: noteX - 5.5, y: topY))
                        stem.addLine(to: CGPoint(x: noteX - 5.5, y: bottomY + staffSpacing * 3.0))
                    } else {
                        stem.move(to: CGPoint(x: noteX + 5.5, y: bottomY))
                        stem.addLine(to: CGPoint(x: noteX + 5.5, y: topY - staffSpacing * 3.0))
                    }
                    context.stroke(stem, with: .color(inkColor), lineWidth: 1.4)
                }
            }
        }
        .frame(minHeight: 150)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    private var accessibilityDescription: String {
        let clefPart = "\(score.clef.title) clef"
        let keyPart = score.keySignature.map { ", \($0.displayName) key signature" } ?? ""
        let timePart = score.timeSignature.map { ", \($0.display) time signature" } ?? ""
        return "\(clefPart)\(keyPart)\(timePart)"
    }

    private func keySigStaffPosition(letter: NoteLetter, clef: Clef, isSharp: Bool) -> Int {
        // Canonical octave placement for ABRSM key signatures
        let octave: Int
        switch clef {
        case .treble:
            if isSharp {
                octave = [.f, .c, .g, .d, .e].contains(letter) ? 5 : 4
            } else {
                octave = [.b, .e, .d, .c].contains(letter) ? 4 : (letter == .a || letter == .g || letter == .f ? 4 : 5)
            }
        case .bass:
            if isSharp {
                octave = [.f, .g, .d, .e].contains(letter) ? 3 : (letter == .c ? 3 : 2)
            } else {
                octave = [.b, .a, .g, .f].contains(letter) ? 2 : 3
            }
        case .alto:
            if isSharp {
                octave = [.f, .g, .d, .e].contains(letter) ? 4 : 3
            } else {
                octave = 3
            }
        case .tenor:
            if isSharp {
                octave = [.f, .c, .g, .d].contains(letter) ? 4 : 3
            } else {
                octave = [.b, .e, .d, .c].contains(letter) ? 3 : 4
            }
        }
        let pitch = Pitch(letter: letter, octave: octave)
        return clef.staffPosition(for: pitch)
    }
}
