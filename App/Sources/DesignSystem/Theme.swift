import MusicTheoryCore
import NotationKit
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

private func adaptiveColor(
    light: (CGFloat, CGFloat, CGFloat, CGFloat),
    dark: (CGFloat, CGFloat, CGFloat, CGFloat)
) -> Color {
    #if canImport(UIKit)
    Color(uiColor: UIColor { traits in
        let c = traits.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: c.0, green: c.1, blue: c.2, alpha: c.3)
    })
    #else
    Color(red: light.0, green: light.1, blue: light.2, opacity: light.3)
    #endif
}

/// Authoritative adaptive design tokens matching the Chromaticly Visual Workflow.
public enum ChromaticlyColor {
    /// Warm Alabaster canvas (#F7F6F3) / Deep Charcoal (#141518)
    public static let alabasterCanvas = adaptiveColor(
        light: (0.969, 0.965, 0.953, 1.0),
        dark: (0.078, 0.082, 0.094, 1.0)
    )
    /// Soft stone tint for nested pills and badges
    public static let alabasterMuted = adaptiveColor(
        light: (0.941, 0.933, 0.918, 1.0),
        dark: (0.118, 0.125, 0.145, 1.0)
    )
    /// Pure white opaque card (#FFFFFF) / Elevated slate (#1C1E23)
    public static let cardWhite = adaptiveColor(
        light: (1.0, 1.0, 1.0, 1.0),
        dark: (0.110, 0.118, 0.137, 1.0)
    )
    /// Deep Cobalt Blue primary accent (#1E4FD6) / AA-contrast Cobalt (#3B6EF5)
    public static let cobaltAccent = adaptiveColor(
        light: (0.118, 0.310, 0.839, 1.0),
        dark: (0.231, 0.431, 0.961, 1.0)
    )
    /// Muted Sage Green for mastery floors met
    public static let sageMastery = adaptiveColor(
        light: (0.298, 0.569, 0.420, 1.0),
        dark: (0.376, 0.690, 0.514, 1.0)
    )
    /// Warm Amber for below-floor sections and stave diagnostic ring
    public static let amberAttention = adaptiveColor(
        light: (0.902, 0.569, 0.129, 1.0),
        dark: (0.961, 0.651, 0.231, 1.0)
    )
    /// Muted Coral for wrong answer outline
    public static let coralError = adaptiveColor(
        light: (0.824, 0.322, 0.282, 1.0),
        dark: (0.925, 0.420, 0.380, 1.0)
    )
    /// Subtle hairline divider
    public static let hairline = adaptiveColor(
        light: (0.0, 0.0, 0.0, 0.08),
        dark: (1.0, 1.0, 1.0, 0.11)
    )
    /// Primary ink
    public static let inkPrimary = adaptiveColor(
        light: (0.098, 0.106, 0.122, 1.0),
        dark: (0.957, 0.961, 0.969, 1.0)
    )
    /// Secondary muted text
    public static let inkSecondary = adaptiveColor(
        light: (0.396, 0.412, 0.447, 1.0),
        dark: (0.635, 0.651, 0.690, 1.0)
    )
    /// Calm muted indigo accent for harmonic balance across sections
    private static let slateIndigo = adaptiveColor(
        light: (0.325, 0.365, 0.643, 1.0),
        dark: (0.478, 0.525, 0.835, 1.0)
    )
    /// Calm muted slate accent for transposition and context
    private static let softSlate = adaptiveColor(
        light: (0.420, 0.463, 0.525, 1.0),
        dark: (0.588, 0.635, 0.706, 1.0)
    )

    public static func sectionAccent(for section: Grade5Section) -> Color {
        switch section {
        case .keysAndScales: cobaltAccent
        case .rhythm: sageMastery
        case .pitchAndTransposition: softSlate
        case .intervals: amberAttention
        case .chordsAndCadences: slateIndigo
        case .termsAndSigns: sageMastery.opacity(0.85)
        case .musicInContext: cobaltAccent.opacity(0.78)
        }
    }
}

public enum ChromaticlySpacing {
    public static let screenPadding: CGFloat = 20
    public static let cardPadding: CGFloat = 18
    public static let sectionGap: CGFloat = 16
    public static let cardRadius: CGFloat = 20
}

