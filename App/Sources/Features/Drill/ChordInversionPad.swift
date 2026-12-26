import MusicTheoryCore
import SwiftUI

/// Parsed Roman-numeral chord inversion label (e.g. `Ic`, `IIb`, `IVa`, `Vb`).
struct ChordInversionToken: Equatable {
    let roman: String
    let position: String

    static func parse(_ raw: String) -> ChordInversionToken? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2, let last = trimmed.last, ["a", "b", "c"].contains(last) else { return nil }
        let roman = String(trimmed.dropLast())
        guard ["I", "II", "IV", "V"].contains(roman) else { return nil }
        return ChordInversionToken(roman: roman, position: String(last))
    }

    var positionSubtitle: String {
        switch position {
        case "a": "Root position"
        case "b": "1st inversion"
        case "c": "2nd inversion"
        default: ""
        }
    }

    func spokenLabel(includeInversion: Bool) -> String {
        if includeInversion {
            return "Chord \(roman) \(position), \(positionSubtitle)"
        }
        return "Chord \(roman) \(position)"
    }
}

/// Renders Roman-numeral chord tokens (`I`, `II`, `IV`, `V`, `VI` with optional `a`/`b`/`c`)
/// in a distinct bold serif typeface with italic position letters so `Ic` never reads like `1c`.
struct FormattedChordText: View {
    let text: String
    var baseFont: Font = .headline
    var chordScale: ChordScale = .inline
    var accentPositionColor: Color = ChromaticlyColor.cobaltAccent

    enum ChordScale {
        case caption
        case subheadline
        case inline
        case prominent
    }

    enum Segment: Equatable {
        case plain(String)
        case chord(roman: String, position: String?)
    }

    var body: some View {
        builtText
    }

    private var builtText: Text {
        let romanFont: Font = switch chordScale {
        case .caption: .system(.caption, design: .serif, weight: .bold)
        case .subheadline: .system(.subheadline, design: .serif, weight: .bold)
        case .inline: .system(.headline, design: .serif, weight: .bold)
        case .prominent: .system(.title2, design: .serif, weight: .bold)
        }
        let posFont: Font = switch chordScale {
        case .caption: .system(.caption, design: .serif, weight: .semibold).italic()
        case .subheadline: .system(.caption, design: .serif, weight: .semibold).italic()
        case .inline: .system(.subheadline, design: .serif, weight: .semibold).italic()
        case .prominent: .system(.title3, design: .serif, weight: .semibold).italic()
        }

        var result = Text("")
        for segment in Self.tokenize(text) {
            switch segment {
            case .plain(let str):
                result = result + Text(str).font(baseFont)
            case .chord(let roman, let position):
                result = result + Text(roman).font(romanFont)
                if let position {
                    result = result + Text(position).font(posFont).foregroundColor(accentPositionColor)
                }
            }
        }
        return result
    }

