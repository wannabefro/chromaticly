import MusicTheoryCore
import SwiftUI

extension StaveRenderer {
    /// Renders multi-bar passages as clean 2-bars-per-system (compact width) or 4-bars-per-system
    /// (regular width) sheet-music lines with a shared left barline and balanced vertical rhythm.
    static func drawMultiSystemStaff(
        score: StaveScore,
        maxBarsPerSystem: Int,
        style: Style,
        in context: inout GraphicsContext,
        size: CGSize
    ) -> Bool {
        let slices = StaveLayout.splitIntoSystems(notes: score.notes, maxBarsPerSystem: maxBarsPerSystem)
        return drawSystemSlices(
            score: score,
            slices: slices,
            drawBarNumbers: score.timeSignature != nil,
            style: style,
            in: &context,
            size: size
        )
    }

    /// Renders dense single-bar scales cleanly across two spacious tetrachord systems on compact widths.
    static func drawWrappedSingleBarSystems(
        score: StaveScore,
        style: Style,
        in context: inout GraphicsContext,
        size: CGSize
    ) -> Bool {
        let slices = StaveLayout.splitSingleBarIntoTwoSystems(notes: score.notes)
        return drawSystemSlices(
            score: score,
            slices: slices,
            drawBarNumbers: false,
            style: style,
            in: &context,
            size: size
        )
    }

    private static func drawSystemSlices(
        score: StaveScore,
        slices: [StaveLayout.SystemSlice],
        drawBarNumbers: Bool,
        style: Style,
        in context: inout GraphicsContext,
        size: CGSize
    ) -> Bool {
        guard slices.count >= 2 else { return false }

        let systemCount = CGFloat(slices.count)
        let gapMultiplier: CGFloat = slices.count >= 4 ? 5.15 : 5.8
        let heightDivisor = systemCount * 4.0 + (systemCount - 1) * gapMultiplier + (score.tempoText != nil ? 3.2 : 2.1) + 1.8
        let maxSpacing: CGFloat = slices.count == 2 ? 10.4 : 9.8
        let staffSpacing: CGFloat = min(maxSpacing, max(7.2, min(size.height / heightDivisor, size.width / 33.0)))
        let staffHeight = staffSpacing * 4.0
        let gap = staffSpacing * gapMultiplier
        let totalHeight = systemCount * staffHeight + (systemCount - 1) * gap
        let tempoHeadroom: CGFloat = score.tempoText != nil ? staffSpacing * 1.15 : 0
        let upperTopY = max(staffSpacing * (score.tempoText != nil ? 3.0 : 1.7), (size.height - totalHeight) / 2.0 + tempoHeadroom * 0.45)
        let leftMargin: CGFloat = 10
        let rightMargin: CGFloat = size.width - 10

        if let tempo = score.tempoText, !tempo.isEmpty {
            context.draw(
                Text(tempo)
                    .font(.system(size: max(10, staffSpacing * 1.02), weight: .semibold, design: .serif))
                    .italic()
                    .foregroundStyle(style.inkColor),
                at: CGPoint(x: leftMargin + 2, y: max(10, upperTopY - staffSpacing * 2.55)),
                anchor: .leading
            )
        }

        for (sysIdx, slice) in slices.enumerated() {
            let sysTopY = upperTopY + CGFloat(sysIdx) * (staffHeight + gap)
            let isFirst = sysIdx == 0
            let isLast = sysIdx == slices.count - 1

            var leftBar = Path()
            leftBar.move(to: CGPoint(x: leftMargin, y: sysTopY))
            leftBar.addLine(to: CGPoint(x: leftMargin, y: sysTopY + staffHeight))
            context.stroke(leftBar, with: .color(style.inkColor.opacity(0.85)), lineWidth: 1.2)

            let headerEnd = drawHeader(
                clef: score.clef,
                keySignature: score.keySignature,
                customKeyPositions: isFirst ? score.customKeySignaturePositions : nil,
                highlightKeySigIndex: isFirst ? score.highlightKeySigIndex : nil,
                timeSignature: isFirst ? score.timeSignature : nil,
                leftMargin: leftMargin,
                topLineY: sysTopY,
                rightMargin: rightMargin,
                staffSpacing: staffSpacing,
                style: style,
                in: &context
            )

            let localHighlight = style.highlightNoteIndex.flatMap { globalIdx -> Int? in
                let rel = globalIdx - slice.noteIndexOffset
                return (rel >= 0 && rel < slice.notes.count) ? rel : nil
            }
            let sliceStyle = Style(
                inkColor: style.inkColor,
                accentColor: style.accentColor,
                highlightColor: style.highlightColor,
                showDiagnosticHighlight: style.showDiagnosticHighlight,
                highlightNoteIndex: localHighlight,
                previewPitch: nil,
                showFinalBarline: isLast ? style.showFinalBarline : false
            )

            drawNotes(
                notes: slice.notes,
                clef: score.clef,
                keySignature: score.keySignature,
                timeSignature: score.timeSignature,
                noteAreaStart: headerEnd + staffSpacing * 0.75,
                rightMargin: rightMargin,
                topLineY: sysTopY,
                staffSpacing: staffSpacing,
                dynamicMark: isFirst ? score.dynamicMark : nil,
                drawBarNumbers: drawBarNumbers,
                startingBarNumber: slice.startingBarNumber,
                style: sliceStyle,
                in: &context
            )
        }
        return true
    }
}
