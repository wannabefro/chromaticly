import MusicTheoryCore
import SwiftUI

/// Miniature 5-line musical stave where Grade 1 sits on Line 1 (bottom) up to Grade 5 on Line 5 (top).
public struct GradeStaveMark: View {
    public let grade: ExamGrade
    public var isSelected: Bool = false
    public var compact: Bool = false

    public init(grade: ExamGrade, isSelected: Bool = false, compact: Bool = false) {
        self.grade = grade
        self.isSelected = isSelected
        self.compact = compact
    }

    public var body: some View {
        Canvas { context, size in
            let topPad: CGFloat = compact ? 2.5 : 4.0
            let bottomPad: CGFloat = compact ? 2.5 : 4.0
            let leftX: CGFloat = compact ? 1.5 : 3.0
            let rightX: CGFloat = size.width - leftX
            let staffHeight = max(4, size.height - topPad - bottomPad)
            let lineSpacing = staffHeight / 4.0
            let bottomY = size.height - bottomPad
            let topY = bottomY - staffHeight

            let inactiveColor = isSelected
                ? Color.white.opacity(0.32)
                : ChromaticlyColor.inkSecondary.opacity(0.30)
            let activeColor = isSelected
                ? Color.white.opacity(0.95)
                : ChromaticlyColor.cobaltAccent.opacity(0.85)
            let noteColor = isSelected ? Color.white : ChromaticlyColor.cobaltAccent

            if !compact {
                for x in [leftX, rightX] {
                    var cap = Path()
                    cap.move(to: CGPoint(x: x, y: topY))
                    cap.addLine(to: CGPoint(x: x, y: bottomY))
                    context.stroke(cap, with: .color(inactiveColor), lineWidth: 0.9)
                }
            }

            for lineIndex in 1...5 {
                let y = bottomY - CGFloat(lineIndex - 1) * lineSpacing
                let isActive = lineIndex == grade.rawValue
                var line = Path()
                line.move(to: CGPoint(x: leftX, y: y))
                line.addLine(to: CGPoint(x: rightX, y: y))
                context.stroke(
                    line,
                    with: .color(isActive ? activeColor : inactiveColor),
                    lineWidth: isActive ? (compact ? 1.05 : 1.25) : (compact ? 0.65 : 0.85)
                )
            }

            let noteX = size.width * 0.52
            let activeY = bottomY - CGFloat(grade.rawValue - 1) * lineSpacing
            let rx = lineSpacing * (compact ? 0.78 : 0.72)
            let ry = lineSpacing * (compact ? 0.56 : 0.50)
            let angle = (compact ? -20.0 : -22.0) * .pi / 180.0
            let noteTransform = CGAffineTransform(translationX: noteX, y: activeY).rotated(by: angle)
            let notePath = Path(ellipseIn: CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2))
                .applying(noteTransform)
            context.fill(notePath, with: .color(noteColor))

            if !compact {
                let stemUp = grade.rawValue <= 3
                let stemX = stemUp ? noteX + rx * 0.84 : noteX - rx * 0.84
                let endY = stemUp
                    ? max(topPad - 1.5, activeY - lineSpacing * 2.0)
                    : min(size.height - bottomPad + 1.5, activeY + lineSpacing * 2.0)
                var stem = Path()
                stem.move(to: CGPoint(x: stemX, y: activeY))
                stem.addLine(to: CGPoint(x: stemX, y: endY))
                context.stroke(
                    stem,
                    with: .color(noteColor),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
                )
            }
        }
        .frame(width: compact ? 18 : 34, height: compact ? 14 : 24)
        .accessibilityHidden(true)
    }
}

/// Tactile vertical selector tile pairing the ascending 5-line stave emblem with a clear "Grade N" label.
public struct GradeSelectorTile: View {
    public let grade: ExamGrade
    public let isSelected: Bool
    public let action: () -> Void

    public init(grade: ExamGrade, isSelected: Bool, action: @escaping () -> Void) {
        self.grade = grade
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                GradeStaveMark(grade: grade, isSelected: isSelected)
                VStack(spacing: 0) {
                    Text("Grade")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isSelected ? Color.white.opacity(0.85) : ChromaticlyColor.inkSecondary)
                    Text("\(grade.rawValue)")
                        .font(.subheadline.monospacedDigit().bold())
                        .foregroundStyle(isSelected ? Color.white : ChromaticlyColor.inkPrimary)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: 74)
            .background(
                isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterMuted,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline,
                        lineWidth: isSelected ? 0 : 1
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(grade.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Compact pill combining the mini 5-line stave mark with clear "Grade N" copy (replacing "G1"–"G5").
public struct GradeBadgePill: View {
    public let grade: ExamGrade

    public init(grade: ExamGrade) {
        self.grade = grade
    }

    public var body: some View {
        HStack(spacing: 5) {
            GradeStaveMark(grade: grade, compact: true)
            Text(grade.title)
                .font(.caption2.monospacedDigit().weight(.semibold))
                .foregroundStyle(ChromaticlyColor.inkSecondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(ChromaticlyColor.alabasterMuted, in: Capsule())
        .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: 0.75))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(grade.title)
    }
}
