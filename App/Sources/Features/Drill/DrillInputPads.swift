import AudioKitEngine
import MusicTheoryCore
import SwiftUI

/// Clean multiple-choice pad with zero A/B/C/D letter badges.
/// Supports true Socratic Retry: wrong guesses dim individually while remaining options stay live.
struct CleanChoicePad: View {
    let options: [String]
    let eliminatedIndices: Set<Int>
    let solvedIndex: Int?
    let revealDisabled: Bool
    let onSelect: (Int) -> Void

    var body: some View {
        let useSingleColumn = options.contains { $0.count > 16 }
        if useSingleColumn {
            VStack(spacing: 10) {
                ForEach(Array(options.enumerated()), id: \.offset) { idx, option in
                    choiceTile(idx: idx, option: option)
                }
            }
        } else {
            Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach(Array(stride(from: 0, to: options.count, by: 2)), id: \.self) { rowStart in
                    GridRow {
                        choiceTile(idx: rowStart, option: options[rowStart])
                        if rowStart + 1 < options.count {
                            choiceTile(idx: rowStart + 1, option: options[rowStart + 1])
                        } else {
                            Color.clear
                                .frame(maxWidth: .infinity, minHeight: 54)
                        }
                    }
                }
            }
        }
    }

    private func choiceTile(idx: Int, option: String) -> some View {
        let isEliminated = eliminatedIndices.contains(idx)
        let isSolved = solvedIndex == idx

        let borderColor: Color = if isSolved {
            ChromaticlyColor.sageMastery
        } else if isEliminated {
            ChromaticlyColor.coralError.opacity(0.75)
        } else {
            ChromaticlyColor.hairline
        }

        let fillColor: Color = if isSolved {
            ChromaticlyColor.sageMastery.opacity(0.12)
        } else if isEliminated {
            ChromaticlyColor.coralError.opacity(0.06)
        } else {
            ChromaticlyColor.cardWhite
        }

        let textColor: Color = if isSolved {
            ChromaticlyColor.inkPrimary
        } else if isEliminated {
            ChromaticlyColor.coralError.opacity(0.85)
        } else {
            ChromaticlyColor.inkPrimary
        }

        return Button {
            ChromaticlyHaptics.tap()
            onSelect(idx)
        } label: {
            HStack(spacing: 8) {
                Text(option)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(textColor)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .minimumScaleFactor(0.9)
                Spacer(minLength: 4)
                if isSolved {
                    Image(systemName: ChromaticlyIcon.masteryCheck)
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                        .animation(nil, value: isSolved)
                } else if isEliminated {
                    Image(systemName: ChromaticlyIcon.dismiss)
                        .font(.caption.bold())
                        .foregroundStyle(ChromaticlyColor.coralError.opacity(0.85))
                        .animation(nil, value: isEliminated)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .background(fillColor, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: isSolved || isEliminated ? 1.8 : 1)
            )
            .opacity(isEliminated ? 0.72 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(isEliminated || revealDisabled)
        .transaction { $0.animation = nil }
    }
}

/// Tactile note-entry keyboard with optional accidental toggle for `.noteLetterProduction` drills.
struct TactileNoteEntryPad: View {
    let options: [String]
    let eliminatedIndices: Set<Int>
    let solvedIndex: Int?
    let revealDisabled: Bool
    let showAccidentals: Bool
    let onSelect: (Int) -> Void

    @State private var selectedIndex: Int?
    @State private var selectedAccidental: Accidental = .natural

    var body: some View {
        VStack(spacing: 12) {
            if showAccidentals {
                HStack(spacing: 6) {
                    ForEach([Accidental.flat, .natural, .sharp], id: \.self) { acc in
                        let isOn = selectedAccidental == acc
                        Button {
                            selectedAccidental = acc
                        } label: {
                            Text(acc.symbol.isEmpty ? "♮" : acc.symbol)
                                .font(.headline)
                                .foregroundStyle(isOn ? .white : ChromaticlyColor.inkPrimary)
                                .frame(width: 48, height: 36)
                                .background(isOn ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                                .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: isOn ? 0 : 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 6) {
                ForEach(Array(options.enumerated()), id: \.offset) { idx, letter in
                    let isEliminated = eliminatedIndices.contains(idx)
                    let isSolved = solvedIndex == idx
                    let isSelected = selectedIndex == idx && !isSolved && !isEliminated

                    let bg: Color = if isSolved {
                        ChromaticlyColor.sageMastery
                    } else if isEliminated {
                        ChromaticlyColor.coralError.opacity(0.14)
                    } else if isSelected {
                        ChromaticlyColor.cobaltAccent
                    } else {
                        ChromaticlyColor.cardWhite
                    }

                    let fg: Color = if isSolved || isSelected {
                        .white
                    } else if isEliminated {
                        ChromaticlyColor.coralError
                    } else {
                        ChromaticlyColor.inkPrimary
                    }

                    Button {
                        selectedIndex = idx
                        if let noteLetter = NoteLetter.allCases.first(where: { $0.rawValue.uppercased() == letter.prefix(1).uppercased() }) {
                            AudioTheoryPlayer.shared.playSinglePitch(Pitch(letter: noteLetter, accidental: selectedAccidental, octave: 4))
                        }
                    } label: {
                        Text(letter)
                            .font(.headline.bold())
                            .foregroundStyle(fg)
                            .frame(maxWidth: .infinity, minHeight: 58)
                            .background(bg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(isEliminated ? ChromaticlyColor.coralError.opacity(0.6) : ChromaticlyColor.hairline, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(isEliminated || revealDisabled)
                }
            }

            if !revealDisabled {
                Button("Check") {
                    if let idx = selectedIndex {
                        onSelect(idx)
                        selectedIndex = nil
                    }
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())
                .disabled(selectedIndex == nil)
                .opacity(selectedIndex == nil ? 0.45 : 1.0)
            }
        }
        .animation(nil, value: eliminatedIndices)
        .animation(nil, value: solvedIndex)
    }
}

/// Tactile grouped-beat selector rendered automatically for irregular metre grouping options (e.g. "3 + 2", "2 + 3").
struct BeatGroupingPad: View {
    let options: [String]
    let eliminatedIndices: Set<Int>
    let solvedIndex: Int?
    let revealDisabled: Bool
    var selectedIndex: Int? = nil
    var isMockMode: Bool = false
    let onSelect: (Int) -> Void

    static func matches(_ options: [String]) -> Bool {
        guard options.count >= 2 else { return false }
        return options.allSatisfy { opt in
            let parts = opt.split(separator: "+").map { $0.trimmingCharacters(in: .whitespaces) }
            return parts.count >= 2 && parts.allSatisfy { Int($0) != nil }
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Array(options.enumerated()), id: \.offset) { idx, opt in
                let groups = opt.split(separator: "+").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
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

                let barTint: Color = if isSolved {
                    ChromaticlyColor.sageMastery
                } else if isEliminated {
                    ChromaticlyColor.coralError.opacity(0.6)
                } else {
                    ChromaticlyColor.cobaltAccent
                }

                Button {
                    ChromaticlyHaptics.tap()
                    if !isMockMode {
                        AudioTheoryPlayer.shared.playIrregularPulse(grouping: groups)
                    }
                    onSelect(idx)
                } label: {
                    HStack(spacing: 10) {
                        HStack(spacing: 8) {
                            ForEach(Array(groups.enumerated()), id: \.offset) { gIdx, size in
                                if gIdx > 0 {
                                    Rectangle()
                                        .fill(ChromaticlyColor.hairline)
                                        .frame(width: 1.5, height: 30)
                                }
                                VStack(spacing: 4) {
                                    Capsule()
                                        .fill(barTint)
                                        .frame(height: 3)
                                    HStack(spacing: 4) {
                                        ForEach(0..<size, id: \.self) { bIdx in
                                            Circle()
                                                .fill(bIdx == 0 ? barTint : barTint.opacity(0.24))
                                                .frame(width: bIdx == 0 ? 10 : 7, height: bIdx == 0 ? 10 : 7)
                                        }
                                    }
                                }
                            }
                        }
                        Spacer()
                        Text(opt)
                            .font(.subheadline.monospacedDigit().bold())
                            .foregroundStyle(isEliminated ? ChromaticlyColor.coralError : ChromaticlyColor.inkPrimary)
                        if isSolved {
                            Image(systemName: ChromaticlyIcon.masteryCheck)
                                .foregroundStyle(ChromaticlyColor.sageMastery)
                        } else if isSelected {
                            Image(systemName: ChromaticlyIcon.masteryCheck)
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        } else if isEliminated {
                            Image(systemName: ChromaticlyIcon.dismiss)
                                .font(.caption.bold())
                                .foregroundStyle(ChromaticlyColor.coralError)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        isSolved ? ChromaticlyColor.sageMastery.opacity(0.11) : (isSelected ? ChromaticlyColor.cobaltAccent.opacity(0.08) : ChromaticlyColor.cardWhite),
                        in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: isSolved || isEliminated || isSelected ? 1.8 : 1)
                    )
                    .opacity(isEliminated ? 0.72 : 1.0)
                }
                .buttonStyle(.plain)
                .disabled(isEliminated || revealDisabled)
                .transaction { $0.animation = nil }
            }
        }
    }
}
