import MusicTheoryCore
import SwiftUI

/// Conservatory overview of the 7-section, 75-mark Grade 5 exam structure and threshold bands.
public struct ExamBlueprintCard: View {
    public struct SectionSpec: Identifiable {
        public let section: Grade5Section
        public let shortTitle: String
        public let marks: Int
        public var id: String { section.id }
    }

    public static let sections: [SectionSpec] = Grade5Section.dashboardOrder.map { section in
        let shortTitle: String = switch section {
        case .keysAndScales: "Keys"
        case .rhythm: "Rhythm"
        case .pitchAndTransposition: "Pitch"
        case .intervals: "Intervals"
        case .chordsAndCadences: "Chords"
        case .termsAndSigns: "Terms"
        case .musicInContext: "Context"
        }
        return SectionSpec(section: section, shortTitle: shortTitle, marks: section.maxMarks)
    }

    public let grade: ExamGrade
    public let latestScore: Int?

    public init(grade: ExamGrade = .grade5, latestScore: Int? = nil) {
        self.grade = grade
        self.latestScore = latestScore
    }

    private var totalMarks: Int {
        Self.sections.reduce(0) { $0 + $1.marks }
    }

    public var body: some View {
        AlabasterCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Exam blueprint")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Spacer()
                    Text("\(L(grade.rawValue <= 3 ? "90 mins" : "2 hrs")) · \(String(format: L("%d marks"), totalMarks))")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }

                proportionalBar
                legendGrid

                Divider()

                scoreBandRuler
            }
        }
    }

    private var proportionalBar: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 2
            let totalGap = spacing * CGFloat(max(0, Self.sections.count - 1))
            let usableWidth = max(1, geo.size.width - totalGap)

            HStack(spacing: spacing) {
                ForEach(Self.sections) { spec in
                    let width = usableWidth * CGFloat(spec.marks) / CGFloat(max(1, totalMarks))
                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                        .fill(ChromaticlyColor.sectionAccent(for: spec.section))
                        .frame(width: max(4, width), height: 10)
                }
            }
        }
        .frame(height: 10)
        .clipShape(Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("7 exam sections totalling \(totalMarks) marks")
    }

    private var legendGrid: some View {
        Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 8) {
            ForEach(Array(stride(from: 0, to: Self.sections.count, by: 2)), id: \.self) { rowStart in
                GridRow {
                    legendItem(Self.sections[rowStart])
                    if rowStart + 1 < Self.sections.count {
                        legendItem(Self.sections[rowStart + 1])
                    } else {
                        Color.clear
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func legendItem(_ spec: SectionSpec) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(ChromaticlyColor.sectionAccent(for: spec.section))
                .frame(width: 8, height: 8)
            Text(LocalizedStringKey(spec.shortTitle))
                .font(.caption.weight(.medium))
                .foregroundStyle(ChromaticlyColor.inkPrimary)
            Spacer(minLength: 4)
            Text("\(spec.marks)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(ChromaticlyColor.inkSecondary)
        }
    }

    private var scoreBandRuler: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Score band ruler")
                .font(.caption.weight(.semibold))
                .foregroundStyle(ChromaticlyColor.inkSecondary)

            GeometryReader { geo in
                let width = max(1, geo.size.width)
                let passX = width * (50.0 / 75.0)
                let meritX = width * (60.0 / 75.0)
                let distX = width * (65.0 / 75.0)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(ChromaticlyColor.hairline)
                        .frame(height: 6)
                        .position(x: width / 2, y: 12)

                    tickMark(at: passX, color: ChromaticlyColor.cobaltAccent)
                    tickMark(at: meritX, color: ChromaticlyColor.sageMastery)
                    tickMark(at: distX, color: ChromaticlyColor.amberAttention)

                    if let score = latestScore {
                        let clamped = max(0, min(75, score))
                        let markerX = width * (CGFloat(clamped) / 75.0)
                        Circle()
                            .fill(ChromaticlyColor.cobaltAccent)
                            .frame(width: 12, height: 12)
                            .overlay(Circle().strokeBorder(ChromaticlyColor.cardWhite, lineWidth: 2))
                            .position(x: markerX, y: 12)
                    }
                }
            }
            .frame(height: 24)

            HStack(spacing: 12) {
                bandLabel("50", "Pass", color: ChromaticlyColor.cobaltAccent)
                Spacer()
                bandLabel("60", "Merit", color: ChromaticlyColor.sageMastery)
                Spacer()
                bandLabel("65", "Distinction", color: ChromaticlyColor.amberAttention)
            }
        }
    }

    private func tickMark(at x: CGFloat, color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: 2, height: 18)
            .position(x: x, y: 12)
    }

    private func bandLabel(_ score: String, _ title: LocalizedStringKey, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(score)
                .font(.caption.monospacedDigit().bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption2)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
        }
    }
}
