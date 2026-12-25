import AudioKitEngine
import MusicTheoryCore
import SwiftUI

/// Reusable 1-octave tactile piano keyboard (C4–C5) with raised dark black keys.
public struct ChromaticlyPianoKeyboard: View {
    public let highlightedPitch: Pitch?
    public let anchorPitch: Pitch?
    public let height: CGFloat
    public let onSelect: (Pitch) -> Void

    private let whiteNotes: [(String, Pitch)] = [
        ("C4", Pitch(letter: .c, octave: 4)),
        ("D4", Pitch(letter: .d, octave: 4)),
        ("E4", Pitch(letter: .e, octave: 4)),
        ("F4", Pitch(letter: .f, octave: 4)),
        ("G4", Pitch(letter: .g, octave: 4)),
        ("A4", Pitch(letter: .a, octave: 4)),
        ("B4", Pitch(letter: .b, octave: 4)),
        ("C5", Pitch(letter: .c, octave: 5)),
    ]

    private let blackNotes: [(Int, Pitch)] = [
        (0, Pitch(letter: .c, accidental: .sharp, octave: 4)),
        (1, Pitch(letter: .d, accidental: .sharp, octave: 4)),
        (3, Pitch(letter: .f, accidental: .sharp, octave: 4)),
        (4, Pitch(letter: .g, accidental: .sharp, octave: 4)),
        (5, Pitch(letter: .a, accidental: .sharp, octave: 4)),
    ]

    public init(
        highlightedPitch: Pitch? = Pitch(letter: .c, octave: 4),
        anchorPitch: Pitch? = nil,
        height: CGFloat = 128,
        onSelect: @escaping (Pitch) -> Void = { AudioTheoryPlayer.shared.playSinglePitch($0) }
    ) {
        self.highlightedPitch = highlightedPitch
        self.anchorPitch = anchorPitch
        self.height = height
        self.onSelect = onSelect
    }

    public var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = 3
            let whiteCount = CGFloat(whiteNotes.count)
            let whiteWidth = (geo.size.width - gap * (whiteCount - 1)) / whiteCount
            let blackWidth = whiteWidth * 0.62

            ZStack(alignment: .topLeading) {
                HStack(spacing: gap) {
                    ForEach(whiteNotes, id: \.0) { label, pitch in
                        let isHighlighted = highlightedPitch?.midiNumber == pitch.midiNumber
                        let isAnchor = anchorPitch?.midiNumber == pitch.midiNumber
                        Button {
                            ChromaticlyHaptics.tap()
                            onSelect(pitch)
                        } label: {
                            VStack {
                                Spacer()
                                Text(label)
                                    .font(.caption2.bold())
                                    .foregroundStyle(isHighlighted ? .white : ChromaticlyColor.inkPrimary)
                                    .padding(.bottom, 10)
                            }
                            .frame(width: whiteWidth, height: height)
                            .background(
                                isHighlighted
                                    ? ChromaticlyColor.cobaltAccent
                                    : (isAnchor ? ChromaticlyColor.cobaltAccent.opacity(0.14) : ChromaticlyColor.alabasterCanvas),
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                ForEach(blackNotes, id: \.0) { seamIdx, pitch in
                    let isHighlighted = highlightedPitch?.midiNumber == pitch.midiNumber
                    let seamX = CGFloat(seamIdx + 1) * (whiteWidth + gap) - gap / 2.0
                    Button {
                        ChromaticlyHaptics.tap()
                        onSelect(pitch)
                    } label: {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(isHighlighted ? ChromaticlyColor.cobaltAccent : Color(red: 0.12, green: 0.13, blue: 0.16))
                            .frame(width: blackWidth, height: height * 0.61)
                            .shadow(color: Color.black.opacity(0.22), radius: 3, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    .offset(x: seamX - blackWidth / 2.0)
                }
            }
        }
        .frame(height: height)
    }
}