/// Subtle tactile haptics tailored for a calm conservatory study experience.
@MainActor
public enum ChromaticlyHaptics {
    public static func tap() {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }

    public static func success() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    public static func retry() {
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        #endif
    }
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
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            } secondary: {
                secondary
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .arrangementViewStyle(.split)
        } else {
            HStack(alignment: .top, spacing: ChromaticlySpacing.sectionGap) {
                primary
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                secondary
                    .frame(maxWidth: .infinity, alignment: .topLeading)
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

/// Chromaticly brand app-icon squircle for the G clef, or an optically-centered SMuFL medallion for other clefs.
public struct ClefMedallion: View {
    public let glyph: String
    public let size: CGFloat

    public init(glyph: String = SMuFLGlyph.gClef, size: CGFloat = 68) {
        self.glyph = glyph
        self.size = size
        if glyph != SMuFLGlyph.gClef {
            BravuraFontLoader.ensureRegistered()
        }
    }

    public var body: some View {
        if glyph == SMuFLGlyph.gClef {
            let cornerRadius = size * 0.225
            let rimWidth = max(0.75, size * 0.018)
            Image("ChromaticlyBrandIcon")
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fill)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.32), Color.white.opacity(0.06)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: rimWidth
                        )
                )
                .shadow(color: Color.black.opacity(0.14), radius: size * 0.14, x: 0, y: size * 0.07)
                .accessibilityHidden(true)
        } else {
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
                    .accessibilityHidden(true)
            }
            .frame(width: size, height: size)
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

/// Matching secondary outline pill button style for paired actions.
public struct ChromaticlySecondaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(ChromaticlyColor.inkPrimary)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 52)
            .background(
                ChromaticlyColor.cardWhite
                    .opacity(configuration.isPressed ? 0.85 : 1.0),
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

public extension View {
    @ViewBuilder
    func chromaticlyGlassPill() -> some View {
        if #available(iOS 26.0, *) {
            self
                .glassEffect(.regular.interactive(), in: .capsule)
        } else {
            self
                .background(ChromaticlyColor.cardWhite, in: Capsule())
                .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
        }
    }

    @ViewBuilder
    func chromaticlyGlassCircle() -> some View {
        if #available(iOS 26.0, *) {
            self
                .glassEffect(.regular.interactive(), in: .circle)
        } else {
            self
                .background(ChromaticlyColor.cardWhite, in: Circle())
                .overlay(Circle().strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
        }
    }
}

/// Wrapping flow layout for Socratic coaching chips and tags.
public struct ChromaticlyFlowLayout: Layout {
    public let spacing: CGFloat

    public init(spacing: CGFloat = 8) {
        self.spacing = spacing
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowX: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0
        var maxRowWidth: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if rowX > 0 && rowX + size.width > maxWidth {
                totalHeight += rowHeight + spacing
                maxRowWidth = max(maxRowWidth, rowX - spacing)
                rowX = 0
                rowHeight = 0
            }
            rowX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight += rowHeight
        maxRowWidth = max(maxRowWidth, max(0, rowX - spacing))
        return CGSize(width: min(maxWidth, maxRowWidth), height: totalHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), anchor: .topLeading, proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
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
                Canvas { context, canvasSize in
                    context.draw(
                        Text(SMuFLGlyph.accidentalSharp)
                            .font(BravuraFontLoader.font(size: 22))
                            .foregroundStyle(tint),
                        at: CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2),
                        anchor: .center
                    )
                }
                .frame(width: 32, height: 32)
            case .pitchAndTransposition:
                Canvas { context, canvasSize in
                    context.draw(
                        Text(SMuFLGlyph.cClef)
                            .font(BravuraFontLoader.font(size: 16))
                            .foregroundStyle(tint),
                        at: CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2),
                        anchor: .center
                    )
                }
                .frame(width: 32, height: 32)
            case .rhythm:
                Image(systemName: ChromaticlyIcon.labMeter)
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
        .frame(width: 32, height: 32)
        .clipped()
        .accessibilityHidden(true)
    }
}
