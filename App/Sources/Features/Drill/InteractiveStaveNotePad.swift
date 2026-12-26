import AudioKitEngine
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Interactive target-clef stave where students tap, drag, or step-nudge a note directly into place.
public struct InteractiveStaveNotePad: View {
    @Environment(\.colorScheme) private var colorScheme

    public let target: StaveNoteTarget
    public let isResolved: Bool
    public let isSuccess: Bool
    public let triedPositions: [Int]
    public let audiationLocked: Bool
    public let isMockMode: Bool
    public let onCommit: (Int) -> Void

    @State private var placedPosition: Int

    private let minPosition = -3
    private let maxPosition = 11

    public init(
        target: StaveNoteTarget,
        isResolved: Bool,
        isSuccess: Bool,
        triedPositions: [Int] = [],
        audiationLocked: Bool = false,
        isMockMode: Bool = false,
        initialPosition: Int? = nil,
        onCommit: @escaping (Int) -> Void
    ) {
        self.target = target
        self.isResolved = isResolved
        self.isSuccess = isSuccess
        self.triedPositions = triedPositions
        self.audiationLocked = audiationLocked
        self.isMockMode = isMockMode
        self.onCommit = onCommit
        _placedPosition = State(initialValue: initialPosition ?? target.initialStaffPosition)
        BravuraFontLoader.ensureRegistered()
    }

    private var displayedPosition: Int {
        isResolved ? target.expectedStaffPosition : placedPosition
    }

    private var noteColor: Color {
        if isResolved {
            return ChromaticlyColor.sageMastery
        }
        return ChromaticlyColor.cobaltAccent
    }

