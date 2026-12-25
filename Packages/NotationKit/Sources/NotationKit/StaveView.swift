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

    public static let augDot = "\u{E1E7}"
    public static let flag8thUp = "\u{E240}"
    public static let flag8thDown = "\u{E241}"

    public static let restWhole = "\u{E4E3}"
    public static let restHalf = "\u{E4E4}"
    public static let restQuarter = "\u{E4E5}"
    public static let restEighth = "\u{E4E6}"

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
/// dots, flags, collision-free chord accidentals, and the amber diagnostic glow ring.
public struct StaveView: View {
    @Environment(\.colorScheme) private var colorScheme

    public let score: StaveScore
    public let showDiagnosticHighlight: Bool
    public let accentColor: Color
    public let highlightColor: Color
    public let minHeight: CGFloat
    public let highlightNoteIndex: Int?
    public let previewPitch: Pitch?
    public let forceLightInk: Bool
    public let showFinalBarline: Bool

    public init(
        score: StaveScore,
        showDiagnosticHighlight: Bool = false,
        accentColor: Color = Color(red: 0.118, green: 0.310, blue: 0.839),
        highlightColor: Color = Color(red: 0.902, green: 0.569, blue: 0.129),
        minHeight: CGFloat = 150,
        highlightNoteIndex: Int? = nil,
        previewPitch: Pitch? = nil,
        forceLightInk: Bool = false,
        showFinalBarline: Bool = false
    ) {
        self.score = score
        self.showDiagnosticHighlight = showDiagnosticHighlight
        self.accentColor = accentColor
        self.highlightColor = highlightColor
        self.minHeight = minHeight
        self.highlightNoteIndex = highlightNoteIndex
        self.previewPitch = previewPitch
        self.forceLightInk = forceLightInk
        self.showFinalBarline = showFinalBarline
        BravuraFontLoader.ensureRegistered()
    }