    static func tokenize(_ text: String) -> [Segment] {
        guard !text.isEmpty, let regex = tokenRegex else {
            return text.isEmpty ? [] : [.plain(text)]
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let ns = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        guard !matches.isEmpty else { return [.plain(text)] }

        var segments: [Segment] = []
        var cursor = 0
        for match in matches {
            let roman = ns.substring(with: match.range(at: 1))
            let posRange = match.range(at: 2)
            let position: String? = (posRange.location != NSNotFound && posRange.length > 0)
                ? ns.substring(with: posRange)
                : nil

            if roman == "I" && position == nil {
                let prefix = ns.substring(to: match.range.location)
                let suffix = ns.substring(from: match.range.location + match.range.length)
                let isChordContext = trimmed == "I"
                    || bareIPrefixes.contains { prefix.hasSuffix($0) }
                    || bareISuffixes.contains { suffix.hasPrefix($0) }
                guard isChordContext else { continue }
            }

            if match.range.location > cursor {
                let plain = ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
                segments.append(.plain(plain))
            }
            segments.append(.chord(roman: roman, position: position))
            cursor = match.range.location + match.range.length
        }
        if cursor < ns.length {
            segments.append(.plain(ns.substring(from: cursor)))
        }
        return segments
    }

    private static let bareIPrefixes = ["chord ", "Chord ", "triad ", "Triad ", "accord ", "Accord ", "Akkord ", "acorde ", "Acorde ", "和音 ", "和音", "和弦 ", "和弦", "– ", "- ", "→ ", "("]
    private static let bareISuffixes = [" –", " -", " →", ")", " in ", " (", " です", "。", "）", "，"]

    private static let tokenRegex: NSRegularExpression? = try? NSRegularExpression(
        pattern: #"\b(II|IV|VI|I|V)([abc])?\b"#,
        options: []
    )
}

/// Dedicated 2×2 serif Roman-numeral pad for chord inversion questions (`Ia`, `IIb`, `Ic`, `Va`).
struct ChordInversionPad: View {
    let options: [String]
    let eliminatedIndices: Set<Int>
    let solvedIndex: Int?
    let revealDisabled: Bool
    var selectedIndex: Int? = nil
    var isMockMode: Bool = false
    let onSelect: (Int) -> Void

    static func matches(_ options: [String]) -> Bool {
        guard options.count >= 2 else { return false }
        return options.allSatisfy { ChordInversionToken.parse($0) != nil }
    }

    var body: some View {
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach(Array(stride(from: 0, to: options.count, by: 2)), id: \.self) { rowStart in
                GridRow {
                    card(idx: rowStart, option: options[rowStart])
                    if rowStart + 1 < options.count {
                        card(idx: rowStart + 1, option: options[rowStart + 1])
                    } else {
                        Color.clear.frame(maxWidth: .infinity, minHeight: 74)
                    }
                }
            }
        }
        .transaction { $0.animation = nil }
    }

    private func card(idx: Int, option: String) -> some View {
        let token = ChordInversionToken.parse(option)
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

        let posColor: Color = if isSolved {
            ChromaticlyColor.sageMastery
        } else if isEliminated {
            ChromaticlyColor.coralError
        } else {
            ChromaticlyColor.cobaltAccent
        }

        return Button {
            ChromaticlyHaptics.tap()
            onSelect(idx)
        } label: {
            VStack(spacing: 4) {
                HStack(spacing: 6) {
                    if let token {
                        HStack(alignment: .lastTextBaseline, spacing: 1.5) {
                            Text(token.roman)
                                .font(.system(.title2, design: .serif, weight: .bold))
                                .foregroundStyle(isEliminated ? ChromaticlyColor.coralError.opacity(0.85) : ChromaticlyColor.inkPrimary)
                            Text(token.position)
                                .font(.system(.title3, design: .serif, weight: .semibold).italic())
                                .foregroundStyle(posColor)
                        }
                    } else {
                        Text(option)
                            .font(.system(.title2, design: .serif, weight: .bold))
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                    }

                    if isSolved {
                        Image(systemName: ChromaticlyIcon.masteryCheck)
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.sageMastery)
                    } else if isSelected {
                        Image(systemName: ChromaticlyIcon.masteryCheck)
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    } else if isEliminated {
                        Image(systemName: ChromaticlyIcon.dismiss)
                            .font(.caption.bold())
                            .foregroundStyle(ChromaticlyColor.coralError)
                    }
                }

                if !isMockMode, let token {
                    Text(LocalizedStringKey(token.positionSubtitle))
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, isMockMode ? 16 : 12)
            .frame(maxWidth: .infinity, minHeight: isMockMode ? 68 : 78)
            .background(fillColor, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isSolved || isEliminated || isSelected ? 1.8 : 1)
            )
            .opacity(isEliminated ? 0.72 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(isEliminated || revealDisabled)
        .accessibilityLabel(token?.spokenLabel(includeInversion: !isMockMode) ?? option)
    }
}
