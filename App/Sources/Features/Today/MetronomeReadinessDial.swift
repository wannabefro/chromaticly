import SwiftUI

/// Precision conservatory metronome & chromatic tuner dial for exam readiness (0–75 marks).
struct MetronomeReadinessDial: View {
    let score: Int
    let total: Int
    let stageLabel: String

    @Environment(\.colorScheme) private var colorScheme
    @State private var animatedScore: Double = 0

    private let dialWidth: CGFloat = 296
    private let dialHeight: CGFloat = 152
    private let pivotY: CGFloat = 138
    private let passMark = 50
    private let meritMark = 60
    private let distinctionMark = 65

    private var safeTotal: Int { max(1, total) }
    private var clampedScore: Int { min(safeTotal, max(0, score)) }
    private var progress: Double { min(1.0, max(0.0, animatedScore / Double(safeTotal))) }

    private var badgeTint: Color {
        if clampedScore >= distinctionMark { return ChromaticlyColor.amberAttention }
        if clampedScore >= meritMark { return ChromaticlyColor.cobaltAccent }
        if clampedScore >= passMark { return ChromaticlyColor.sageMastery }
        return ChromaticlyColor.cobaltAccent
    }

    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .top) {
                dialCanvas
                needleAndPivot
            }
            .frame(width: dialWidth, height: dialHeight)

            VStack(spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text("\(clampedScore)")
                        .font(.system(size: 36, weight: .bold).monospacedDigit())
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Text("/ \(safeTotal)")
                        .font(.system(size: 21, weight: .medium).monospacedDigit())
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }

                Text(LocalizedStringKey(stageLabel))
                    .font(.caption2.weight(.bold))
                    .tracking(0.9)
                    .foregroundStyle(badgeTint)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 3.5)
                    .background(badgeTint.opacity(colorScheme == .dark ? 0.16 : 0.11), in: Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            withAnimation(.spring(duration: 0.65, bounce: 0.14)) {
                animatedScore = Double(clampedScore)
            }
        }
        .onChange(of: clampedScore) { _, newValue in
            withAnimation(.spring(duration: 0.65, bounce: 0.14)) {
                animatedScore = Double(newValue)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Readiness \(clampedScore) out of \(safeTotal) marks, \(stageLabel)")
    }

    private var dialCanvas: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: pivotY)
            let isDark = colorScheme == .dark

            // 5 concentric etched staff-line arcs behind the scale.
            let staffColor = ChromaticlyColor.inkSecondary.opacity(isDark ? 0.14 : 0.10)
            for radius in stride(from: 56.0, through: 76.0, by: 5.0) {
                var arc = Path()
                arc.addArc(
                    center: center,
                    radius: radius,
                    startAngle: .degrees(180),
                    endAngle: .degrees(360),
                    clockwise: false
                )
                context.stroke(arc, with: .color(staffColor), lineWidth: 0.65)
            }

            // 76 calibrated ticks across the upper 180° arc.
            for mark in 0...safeTotal {
                let theta = .pi + (Double(mark) / Double(safeTotal)) * .pi
                let cosT = cos(theta)
                let sinT = sin(theta)
                let isMajor = mark % 5 == 0
                let isMilestone = mark == 0 || mark == passMark || mark == meritMark || mark == distinctionMark || mark == safeTotal

                let innerR: CGFloat = isMajor ? 82 : 86
                let outerR: CGFloat = isMajor ? 96 : 94
                let width: CGFloat = isMilestone ? 2.0 : (isMajor ? 1.6 : 1.0)

                let baseColor = zoneColor(for: mark)
                let opacity: Double
                if mark <= clampedScore {
                    opacity = 1.0
                } else if mark >= passMark {
                    opacity = isDark ? 0.34 : 0.30
                } else {
                    opacity = isDark ? 0.22 : 0.18
                }

                var tick = Path()
                tick.move(to: CGPoint(x: center.x + cosT * innerR, y: center.y + sinT * innerR))
                tick.addLine(to: CGPoint(x: center.x + cosT * outerR, y: center.y + sinT * outerR))
                context.stroke(
                    tick,
                    with: .color(baseColor.opacity(opacity)),
                    style: StrokeStyle(lineWidth: width, lineCap: .round)
                )
            }

            // Diamond threshold markers at Pass (50), Merit (60), and Distinction (65).
            let milestones = [passMark, meritMark, distinctionMark]
            for mark in milestones where mark <= safeTotal {
                let theta = .pi + (Double(mark) / Double(safeTotal)) * .pi
                let pt = CGPoint(x: center.x + cos(theta) * 79.5, y: center.y + sin(theta) * 79.5)
                let color = zoneColor(for: mark)
                let half: CGFloat = 3.2
                var diamond = Path()
                diamond.move(to: CGPoint(x: pt.x, y: pt.y - half))
                diamond.addLine(to: CGPoint(x: pt.x + half, y: pt.y))
                diamond.addLine(to: CGPoint(x: pt.x, y: pt.y + half))
                diamond.addLine(to: CGPoint(x: pt.x - half, y: pt.y))
                diamond.closeSubpath()

                if clampedScore >= mark {
                    context.fill(diamond, with: .color(color))
                } else {
                    context.fill(diamond, with: .color(ChromaticlyColor.cardWhite))
                    context.stroke(diamond, with: .color(color.opacity(0.85)), lineWidth: 1.2)
                }
            }

            // Tabular tick numerals every 5 marks.
            for mark in stride(from: 0, through: safeTotal, by: 5) {
                let theta = .pi + (Double(mark) / Double(safeTotal)) * .pi
                let isMilestone = mark == passMark || mark == meritMark || mark == distinctionMark
                let pt = CGPoint(x: center.x + cos(theta) * 109.5, y: center.y + sin(theta) * 109.5)
                let text = Text("\(mark)")
                    .font(.system(size: 9.5, weight: isMilestone ? .semibold : .medium).monospacedDigit())
                    .foregroundStyle(isMilestone ? ChromaticlyColor.inkPrimary : ChromaticlyColor.inkSecondary)
                context.draw(context.resolve(text), at: pt, anchor: .center)
            }

            // Engraved serif-italic musical dynamic markings.
            let ppText = Text("pp")
                .font(.system(size: 11.5, weight: .semibold, design: .serif).italic())
                .foregroundStyle(clampedScore > 0 ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.inkSecondary)
            context.draw(context.resolve(ppText), at: CGPoint(x: center.x - 128, y: center.y), anchor: .center)

            let dynamics: [(mark: Int, label: String, radius: CGFloat)] = [
                (passMark, "mf", 125.5),
                (meritMark, "f", 124.5),
                (distinctionMark, "ff", 126.5),
            ]
            for dyn in dynamics where dyn.mark <= safeTotal {
                let theta = .pi + (Double(dyn.mark) / Double(safeTotal)) * .pi
                let pt = CGPoint(x: center.x + cos(theta) * dyn.radius, y: center.y + sin(theta) * dyn.radius)
                let color = clampedScore >= dyn.mark ? zoneColor(for: dyn.mark) : ChromaticlyColor.inkSecondary
                let text = Text(dyn.label)
                    .font(.system(size: 11.5, weight: .semibold, design: .serif).italic())
                    .foregroundStyle(color)
                context.draw(context.resolve(text), at: pt, anchor: .center)
            }
        }
        .frame(width: dialWidth, height: dialHeight)
    }

    private var needleAndPivot: some View {
        let isDark = colorScheme == .dark
        let rotation = Angle.degrees(-90.0 + progress * 180.0)
        let needleLength: CGFloat = 88
        let tailLength: CGFloat = 10

        return ZStack {
            // Tapered metronome pendulum needle pivoting at the exact arc center.
            MetronomeNeedleShape(tipLength: needleLength, tailLength: tailLength, baseHalfWidth: 2.3)
                .fill(
                    LinearGradient(
                        colors: isDark
                            ? [Color.white, Color(white: 0.72)]
                            : [ChromaticlyColor.inkPrimary, ChromaticlyColor.inkSecondary.opacity(0.9)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color.black.opacity(isDark ? 0.45 : 0.22), radius: 3, x: 0, y: 2)
                .frame(width: 8, height: (needleLength + tailLength) * 2)
                .rotationEffect(rotation)
                .position(x: dialWidth / 2, y: pivotY)

            // Jewel-like center pivot cap.
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: isDark
                                ? [Color(white: 0.85), Color(white: 0.42)]
                                : [Color(white: 0.96), Color(white: 0.60)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 11, height: 11)
                    .shadow(color: Color.black.opacity(0.28), radius: 2, x: 0, y: 1)

                Circle()
                    .fill(isDark ? Color(white: 0.20) : ChromaticlyColor.inkPrimary.opacity(0.85))
                    .frame(width: 5.5, height: 5.5)

                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 2, height: 2)
                    .offset(x: -1, y: -1)
            }
            .position(x: dialWidth / 2, y: pivotY)
        }
        .frame(width: dialWidth, height: dialHeight)
        .allowsHitTesting(false)
    }

    private func zoneColor(for mark: Int) -> Color {
        if mark >= distinctionMark { return ChromaticlyColor.amberAttention }
        if mark >= meritMark { return ChromaticlyColor.cobaltAccent }
        if mark >= passMark { return ChromaticlyColor.sageMastery }
        return ChromaticlyColor.cobaltAccent
    }
}

/// Symmetrical bounding box centered on the pivot `(midX, midY)` so `.rotationEffect` rotates cleanly around the pivot.
private struct MetronomeNeedleShape: Shape {
    let tipLength: CGFloat
    let tailLength: CGFloat
    let baseHalfWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        var path = Path()
        path.move(to: CGPoint(x: cx, y: cy - tipLength))
        path.addLine(to: CGPoint(x: cx + baseHalfWidth, y: cy))
        path.addLine(to: CGPoint(x: cx + 1.1, y: cy + tailLength))
        path.addLine(to: CGPoint(x: cx - 1.1, y: cy + tailLength))
        path.addLine(to: CGPoint(x: cx - baseHalfWidth, y: cy))
        path.closeSubpath()
        return path
    }
}