    public var body: some View {
        Canvas { context, size in
            let staffSpacing: CGFloat = min(13.5, max(8.5, min(size.height / 11.5, size.width / 26.0)))
            let halfStep = staffSpacing / 2.0
            let staffHeight = staffSpacing * 4.0
            let topLineY = (size.height - staffHeight) / 2.0
            let bottomLineY = topLineY + staffHeight
            let leftMargin: CGFloat = 16
            let rightMargin: CGFloat = size.width - 16
            let smuflSize = staffSpacing * 4.0

            // 1. Five crisp staff lines (adaptive ink for Light & Dark Mode)
            let inkColor: Color = (forceLightInk || colorScheme == .light)
                ? Color(red: 0.09, green: 0.10, blue: 0.12)
                : Color(red: 0.94, green: 0.95, blue: 0.97)
            for line in 0..<5 {
                let y = bottomLineY - CGFloat(line) * staffSpacing
                var path = Path()
                path.move(to: CGPoint(x: leftMargin, y: y))
                path.addLine(to: CGPoint(x: rightMargin, y: y))
                context.stroke(path, with: .color(inkColor.opacity(0.85)), lineWidth: 1.15)
            }

            var cursorX: CGFloat = leftMargin + 22

            // 2. Clef (SMuFL origin sits on the reference staff line)
            let clefGlyph: String
            let clefLineOffset: CGFloat
            switch score.clef {
            case .treble:
                clefGlyph = SMuFLGlyph.gClef
                clefLineOffset = 1 // G4 line (2nd from bottom)
            case .alto:
                clefGlyph = SMuFLGlyph.cClef
                clefLineOffset = 2 // 3rd line
            case .tenor:
                clefGlyph = SMuFLGlyph.cClef
                clefLineOffset = 3 // 4th line
            case .bass:
                clefGlyph = SMuFLGlyph.fClef
                clefLineOffset = 3 // F3 line (4th from bottom)
            }

            let clefY = bottomLineY - clefLineOffset * staffSpacing
            context.draw(
                Text(clefGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(inkColor),
                at: CGPoint(x: cursorX, y: clefY),
                anchor: .center
            )

            // 3. Key Signature (canonical ABRSM / Behind Bars octave placement)
            let keyPositions = score.keySignature.map {
                StaveLayout.keySignatureStaffPositions(for: $0, clef: score.clef)
            } ?? []
            cursorX += staffSpacing * (keyPositions.count >= 5 ? 2.85 : 2.5)
            if let keySig = score.keySignature, !keyPositions.isEmpty {
                let isSharps = keySig.accidentalsCount > 0
                let accGlyph = isSharps ? SMuFLGlyph.accidentalSharp : SMuFLGlyph.accidentalFlat
                let accStepX = staffSpacing * 1.16

                for (idx, pos) in keyPositions.enumerated() {
                    let y = bottomLineY - CGFloat(pos) * halfStep

                    if showDiagnosticHighlight, score.highlightKeySigIndex == idx {
                        let ring = Path(ellipseIn: CGRect(x: cursorX - 13, y: y - 13, width: 26, height: 26))
                        context.fill(ring, with: .color(highlightColor.opacity(0.16)))
                        context.stroke(ring, with: .color(highlightColor), lineWidth: 2.0)
                    }

                    context.draw(
                        Text(accGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(inkColor),
                        at: CGPoint(x: cursorX, y: y),
                        anchor: .center
                    )
                    cursorX += accStepX
                }
                cursorX += staffSpacing * 0.65
            }

            // 4. Time Signature (Bravura SMuFL numerals)
            if let ts = score.timeSignature {
                let numGlyphs = SMuFLGlyph.timeSignatureGlyphs(for: ts.numerator)
                let denGlyphs = SMuFLGlyph.timeSignatureGlyphs(for: ts.denominator)
                let tsCenterX = cursorX + staffSpacing * 0.6
                let tsFont = BravuraFontLoader.font(size: smuflSize * 0.92)
                context.draw(
                    Text(numGlyphs).font(tsFont).foregroundStyle(inkColor),
                    at: CGPoint(x: tsCenterX, y: topLineY + staffSpacing),
                    anchor: .center
                )
                context.draw(
                    Text(denGlyphs).font(tsFont).foregroundStyle(inkColor),
                    at: CGPoint(x: tsCenterX, y: topLineY + staffSpacing * 3),
                    anchor: .center
                )
                cursorX += staffSpacing * 2.2
            }

            // 5. Notes / Intervals / Chords
            guard !score.notes.isEmpty else {
                if showFinalBarline {
                    drawFinalDoubleBarline(
                        context: &context,
                        rightMargin: rightMargin,
                        topLineY: topLineY,
                        bottomLineY: bottomLineY,
                        inkColor: inkColor
                    )
                }
                return
            }
            let noteAreaStart = cursorX + staffSpacing * 0.65
            let hasClosingBarline = score.timeSignature != nil
            let availableWidth = max(40, rightMargin - noteAreaStart - staffSpacing * ((hasClosingBarline || showFinalBarline) ? 2.0 : 1.4))
            let stepX = availableWidth / CGFloat(max(1, score.notes.count))
            let resolvedAccidentals = StaveLayout.resolvedAccidentals(for: score)
            let noteheadWidth = staffSpacing * 1.18
            let beamGroups = StaveLayout.beamGroups(for: score)
            var noteToBeamGroup: [Int: Range<Int>] = [:]
            for group in beamGroups {
                for noteIdx in group {
                    noteToBeamGroup[noteIdx] = group
                }
            }
            var stemTipsByGroup: [Range<Int>: [(x: CGFloat, y: CGFloat, stemDown: Bool)]] = [:]
            let stemLength = staffSpacing * 3.25
            let stemOffsetX = noteheadWidth * 0.46

            // Precompute beam stem directions (farthest note from middle line pos 4 decides the group).
            var groupStemDown: [Range<Int>: Bool] = [:]
            for group in beamGroups {
                let positions = group.compactMap { score.notes[$0].pitches.first.map { score.clef.staffPosition(for: $0) } }
                let maxDist = positions.max { abs($0 - 4) < abs($1 - 4) } ?? 4
                groupStemDown[group] = maxDist >= 4
            }

            // Reserve extra left offset for notes with printed accidentals so they don't crowd the prior stem.
            let noteXs: [CGFloat] = score.notes.indices.map { idx in
                let baseX = noteAreaStart + stepX * (CGFloat(idx) + 0.45)
                let hasAcc = idx < resolvedAccidentals.count && resolvedAccidentals[idx].contains { $0 != nil }
                return hasAcc && idx > 0 ? baseX + staffSpacing * 0.28 : baseX
            }

            for (idx, note) in score.notes.enumerated() {
                let noteX = noteXs[idx]

                if note.isRest {
                    let restGlyph: String = if note.duration >= 4.0 {
                        SMuFLGlyph.restWhole
                    } else if note.duration >= 2.0 {
                        SMuFLGlyph.restHalf
                    } else if note.duration >= 1.0 {
                        SMuFLGlyph.restQuarter
                    } else {
                        SMuFLGlyph.restEighth
                    }
                    let restY = note.duration >= 4.0
                        ? topLineY + staffSpacing
                        : topLineY + staffSpacing * 2
                    context.draw(
                        Text(restGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(inkColor),
                        at: CGPoint(x: noteX, y: restY),
                        anchor: .center
                    )
                    continue
                }

                let positions = note.pitches.map { score.clef.staffPosition(for: $0) }
                guard let minPos = positions.min(), let maxPos = positions.max() else { continue }

                let isWholeNote = note.duration >= 3.5
                let isHalfNote = note.duration >= 1.75 && note.duration < 3.5
                let isDotted = abs(note.duration - 3.0) < 0.05
                    || abs(note.duration - 1.5) < 0.05
                    || abs(note.duration - 0.75) < 0.05
                let isEighth = note.duration < 0.9
                let beamGroup = noteToBeamGroup[idx]

                let noteheadGlyph: String = if isWholeNote {
                    SMuFLGlyph.noteheadWhole
                } else if isHalfNote {
                    SMuFLGlyph.noteheadHalf
                } else {
                    SMuFLGlyph.noteheadBlack
                }

                let stemDown = beamGroup.flatMap { groupStemDown[$0] } ?? (maxPos >= 4)
                let headOffsets = StaveLayout.noteheadHorizontalOffsets(positions: positions, stemDown: stemDown)
                let noteAccs = idx < resolvedAccidentals.count ? resolvedAccidentals[idx] : []
                let accColumns = StaveLayout.accidentalColumns(positions: positions, accidentals: noteAccs)

                // Ledger lines below bottom line (pos <= -2) and above top line (pos >= 10)
                let ledgerHalfWidth = noteheadWidth * 0.85
                if minPos <= -2 {
                    for p in stride(from: -2, through: minPos, by: -2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: noteX - ledgerHalfWidth, y: ly))
                        lPath.addLine(to: CGPoint(x: noteX + ledgerHalfWidth, y: ly))
                        context.stroke(lPath, with: .color(inkColor), lineWidth: 1.15)
                    }
                }
                if maxPos >= 10 {
                    for p in stride(from: 10, through: maxPos, by: 2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: noteX - ledgerHalfWidth, y: ly))
                        lPath.addLine(to: CGPoint(x: noteX + ledgerHalfWidth, y: ly))
                        context.stroke(lPath, with: .color(inkColor), lineWidth: 1.15)
                    }
                }

                // Diagnostic amber halo for highlighted notes during Socratic retry
                if showDiagnosticHighlight && (note.isHighlighted || highlightNoteIndex == idx) {
                    let topY = bottomLineY - CGFloat(maxPos) * halfStep
                    let botY = bottomLineY - CGFloat(minPos) * halfStep
                    let centerY = (topY + botY) / 2.0
                    let ringH = max(staffSpacing * 2.5, (botY - topY) + staffSpacing * 2.0)
                    let ringW = max(staffSpacing * 2.5, noteheadWidth * 2.3)
                    let outerRing = Path(ellipseIn: CGRect(x: noteX - (ringW + 7) / 2, y: centerY - (ringH + 7) / 2, width: ringW + 7, height: ringH + 7))
                    context.fill(outerRing, with: .color(highlightColor.opacity(0.11)))
                    let ring = Path(ellipseIn: CGRect(x: noteX - ringW / 2, y: centerY - ringH / 2, width: ringW, height: ringH))
                    context.fill(ring, with: .color(highlightColor.opacity(0.14)))
                    context.stroke(ring, with: .color(highlightColor.opacity(0.88)), lineWidth: 1.75)
                }

                // Draw accidentals, noteheads, and augmentation dots
                let hasLeftShiftedHead = headOffsets.contains { $0 < 0 }
                let accidentalBaseX = noteX - noteheadWidth * (hasLeftShiftedHead ? 2.15 : 1.32)

                for pIdx in positions.indices {
                    let pos = positions[pIdx]
                    let y = bottomLineY - CGFloat(pos) * halfStep
                    let headX = noteX + headOffsets[pIdx] * noteheadWidth

                    if pIdx < noteAccs.count, let acc = noteAccs[pIdx] {
                        let col = pIdx < accColumns.count ? accColumns[pIdx] : 0
                        let accX = accidentalBaseX - CGFloat(col) * (staffSpacing * 1.08)
                        context.draw(
                            Text(SMuFLGlyph.glyph(for: acc))
                                .font(BravuraFontLoader.font(size: smuflSize))
                                .foregroundStyle(inkColor),
                            at: CGPoint(x: accX, y: y),
                            anchor: .center
                        )
                    }

                    context.draw(
                        Text(noteheadGlyph)
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(inkColor),
                        at: CGPoint(x: headX, y: y),
                        anchor: .center
                    )

                    if isDotted {
                        // Dots on staff lines sit in the space just above the line
                        let dotPos = (pos % 2 == 0) ? pos + 1 : pos
                        let dotY = bottomLineY - CGFloat(dotPos) * halfStep
                        context.draw(
                            Text(SMuFLGlyph.augDot)
                                .font(BravuraFontLoader.font(size: smuflSize))
                                .foregroundStyle(inkColor),
                            at: CGPoint(x: headX + noteheadWidth * 0.9, y: dotY),
                            anchor: .center
                        )
                    }
                }

                // Stem and optional eighth flag for non-whole notes
                if !isWholeNote {
                    let topY = bottomLineY - CGFloat(maxPos) * halfStep
                    let bottomY = bottomLineY - CGFloat(minPos) * halfStep
                    if let beamGroup {
                        let stemX = stemDown ? noteX - stemOffsetX : noteX + stemOffsetX
                        let baseY = stemDown ? bottomY + stemLength : topY - stemLength
                        stemTipsByGroup[beamGroup, default: []].append((x: stemX, y: baseY, stemDown: stemDown))
                    } else {
                        var stem = Path()
                        if stemDown {
                            let stemX = noteX - stemOffsetX
                            let endY = bottomY + stemLength
                            stem.move(to: CGPoint(x: stemX, y: topY))
                            stem.addLine(to: CGPoint(x: stemX, y: endY))
                            context.stroke(stem, with: .color(inkColor), lineWidth: 1.3)
                            if isEighth {
                                context.draw(
                                    Text(SMuFLGlyph.flag8thDown)
                                        .font(BravuraFontLoader.font(size: smuflSize))
                                        .foregroundStyle(inkColor),
                                    at: CGPoint(x: stemX, y: endY),
                                    anchor: .leading
                                )
                            }
                        } else {
                            let stemX = noteX + stemOffsetX
                            let endY = topY - stemLength
                            stem.move(to: CGPoint(x: stemX, y: bottomY))
                            stem.addLine(to: CGPoint(x: stemX, y: endY))
                            context.stroke(stem, with: .color(inkColor), lineWidth: 1.3)
                            if isEighth {
                                context.draw(
                                    Text(SMuFLGlyph.flag8thUp)
                                        .font(BravuraFontLoader.font(size: smuflSize))
                                        .foregroundStyle(inkColor),
                                    at: CGPoint(x: stemX, y: endY),
                                    anchor: .leading
                                )
                            }
                        }
                    }
                }
            }

            // Draw stems + crisp horizontal/gently-sloped beams for grouped quavers
            for group in beamGroups {
                guard let tips = stemTipsByGroup[group], tips.count >= 2 else { continue }
                let stemDown = groupStemDown[group] ?? false
                let beamThickness = max(3.6, staffSpacing * 0.42)
                let beamY: CGFloat = stemDown
                    ? (tips.map(\.y).max() ?? bottomLineY)
                    : (tips.map(\.y).min() ?? topLineY)

                for (offset, noteIdx) in group.enumerated() where offset < tips.count {
                    let tip = tips[offset]
                    let pos = score.clef.staffPosition(for: score.notes[noteIdx].pitches[0])
                    let headY = bottomLineY - CGFloat(pos) * halfStep
                    var stem = Path()
                    stem.move(to: CGPoint(x: tip.x, y: headY))
                    stem.addLine(to: CGPoint(x: tip.x, y: beamY))
                    context.stroke(stem, with: .color(inkColor), lineWidth: 1.3)
                }

                guard let firstTip = tips.first, let lastTip = tips.last else { continue }
                var beam = Path()
                let yOffset = stemDown ? -beamThickness / 2.0 : beamThickness / 2.0
                beam.move(to: CGPoint(x: firstTip.x - 0.65, y: beamY + yOffset))
                beam.addLine(to: CGPoint(x: lastTip.x + 0.65, y: beamY + yOffset))
                context.stroke(beam, with: .color(inkColor), lineWidth: beamThickness)
            }

            // Closing barline when displaying a measured bar with a time signature or explicit final double barline
            if showFinalBarline {
                drawFinalDoubleBarline(
                    context: &context,
                    rightMargin: rightMargin,
                    topLineY: topLineY,
                    bottomLineY: bottomLineY,
                    inkColor: inkColor
                )
            } else if hasClosingBarline {
                var barline = Path()
                barline.move(to: CGPoint(x: rightMargin, y: topLineY))
                barline.addLine(to: CGPoint(x: rightMargin, y: bottomLineY))
                context.stroke(barline, with: .color(inkColor.opacity(0.9)), lineWidth: 1.4)
            }

            // 6. Optional translucent cobalt ghost preview note (for tactile piano/note input)
            if let previewPitch {
                let pPos = score.clef.staffPosition(for: previewPitch)
                let py = bottomLineY - CGFloat(pPos) * halfStep
                let px = min(rightMargin - staffSpacing * 2.0, noteAreaStart + availableWidth * 0.72)
                let ledgerHalfWidth = noteheadWidth * 0.85

                if pPos <= -2 {
                    for p in stride(from: -2, through: pPos, by: -2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: px - ledgerHalfWidth, y: ly))
                        lPath.addLine(to: CGPoint(x: px + ledgerHalfWidth, y: ly))
                        context.stroke(lPath, with: .color(accentColor.opacity(0.7)), lineWidth: 1.15)
                    }
                }
                if pPos >= 10 {
                    for p in stride(from: 10, through: pPos, by: 2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: px - ledgerHalfWidth, y: ly))
                        lPath.addLine(to: CGPoint(x: px + ledgerHalfWidth, y: ly))
                        context.stroke(lPath, with: .color(accentColor.opacity(0.7)), lineWidth: 1.15)
                    }
                }

                if previewPitch.accidental != .natural {
                    context.draw(
                        Text(SMuFLGlyph.glyph(for: previewPitch.accidental))
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(accentColor.opacity(0.85)),
                        at: CGPoint(x: px - noteheadWidth * 1.25, y: py),
                        anchor: .center
                    )
                }

                context.draw(
                    Text(SMuFLGlyph.noteheadWhole)
                        .font(BravuraFontLoader.font(size: smuflSize))
                        .foregroundStyle(accentColor.opacity(0.85)),
                    at: CGPoint(x: px, y: py),
                    anchor: .center
                )
            }
        }
        .frame(minHeight: minHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
    }

    private func drawFinalDoubleBarline(
        context: inout GraphicsContext,
        rightMargin: CGFloat,
        topLineY: CGFloat,
        bottomLineY: CGFloat,
        inkColor: Color
    ) {
        var thin = Path()
        thin.move(to: CGPoint(x: rightMargin - 4.5, y: topLineY))
        thin.addLine(to: CGPoint(x: rightMargin - 4.5, y: bottomLineY))
        context.stroke(thin, with: .color(inkColor.opacity(0.9)), lineWidth: 1.2)

        var thick = Path()
        thick.move(to: CGPoint(x: rightMargin, y: topLineY))
        thick.addLine(to: CGPoint(x: rightMargin, y: bottomLineY))
        context.stroke(thick, with: .color(inkColor.opacity(0.95)), lineWidth: 3.2)
    }

    private var accessibilityDescription: String {
        StaveLayout.accessibilityDescription(for: score)
    }
}
