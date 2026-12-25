import AudioKitEngine
import MusicTheoryCore
import SwiftUI

/// Tactile accidental + note-letter picker replacing English multiple choice for single-note questions.
public struct PitchNotePickerPad: View {
    public let expectedPitchName: String
    public let allowDoubleAccidentals: Bool
    public let isResolved: Bool
    public let triedPitches: [String]
    public let audiationLocked: Bool
    public let isMockMode: Bool
    public let onCommit: (NoteLetter, Accidental) -> Void

    @State private var selectedLetter: NoteLetter?
    @State private var selectedAccidental: Accidental = .natural

    private var accidentals: [Accidental] {
        allowDoubleAccidentals
            ? [.doubleFlat, .flat, .natural, .sharp, .doubleSharp]
            : [.flat, .natural, .sharp]
    }

    private var parsedExpected: (letter: NoteLetter, accidental: Accidental)? {
        ExerciseQuestion.parsePitchClass(expectedPitchName)
    }

    public init(
        expectedPitchName: String,
        allowDoubleAccidentals: Bool = true,
        isResolved: Bool,
        triedPitches: [String] = [],
        audiationLocked: Bool = false,
        isMockMode: Bool = false,
        initialSelection: (letter: NoteLetter, accidental: Accidental)? = nil,
        onCommit: @escaping (NoteLetter, Accidental) -> Void
    ) {
        self.expectedPitchName = expectedPitchName
        self.allowDoubleAccidentals = allowDoubleAccidentals
        self.isResolved = isResolved
        self.triedPitches = triedPitches
        self.audiationLocked = audiationLocked
        self.isMockMode = isMockMode
        self.onCommit = onCommit
        _selectedLetter = State(initialValue: initialSelection?.letter)
        _selectedAccidental = State(initialValue: initialSelection?.accidental ?? .natural)
    }

    private var readoutText: String {
        if isResolved {
            return expectedPitchName
        }
        guard let selectedLetter else { return "Select a note" }
        let sym = selectedAccidental == .natural ? "♮" : selectedAccidental.symbol
        return "\(selectedLetter.rawValue)\(sym)"
    }

    public var body: some View {
        VStack(spacing: 12) {
            AlabasterCard {
                VStack(spacing: 16) {
                    Text(readoutText)
                        .font(selectedLetter != nil || isResolved ? .system(.title2, design: .serif, weight: .bold) : .subheadline.weight(.medium))
                        .foregroundStyle(
                            isResolved
                                ? ChromaticlyColor.sageMastery
                                : (selectedLetter != nil ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.inkSecondary)
                        )
                        .padding(.horizontal, 22)
                        .padding(.vertical, 8)
                        .frame(minWidth: 108)
                        .background(
                            (isResolved ? ChromaticlyColor.sageMastery : ChromaticlyColor.cobaltAccent)
                                .opacity(selectedLetter != nil || isResolved ? 0.11 : 0.05),
                            in: Capsule()
                        )

                    if !triedPitches.isEmpty && !isResolved {
                        HStack(spacing: 6) {
                            ForEach(triedPitches, id: \.self) { tried in
                                HStack(spacing: 4) {
                                    Text(tried)
                                    Image(systemName: ChromaticlyIcon.dismiss)
                                        .font(.caption2.bold())
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.coralError)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(ChromaticlyColor.coralError.opacity(0.08), in: Capsule())
                                .overlay(Capsule().strokeBorder(ChromaticlyColor.coralError.opacity(0.35), lineWidth: 1))
                            }
                        }
                    }

                    HStack(spacing: 8) {
                        ForEach(accidentals, id: \.self) { acc in
                            let isActive = isResolved
                                ? (parsedExpected?.accidental == acc)
                                : (selectedAccidental == acc)
                            Button {
                                guard !isResolved else { return }
                                ChromaticlyHaptics.tap()
                                selectedAccidental = acc
                                if let letter = selectedLetter {
                                    if !audiationLocked && !isMockMode {
                                        AudioTheoryPlayer.shared.playSinglePitch(Pitch(letter: letter, accidental: acc, octave: 4))
                                    }
                                    if isMockMode {
                                        onCommit(letter, acc)
                                    }
                                }
                            } label: {
                                Text(acc == .natural ? "♮" : acc.symbol)
                                    .font(.headline.weight(.semibold))
                                    .foregroundStyle(isActive ? .white : ChromaticlyColor.inkPrimary)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .background(
                                        isActive
                                            ? (isResolved ? ChromaticlyColor.sageMastery : ChromaticlyColor.cobaltAccent)
                                            : ChromaticlyColor.alabasterMuted,
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .strokeBorder(isActive ? Color.clear : ChromaticlyColor.hairline, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(isResolved)
                            .accessibilityLabel(accAccessibilityLabel(acc))
                        }
                    }

                    HStack(spacing: 6) {
                        ForEach(NoteLetter.allCases, id: \.self) { letter in
                            let isActive = isResolved
                                ? (parsedExpected?.letter == letter)
                                : (selectedLetter == letter)
                            Button {
                                guard !isResolved else { return }
                                ChromaticlyHaptics.tap()
                                selectedLetter = letter
                                if !audiationLocked && !isMockMode {
                                    AudioTheoryPlayer.shared.playSinglePitch(Pitch(letter: letter, accidental: selectedAccidental, octave: 4))
                                }
                                if isMockMode {
                                    onCommit(letter, selectedAccidental)
                                }
                            } label: {
                                Text(letter.rawValue)
                                    .font(.headline.bold())
                                    .foregroundStyle(isActive ? .white : ChromaticlyColor.inkPrimary)
                                    .frame(maxWidth: .infinity, minHeight: 58)
                                    .background(
                                        isActive
                                            ? (isResolved ? ChromaticlyColor.sageMastery : ChromaticlyColor.cobaltAccent)
                                            : ChromaticlyColor.alabasterCanvas,
                                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .strokeBorder(isActive ? Color.clear : ChromaticlyColor.hairline, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                            .disabled(isResolved)
                            .accessibilityLabel("Note \(letter.rawValue)")
                        }
                    }
                }
            }

            if !isResolved && !isMockMode {
                Button("Check") {
                    guard let selectedLetter else { return }
                    onCommit(selectedLetter, selectedAccidental)
                    self.selectedLetter = nil
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())
                .disabled(selectedLetter == nil)
                .opacity(selectedLetter == nil ? 0.45 : 1.0)
            }
        }
        .transaction { $0.animation = nil }
    }

    private func accAccessibilityLabel(_ acc: Accidental) -> String {
        switch acc {
        case .doubleFlat: "Double flat"
        case .flat: "Flat"
        case .natural: "Natural"
        case .sharp: "Sharp"
        case .doubleSharp: "Double sharp"
        }
    }
}
