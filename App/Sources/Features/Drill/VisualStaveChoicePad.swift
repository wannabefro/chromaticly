import MusicTheoryCore
import NotationKit
import SwiftUI

/// 4 stacked tactile alabaster option cards showing real engraved staves (A, B, C, D)
/// for visual beaming, simple/compound rewrite, key-signature layout, and melody transposition questions.
struct VisualStaveChoicePad: View {
    let optionStaves: [StaveScore]
    let optionLabels: [String]
    var eliminatedIndices: Set<Int> = []
    var selectedIndex: Int? = nil
    var solvedIndex: Int? = nil
    var revealDisabled: Bool = false
    let onSelect: (Int) -> Void

    private let badges = ["A", "B", "C", "D"]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(optionStaves.enumerated()), id: \.offset) { idx, stave in
                let isEliminated = eliminatedIndices.contains(idx)
                let isSolved = solvedIndex == idx
                let isSelected = selectedIndex == idx
                let badge = idx < badges.count ? badges[idx] : "\(idx + 1)"

                Button {
                    onSelect(idx)
                } label: {
                    HStack(spacing: 10) {
                        Text(badge)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(badgeForeground(isSolved: isSolved, isEliminated: isEliminated, isSelected: isSelected))
                            .frame(width: 28, height: 28)
                            .background(badgeBackground(isSolved: isSolved, isEliminated: isEliminated, isSelected: isSelected), in: Circle())

                        StaveView(score: stave, minHeight: 72)
                            .frame(height: 78)
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(cardBackground(isSolved: isSolved, isEliminated: isEliminated), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(borderColor(isSolved: isSolved, isEliminated: isEliminated, isSelected: isSelected), lineWidth: (isSolved || isSelected) ? 1.8 : 1)
                    )
                    .opacity(isEliminated ? 0.55 : 1.0)
                }
                .buttonStyle(.plain)
                .disabled(revealDisabled || isEliminated)
                .accessibilityLabel("Option \(badge)\(isSolved ? ", correct" : (isEliminated ? ", eliminated" : (isSelected ? ", selected" : "")))")
            }
        }
        .transaction { $0.animation = nil }
    }

    private func badgeBackground(isSolved: Bool, isEliminated: Bool, isSelected: Bool) -> Color {
        if isSolved { return ChromaticlyColor.sageMastery }
        if isEliminated { return ChromaticlyColor.coralError }
        if isSelected { return ChromaticlyColor.cobaltAccent }
        return ChromaticlyColor.cobaltAccent.opacity(0.10)
    }

    private func badgeForeground(isSolved: Bool, isEliminated: Bool, isSelected: Bool) -> Color {
        (isSolved || isEliminated || isSelected) ? .white : ChromaticlyColor.cobaltAccent
    }

    private func cardBackground(isSolved: Bool, isEliminated: Bool) -> Color {
        if isSolved { return ChromaticlyColor.sageMastery.opacity(0.08) }
        if isEliminated { return ChromaticlyColor.coralError.opacity(0.07) }
        return ChromaticlyColor.cardWhite
    }

    private func borderColor(isSolved: Bool, isEliminated: Bool, isSelected: Bool) -> Color {
        if isSolved { return ChromaticlyColor.sageMastery }
        if isEliminated { return ChromaticlyColor.coralError }
        if isSelected { return ChromaticlyColor.cobaltAccent }
        return ChromaticlyColor.hairline
    }
}
