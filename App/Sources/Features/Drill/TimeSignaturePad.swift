import NotationKit
import SwiftUI

/// Parsed time signature option string (e.g. `"6/8"`, `"5/8"`, `"12/16"`).
struct TimeSignatureToken: Equatable {
    let numerator: Int
    let denominator: Int

    static func parse(_ raw: String) -> TimeSignatureToken? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: "/", omittingEmptySubsequences: false)
        guard parts.count == 2,
              parts[0].allSatisfy(\.isNumber),
              parts[1].allSatisfy(\.isNumber),
              let numerator = Int(parts[0]),
              let denominator = Int(parts[1]),
              numerator > 0,
              denominator > 0
        else { return nil }
        return TimeSignatureToken(numerator: numerator, denominator: denominator)
    }
}

/// Dedicated 2×2 stacked Bravura time-signature picker rendered without a fraction bar.
struct TimeSignaturePad: View {
    let options: [String]
    let eliminatedIndices: Set<Int>
    let solvedIndex: Int?
    let revealDisabled: Bool
    var selectedIndex: Int? = nil
    var isMockMode: Bool = false
    let onSelect: (Int) -> Void

    init(
        options: [String],
        eliminatedIndices: Set<Int>,
        solvedIndex: Int?,
        revealDisabled: Bool,
        selectedIndex: Int? = nil,
        isMockMode: Bool = false,
        onSelect: @escaping (Int) -> Void
    ) {
        self.options = options
        self.eliminatedIndices = eliminatedIndices
        self.solvedIndex = solvedIndex
        self.revealDisabled = revealDisabled
        self.selectedIndex = selectedIndex
        self.isMockMode = isMockMode
        self.onSelect = onSelect
        BravuraFontLoader.ensureRegistered()
    }

    static func matches(_ options: [String]) -> Bool {
        guard options.count >= 2 else { return false }
        return options.allSatisfy { TimeSignatureToken.parse($0) != nil }
    }

    var body: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach(Array(stride(from: 0, to: options.count, by: 2)), id: \.self) { rowStart in
                GridRow {
                    card(idx: rowStart, option: options[rowStart])
                    if rowStart + 1 < options.count {
                        card(idx: rowStart + 1, option: options[rowStart + 1])
                    } else {
                        Color.clear.frame(maxWidth: .infinity, minHeight: 82)
                    }
                }
            }
        }
        .transaction { $0.animation = nil }
    }

    private func card(idx: Int, option: String) -> some View {
        let token = TimeSignatureToken.parse(option)
        let isEliminated = eliminatedIndices.contains(idx)
        let isSolved = solvedIndex == idx
        let isSelected = isMockMode && selectedIndex == idx

        let borderColor: Color = if isSolved {
            ChromaticlyColor.sageMastery
        } else if isEliminated {
            ChromaticlyColor.coralError.opacity(0.75)
        } else if isSelected {
            ChromaticlyColor.cobaltAccent
        } else {
            ChromaticlyColor.hairline
        }

        let fillColor: Color = if isSolved {
            ChromaticlyColor.sageMastery.opacity(0.11)
        } else if isEliminated {
            ChromaticlyColor.coralError.opacity(0.06)
        } else if isSelected {
            ChromaticlyColor.cobaltAccent.opacity(0.08)
        } else {
            ChromaticlyColor.cardWhite
        }

        let inkColor: Color = if isEliminated {
            ChromaticlyColor.coralError.opacity(0.85)
        } else if isSolved {
            ChromaticlyColor.sageMastery
        } else if isSelected {
            ChromaticlyColor.cobaltAccent
        } else {
            ChromaticlyColor.inkPrimary
        }

        return Button {
            ChromaticlyHaptics.tap()
            onSelect(idx)
        } label: {
            ZStack {
                if let token {
                    let isDoubleDigit = token.numerator >= 10 || token.denominator >= 10
                    let fontSize: CGFloat = isDoubleDigit ? 34 : 38
                    Canvas { context, size in
                        let numText = Text(SMuFLGlyph.timeSignatureGlyphs(for: token.numerator))
                            .font(BravuraFontLoader.font(size: fontSize))
                            .foregroundStyle(inkColor)
                        let denText = Text(SMuFLGlyph.timeSignatureGlyphs(for: token.denominator))
                            .font(BravuraFontLoader.font(size: fontSize))
                            .foregroundStyle(inkColor)
                        context.draw(numText, at: CGPoint(x: size.width / 2, y: size.height * 0.27), anchor: .center)
                        context.draw(denText, at: CGPoint(x: size.width / 2, y: size.height * 0.73), anchor: .center)
                    }
                    .frame(width: isDoubleDigit ? 56 : 44, height: 52)
                } else {
                    Text(option)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(inkColor)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 82)
            .padding(.vertical, 6)
            .background(fillColor, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isSolved || isEliminated || isSelected ? 1.8 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if isSolved {
                    Image(systemName: ChromaticlyIcon.masteryCheck)
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                        .padding(10)
                } else if isEliminated {
                    Image(systemName: ChromaticlyIcon.dismiss)
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.coralError.opacity(0.85))
                        .padding(10)
                } else if isSelected {
                    Image(systemName: ChromaticlyIcon.masteryCheck)
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        .padding(10)
                }
            }
            .opacity(isEliminated ? 0.72 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(isEliminated || revealDisabled)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(token.map { "\($0.numerator) \($0.denominator) time" } ?? option)
    }
}
