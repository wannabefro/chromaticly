import SwiftUI

/// Authoritative design tokens matching the Chromaticly Visual Workflow.
public enum ChromaticlyColor {
    /// Warm Alabaster canvas (#F7F6F3)
    public static let alabasterCanvas = Color(red: 0.969, green: 0.965, blue: 0.953)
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
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        content
            .padding(ChromaticlySpacing.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: ChromaticlySpacing.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: ChromaticlySpacing.cardRadius, style: .continuous)
                    .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
            )
    }
}
