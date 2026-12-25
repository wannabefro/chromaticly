import MusicTheoryCore
import NotationKit
import SwiftUI

/// Authoritative design tokens matching the Chromaticly Visual Workflow.
public enum ChromaticlyColor {
    /// Warm Alabaster canvas (#F7F6F3)
    public static let alabasterCanvas = Color(red: 0.969, green: 0.965, blue: 0.953)
    /// Soft stone tint for nested pills and badges
    public static let alabasterMuted = Color(red: 0.941, green: 0.935, blue: 0.918)
    /// Pure white opaque card (#FFFFFF)
    public static let cardWhite = Color.white
    /// Deep Cobalt Blue primary accent (#1E4FD6)
    public static let cobaltAccent = Color(red: 0.118, green: 0.310, blue: 0.839)
    /// Muted Sage Green for mastery floors met
    public static let sageMastery = Color(red: 0.298, green: 0.569, blue: 0.420)
    /// Warm Amber for below-floor sections and stave diagnostic ring
    public static let amberAttention = Color(red: 0.902, green: 0.569, blue: 0.129)
    /// Muted Coral for wrong answer outline
    public static let coralError = Color(red: 0.824, green: 0.322, blue: 0.282)
    /// Subtle hairline divider
    public static let hairline = Color.black.opacity(0.08)
    /// Primary ink
    public static let inkPrimary = Color(red: 0.098, green: 0.106, blue: 0.122)
    /// Secondary muted text
    public static let inkSecondary = Color(red: 0.396, green: 0.412, blue: 0.447)
}

public enum ChromaticlySpacing {
    public static let screenPadding: CGFloat = 20
    public static let cardPadding: CGFloat = 18
    public static let sectionGap: CGFloat = 16
    public static let cardRadius: CGFloat = 20
}

/// Adaptive two-pane container for **iPhone Duo** and iPad regular width.
/// - Compact / Outer Cover / Standard iPhone: stacks `primary` above `secondary`.
/// - Unfolded iPhone Duo / Regular width: uses iOS 27.1 `ArrangementView(.split)`
///   with clean `HStack` fallback on iOS 26.0–27.0 so nothing ever straddles the hinge.
public struct DuoAdaptiveSplitView<Primary: View, Secondary: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let primary: Primary
    private let secondary: Secondary

    public init(
        @ViewBuilder primary: () -> Primary,
        @ViewBuilder secondary: () -> Secondary
    ) {
        self.primary = primary()
        self.secondary = secondary()
    }

    public var body: some View {
        if horizontalSizeClass == .regular {
            unfoldedSplitBody
        } else {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                primary
                secondary
            }
        }
    }

    @ViewBuilder
    private var unfoldedSplitBody: some View {
        if #available(iOS 27.1, *) {
            ArrangementView {
                primary
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } secondary: {
                secondary
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .arrangementViewStyle(.split)
        } else {
            HStack(alignment: .top, spacing: ChromaticlySpacing.sectionGap) {
                primary
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                secondary
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
    }
}

public struct AlabasterCard<Content: View>: View {
    private let showStaffWatermark: Bool
    private let content: Content

    public init(showStaffWatermark: Bool = false, @ViewBuilder content: () -> Content) {
        self.showStaffWatermark = showStaffWatermark
        self.content = content()
    }

    public var body: some View {
        content
            .padding(ChromaticlySpacing.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack {
                    ChromaticlyColor.cardWhite
                    if showStaffWatermark {
                        ManuscriptStaffLines(opacity: 0.045, lineSpacing: 8)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: ChromaticlySpacing.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ChromaticlySpacing.cardRadius, style: .continuous)
                    .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 4)
    }
}

/// Whisper-quiet 5-line musical manuscript backdrop.
public struct ManuscriptStaffLines: View {
    public let opacity: Double
    public let lineSpacing: CGFloat

    public init(opacity: Double = 0.06, lineSpacing: CGFloat = 9) {
        self.opacity = opacity
        self.lineSpacing = lineSpacing
    }

    public var body: some View {
        Canvas { context, size in
            let totalHeight = lineSpacing * 4
            let topY = (size.height - totalHeight) / 2.0
            for idx in 0..<5 {
                let y = topY + CGFloat(idx) * lineSpacing
                var path = Path()
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(path, with: .color(ChromaticlyColor.cobaltAccent.opacity(opacity)), lineWidth: 1)
            }
        }
        .allowsHitTesting(false)
    }
}

/// Engraved Bravura clef medallion for onboarding, headers, and conservatory cards.
public struct ClefMedallion: View {
    public let glyph: String
    public let size: CGFloat

    public init(glyph: String = SMuFLGlyph.gClef, size: CGFloat = 68) {
        self.glyph = glyph
        self.size = size
        BravuraFontLoader.ensureRegistered()
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(ChromaticlyColor.cardWhite)
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .strokeBorder(ChromaticlyColor.cobaltAccent.opacity(0.18), lineWidth: 1.5)
                )
                .shadow(color: ChromaticlyColor.cobaltAccent.opacity(0.10), radius: 12, x: 0, y: 6)

            ManuscriptStaffLines(opacity: 0.14, lineSpacing: size * 0.10)
                .frame(width: size * 0.72, height: size * 0.55)
                .clipShape(Circle())

            Text(glyph)
                .font(BravuraFontLoader.font(size: size * 0.44))
                .foregroundStyle(ChromaticlyColor.cobaltAccent)
        }
    }
}

/// Tactile primary pill button style with subtle press compression and cobalt elevation.
public struct ChromaticlyPrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .background(
                ChromaticlyColor.cobaltAccent
                    .opacity(configuration.isPressed ? 0.88 : 1.0),
                in: Capsule()
            )
            .shadow(
                color: ChromaticlyColor.cobaltAccent.opacity(configuration.isPressed ? 0.08 : 0.22),
                radius: configuration.isPressed ? 4 : 10,
                x: 0,
                y: configuration.isPressed ? 2 : 5
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

/// Musical badge icon per Grade 5 exam section.
public struct SectionGlyphBadge: View {
    public let section: Grade5Section
    public let tint: Color

    public init(section: Grade5Section, tint: Color = ChromaticlyColor.cobaltAccent) {
        self.section = section
        self.tint = tint
        BravuraFontLoader.ensureRegistered()
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(tint.opacity(0.10))
                .frame(width: 32, height: 32)

            switch section {
            case .keysAndScales:
                Text(SMuFLGlyph.accidentalSharp)
                    .font(BravuraFontLoader.font(size: 22))
                    .foregroundStyle(tint)
            case .pitchAndTransposition:
                Text(SMuFLGlyph.cClef)
                    .font(BravuraFontLoader.font(size: 16))
                    .foregroundStyle(tint)
            case .rhythm:
                Image(systemName: "metronome.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tint)
            case .intervals:
                Image(systemName: "arrow.up.and.down")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(tint)
            case .chordsAndCadences:
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(tint)
            case .termsAndSigns:
                Text("tr")
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .italic()
                    .foregroundStyle(tint)
            case .musicInContext:
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(tint)
            }
        }
    }
}
