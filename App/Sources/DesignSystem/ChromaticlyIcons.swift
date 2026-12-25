import NotationKit
import SwiftUI

/// Single source of truth for SF Symbols and musical lab icons across Chromaticly.
public enum ChromaticlyIcon {
    // Tabs & shortcuts
    public static let tabToday = "calendar"
    public static let tabLearn = "book"
    public static let tabMocks = "list.clipboard"
    public static let tabReference = "books.vertical"
    public static let shortcut = "music.note"

    // Tactile Labs (Clefs renders a real Bravura C-clef via LabIconView)
    public static let labTranspose = "arrow.left.arrow.right"
    public static let labMeter = "metronome.fill"

    // Audio & haptics
    public static let audioPlay = "waveform"
    public static let audioLocked = "ear"
    public static let hapticPulse = "iphone.radiowaves.left.and.right"

    // Coaching & hints
    public static let hint = "lightbulb"
    public static let hintActive = "lightbulb.fill"

    // Status & controls
    public static let masteryCheck = "checkmark.circle.fill"
    public static let unlockedSeal = "checkmark.seal.fill"
    public static let optionUnselected = "circle"
    public static let dismiss = "xmark"
    public static let settings = "gearshape"
    public static let reminders = "bell"
    public static let remindersActive = "bell.badge"
    public static let share = "square.and.arrow.up"
    public static let questionGrid = "square.grid.2x2"

    // Navigation arrows
    public static let chevronRight = "chevron.right"
    public static let chevronLeft = "chevron.left"
    public static let chevronDown = "chevron.down"
    public static let chevronUp = "chevron.up"
    public static let arrowRight = "arrow.right"
}

public enum TactileLabKind: Sendable {
    case clefs
    case transpose
    case meter
}

/// Shared musical lab icon ensuring Learn and Reference render identical glyphs.
public struct LabIconView: View {
    public let lab: TactileLabKind
    public var size: CGFloat = 22
    public var tint: Color = ChromaticlyColor.cobaltAccent

    public init(lab: TactileLabKind, size: CGFloat = 22, tint: Color = ChromaticlyColor.cobaltAccent) {
        self.lab = lab
        self.size = size
        self.tint = tint
        BravuraFontLoader.ensureRegistered()
    }

    public var body: some View {
        Color.clear
            .frame(width: size + 6, height: size + 6)
            .overlay {
                switch lab {
                case .clefs:
                    Canvas { context, canvasSize in
                        context.draw(
                            Text(SMuFLGlyph.cClef)
                                .font(BravuraFontLoader.font(size: size * 0.92))
                                .foregroundStyle(tint),
                            at: CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2),
                            anchor: .center
                        )
                    }
                case .transpose:
                    Image(systemName: ChromaticlyIcon.labTranspose)
                        .font(.system(size: size * 0.82, weight: .semibold))
                        .foregroundStyle(tint)
                case .meter:
                    Image(systemName: ChromaticlyIcon.labMeter)
                        .font(.system(size: size * 0.82, weight: .semibold))
                        .foregroundStyle(tint)
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}