    public var body: some View {
        VStack(spacing: 12) {
            AlabasterCard {
                VStack(spacing: 10) {
                    Text(isResolved ? Clef.describe(position: displayedPosition) : "Tap the stave or use the arrows")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(isResolved ? ChromaticlyColor.sageMastery : ChromaticlyColor.inkSecondary)

                    staveCanvas
                        .frame(height: 168)

                    if !isResolved {
                        stepperRow
                    }

                    if !triedPositions.isEmpty && !isResolved {
                        HStack(spacing: 6) {
                            ForEach(triedPositions, id: \.self) { pos in
                                HStack(spacing: 4) {
                                    Text("Tried: \(Clef.describe(position: pos))")
                                    Image(systemName: ChromaticlyIcon.dismiss)
                                        .font(.caption2.bold())
                                }
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.coralError)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(ChromaticlyColor.coralError.opacity(0.08), in: Capsule())
                                .overlay(Capsule().strokeBorder(ChromaticlyColor.coralError.opacity(0.35), lineWidth: 1))
                            }
                        }
                    }
                }
            }

            if !isResolved && !isMockMode {
                Button("Check") {
                    onCommit(placedPosition)
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())
            }
        }
        .transaction { $0.animation = nil }
    }

    private var staveCanvas: some View {
        GeometryReader { geo in
            let height = geo.size.height
            let staffSpacing: CGFloat = min(13.5, max(10.0, height / 11.5))
            let halfStep = staffSpacing / 2.0
            let staffHeight = staffSpacing * 4.0
            let topLineY = (height - staffHeight) / 2.0
            let bottomLineY = topLineY + staffHeight
            let leftMargin: CGFloat = 12
            let rightMargin: CGFloat = geo.size.width - 12
            let smuflSize = staffSpacing * 4.0
            let noteheadWidth = staffSpacing * 1.18
            let inkColor: Color = colorScheme == .light
                ? Color(red: 0.09, green: 0.10, blue: 0.12)
                : Color(red: 0.94, green: 0.95, blue: 0.97)

            Canvas { context, _ in
                for line in 0..<5 {
                    let y = bottomLineY - CGFloat(line) * staffSpacing
                    var path = Path()
                    path.move(to: CGPoint(x: leftMargin, y: y))
                    path.addLine(to: CGPoint(x: rightMargin, y: y))
                    context.stroke(path, with: .color(inkColor.opacity(0.85)), lineWidth: 1.15)
                }

                let clefGlyph: String
                let clefLineOffset: CGFloat
                switch target.targetClef {
                case .treble:
                    clefGlyph = SMuFLGlyph.gClef
                    clefLineOffset = 1
                case .alto:
                    clefGlyph = SMuFLGlyph.cClef
                    clefLineOffset = 2
                case .tenor:
                    clefGlyph = SMuFLGlyph.cClef
                    clefLineOffset = 3
                case .bass:
                    clefGlyph = SMuFLGlyph.fClef
                    clefLineOffset = 3
                }
                context.draw(
                    Text(clefGlyph)
                        .font(BravuraFontLoader.font(size: smuflSize))
                        .foregroundStyle(inkColor),
                    at: CGPoint(x: leftMargin + 24, y: bottomLineY - clefLineOffset * staffSpacing),
                    anchor: .center
                )

                let noteX = geo.size.width * 0.54
                let pos = displayedPosition
                let noteY = bottomLineY - CGFloat(pos) * halfStep
                let ledgerHalfWidth = noteheadWidth * 0.85

                if pos <= -2 {
                    for p in stride(from: -2, through: pos, by: -2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: noteX - ledgerHalfWidth, y: ly))
                        lPath.addLine(to: CGPoint(x: noteX + ledgerHalfWidth, y: ly))
                        context.stroke(lPath, with: .color(inkColor.opacity(0.9)), lineWidth: 1.15)
                    }
                }
                if pos >= 10 {
                    for p in stride(from: 10, through: pos, by: 2) {
                        let ly = bottomLineY - CGFloat(p) * halfStep
                        var lPath = Path()
                        lPath.move(to: CGPoint(x: noteX - ledgerHalfWidth, y: ly))
                        lPath.addLine(to: CGPoint(x: noteX + ledgerHalfWidth, y: ly))
                        context.stroke(lPath, with: .color(inkColor.opacity(0.9)), lineWidth: 1.15)
                    }
                }

                let halo = Path(ellipseIn: CGRect(
                    x: noteX - noteheadWidth * 1.15,
                    y: noteY - staffSpacing * 0.95,
                    width: noteheadWidth * 2.3,
                    height: staffSpacing * 1.9
                ))
                context.fill(halo, with: .color(noteColor.opacity(0.14)))

                context.draw(
                    Text(SMuFLGlyph.noteheadWhole)
                        .font(BravuraFontLoader.font(size: smuflSize))
                        .foregroundStyle(noteColor),
                    at: CGPoint(x: noteX, y: noteY),
                    anchor: .center
                )
            }
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture()
                    .onEnded { value in
                        guard !isResolved else { return }
                        let rawPos = Int(((bottomLineY - value.location.y) / halfStep).rounded())
                        updatePosition(rawPos)
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(target.targetClef.title) clef target stave, note on \(Clef.describe(position: displayedPosition))")
        }
    }

    private var stepperRow: some View {
        HStack(spacing: 16) {
            Button {
                updatePosition(placedPosition - 1)
            } label: {
                Image(systemName: ChromaticlyIcon.chevronDown)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(placedPosition > minPosition ? ChromaticlyColor.inkPrimary : ChromaticlyColor.inkSecondary.opacity(0.35))
                    .frame(width: 44, height: 44)
                    .background(ChromaticlyColor.alabasterMuted, in: Circle())
                    .overlay(Circle().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(placedPosition <= minPosition)
            .accessibilityLabel("Move note down one step")

            Text(Clef.describe(position: placedPosition))
                .font(.caption.weight(.semibold))
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(minWidth: 112)
                .background(ChromaticlyColor.alabasterMuted, in: Capsule())

            Button {
                updatePosition(placedPosition + 1)
            } label: {
                Image(systemName: ChromaticlyIcon.chevronUp)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(placedPosition < maxPosition ? ChromaticlyColor.inkPrimary : ChromaticlyColor.inkSecondary.opacity(0.35))
                    .frame(width: 44, height: 44)
                    .background(ChromaticlyColor.alabasterMuted, in: Circle())
                    .overlay(Circle().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(placedPosition >= maxPosition)
            .accessibilityLabel("Move note up one step")
        }
    }

    private func updatePosition(_ candidate: Int) {
        let clamped = max(minPosition, min(maxPosition, candidate))
        guard clamped != placedPosition || isMockMode else { return }
        placedPosition = clamped
        ChromaticlyHaptics.tap()
        if !audiationLocked && !isMockMode {
            let pitch = target.targetClef.pitch(atPosition: clamped)
            AudioTheoryPlayer.shared.playSinglePitch(pitch)
        }
        if isMockMode {
            onCommit(clamped)
        }
    }
}
