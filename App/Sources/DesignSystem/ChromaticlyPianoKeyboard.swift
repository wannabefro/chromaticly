import AudioKitEngine
import MusicTheoryCore
import SwiftUI

/// Reusable 1-octave tactile piano keyboard with authentic light ivory keys and dark raised sharps.
public struct ChromaticlyPianoKeyboard: View {
    public let highlightedPitch: Pitch?
    public let anchorPitch: Pitch?
    public let height: CGFloat
    public let baseOctave: Int
    public let onSelect: (Pitch) -> Void

    private var whiteNotes: [(String, Pitch)] {
        [
            ("C\(baseOctave)", Pitch(letter: .c, octave: baseOctave)),
            ("D\(baseOctave)", Pitch(letter: .d, octave: baseOctave)),
            ("E\(baseOctave)", Pitch(letter: .e, octave: baseOctave)),
            ("F\(baseOctave)", Pitch(letter: .f, octave: baseOctave)),
            ("G\(baseOctave)", Pitch(letter: .g, octave: baseOctave)),
            ("A\(baseOctave)", Pitch(letter: .a, octave: baseOctave)),
            ("B\(baseOctave)", Pitch(letter: .b, octave: baseOctave)),
            ("C\(baseOctave + 1)", Pitch(letter: .c, octave: baseOctave + 1)),
        ]
    }

    private var blackNotes: [(Int, Pitch)] {
        [
            (0, Pitch(letter: .c, accidental: .sharp, octave: baseOctave)),
            (1, Pitch(letter: .d, accidental: .sharp, octave: baseOctave)),
            (3, Pitch(letter: .f, accidental: .sharp, octave: baseOctave)),
            (4, Pitch(letter: .g, accidental: .sharp, octave: baseOctave)),
            (5, Pitch(letter: .a, accidental: .sharp, octave: baseOctave)),
        ]
    }

    public init(
        highlightedPitch: Pitch? = Pitch(letter: .c, octave: 4),
        anchorPitch: Pitch? = nil,
        height: CGFloat = 128,
        baseOctave: Int = 4,
        onSelect: @escaping (Pitch) -> Void = { AudioTheoryPlayer.shared.playSinglePitch($0) }
    ) {
        self.highlightedPitch = highlightedPitch
        self.anchorPitch = anchorPitch
        self.height = height
        self.baseOctave = baseOctave
        self.onSelect = onSelect
    }

    public var body: some View {
        let ivory = Color(red: 0.96, green: 0.96, blue: 0.95)
        let darkInk = Color(red: 0.12, green: 0.13, blue: 0.16)
        let ebony = Color(red: 0.10, green: 0.11, blue: 0.14)
        let whiteShape = UnevenRoundedRectangle(
            topLeadingRadius: 0,
            bottomLeadingRadius: 7,
            bottomTrailingRadius: 7,
            topTrailingRadius: 0,
            style: .continuous
        )
        let blackShape = UnevenRoundedRectangle(
            topLeadingRadius: 0,
            bottomLeadingRadius: 5,
            bottomTrailingRadius: 5,
            topTrailingRadius: 0,
            style: .continuous
        )

        GeometryReader { geo in
            let gap: CGFloat = 1.5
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
                                    .foregroundStyle(isHighlighted ? .white : darkInk)
                                    .padding(.bottom, 10)
                            }
                            .frame(width: whiteWidth, height: height)
                            .background(
                                isHighlighted
                                    ? ChromaticlyColor.cobaltAccent
                                    : (isAnchor ? ChromaticlyColor.cobaltAccent.opacity(0.22) : ivory),
                                in: whiteShape
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(pitch.displayName)
                    }
                }

                ForEach(blackNotes, id: \.0) { seamIdx, pitch in
                    let isHighlighted = highlightedPitch?.midiNumber == pitch.midiNumber
                    let seamX = CGFloat(seamIdx + 1) * (whiteWidth + gap) - gap / 2.0
                    Button {
                        ChromaticlyHaptics.tap()
                        onSelect(pitch)
                    } label: {
                        blackShape
                            .fill(isHighlighted ? ChromaticlyColor.cobaltAccent : ebony)
                            .frame(width: blackWidth, height: height * 0.61)
                            .overlay(
                                blackShape
                                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.75)
                            )
                            .shadow(color: Color.black.opacity(0.28), radius: 3, x: 0, y: 2)
                    }
                    .buttonStyle(.plain)
                    .offset(x: seamX - blackWidth / 2.0)
                    .accessibilityLabel(pitch.displayName)
                }

                Rectangle()
                    .fill(ebony.opacity(0.85))
                    .frame(height: 2)
            }
            .background(Color.black.opacity(0.16))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
            )
        }
        .frame(height: height)
    }
}
