import MusicTheoryCore
import SwiftUI

/// Crisp, mobile-first Bravura SMuFL stave renderer supporting single staves, multi-bar excerpts,
/// ornaments, tuplets, ties, articulations, beaming, rests, and grand-staff/dual-stave scores.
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

    public static func recommendedHeight(for score: StaveScore, compactWidth: Bool = true) -> CGFloat {
        if score.secondaryNotes != nil { return 225 }
        let bars = score.barCount
        if bars > 4 { return compactWidth ? 370 : 256 }
        if bars > 2 || (score.systemBreakBar != nil && bars >= (score.systemBreakBar ?? 99)) { return 228 }
        if compactWidth && score.notes.count >= 7 && !score.notes.contains(where: \.barlineBefore) { return 218 }
        if bars > 1 { return compactWidth ? 168 : 176 }
        return 156
    }

    public var body: some View {
        let effectiveMinHeight: CGFloat = if score.barCount > 4 {
            max(minHeight, 240)
        } else if score.secondaryNotes != nil {
            max(minHeight, 215)
        } else if score.systemBreakBar != nil || score.barCount > 2 {
            max(minHeight, 200)
        } else {
            minHeight
        }
        Canvas { context, size in
            let inkColor: Color = (forceLightInk || colorScheme == .light)
                ? Color(red: 0.09, green: 0.10, blue: 0.12)
                : Color(red: 0.94, green: 0.95, blue: 0.97)
            let style = StaveRenderer.Style(
                inkColor: inkColor,
                accentColor: accentColor,
                highlightColor: highlightColor,
                showDiagnosticHighlight: showDiagnosticHighlight,
                highlightNoteIndex: highlightNoteIndex,
                previewPitch: previewPitch,
                showFinalBarline: showFinalBarline
            )
            StaveRenderer.draw(score: score, style: style, in: &context, size: size)
        }
        .frame(minHeight: effectiveMinHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(StaveLayout.accessibilityDescription(for: score))
    }
}
