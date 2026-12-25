import AudioKitEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Screen 1: Grade 5 Readiness Dashboard (Design System Anchor)
/// Uses DuoAdaptiveSplitView so on unfolded iPhone Duo / regular width the Readiness Hero sits on
/// the left pane and the 7 Syllabus Mastery Floors sit cleanly on the right pane across the hinge.
public struct TodayView: View {
    @Environment(AppState.self) private var appState
    @State private var activeReviewPlan: [ReviewTarget]?
    @State private var sectionDrill: Grade5Section?

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    headerRow

                    DuoAdaptiveSplitView {
                        readinessHeroCard
                    } secondary: {
                        syllabusMasteryFloorsSection
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .fullScreenCover(isPresented: Binding(
                get: { activeReviewPlan != nil },
                set: { if !$0 { activeReviewPlan = nil } }
            )) {
                if let plan = activeReviewPlan {
                    ActiveDrillView(
                        title: "\(appState.targetGrade.title) Smart review",
                        plan: plan,
                        grade: appState.targetGrade
                    )
                }
            }
            .fullScreenCover(item: $sectionDrill) { section in
                ActiveDrillView(
                    title: "\(appState.targetGrade.title) · \(section.title)",
                    sections: Array(repeating: section, count: 6),
                    grade: appState.targetGrade,
                    seedOffset: UInt64(section.hashValue & 0xFFFF)
                )
            }
        }
    }

    private var headerRow: some View {
        HStack(alignment: .center, spacing: 10) {
            ClefMedallion(glyph: SMuFLGlyph.gClef, size: 40)
            VStack(alignment: .leading, spacing: 1) {
                Text("Chromaticly")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                Text("\(appState.targetGrade.title) Readiness")
                    .font(.title3.bold())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            Spacer(minLength: 4)
            Menu {
                ForEach(ExamGrade.allCases) { grade in
                    Button {
                        appState.targetGrade = grade
                    } label: {
                        if grade == appState.targetGrade {
                            Label(grade.title, systemImage: "checkmark")
                        } else {
                            Text(grade.title)
                        }
                    }
                }
            } label: {
                HStack(spacing: 3) {
                    Text(appState.targetGrade.shortLabel)
                        .font(.caption.weight(.bold))
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                }
                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
            }
            if let days = appState.daysUntilExam {
                Label("\(days)d", systemImage: "calendar")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
            }
        }
    }

    private var readinessHeroCard: some View {
        let summary = appState.readiness
        return AlabasterCard(showStaffWatermark: true) {
            VStack(spacing: 16) {
                ReadinessArcGauge(
                    score: summary.projectedTotal,
                    total: summary.maxTotal,
                    bandLabel: summary.projectedTotal == 0 ? "Ready to start" : summary.band.rawValue
                )

                VStack(spacing: 6) {
                    Text(bandSubtitle(for: summary))
                        .font(.subheadline)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 6) {
                        ForEach(0..<appState.weeklySessionGoal, id: \.self) { idx in
                            Circle()
                                .fill(idx < appState.weeklySessionsCompleted ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline)
                                .frame(width: 8, height: 8)
                        }
                        Text("\(appState.weeklySessionsCompleted) of \(appState.weeklySessionGoal) sessions this week")
                            .font(.caption)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                    }
                    .padding(.top, 2)
                }

                Button {
                    activeReviewPlan = appState.smartReviewPlan(count: 8)
                } label: {
                    HStack(spacing: 6) {
                        Text(summary.projectedTotal == 0 ? "Start 8-minute smart session" : "Continue smart review")
                        Image(systemName: "arrow.right")
                    }
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())
            }
        }
    }

    private var syllabusMasteryFloorsSection: some View {
        let summary = appState.readiness
        return VStack(alignment: .leading, spacing: 10) {
            Text("Exam breakdown (75 marks)")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(summary.sections.enumerated()), id: \.element.id) { idx, item in
                        if idx > 0 { Divider() }
                        let barColor: Color = item.isBelowFloor
                            ? ChromaticlyColor.amberAttention
                            : ChromaticlyColor.sageMastery
                        Button {
                            sectionDrill = item.section
                        } label: {
                            HStack(spacing: 12) {
                                SectionGlyphBadge(section: item.section, tint: barColor)

                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .firstTextBaseline) {
                                        Text(item.section.title)
                                            .font(.subheadline.weight(.medium))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Spacer(minLength: 8)
                                        Text(item.fractionText)
                                            .font(.subheadline.monospacedDigit().weight(.semibold))
                                            .foregroundStyle(item.isBelowFloor ? ChromaticlyColor.amberAttention : ChromaticlyColor.inkPrimary)
                                    }
                                    GeometryReader { geo in
                                        let fraction = CGFloat(item.projectedMarks) / CGFloat(max(1, item.maxMarks))
                                        let floorFraction = CGFloat(item.masteryFloor) / CGFloat(max(1, item.maxMarks))
                                        ZStack(alignment: .leading) {
                                            Capsule()
                                                .fill(ChromaticlyColor.hairline)
                                            Capsule()
                                                .fill(barColor)
                                                .frame(width: max(6, geo.size.width * fraction))
                                            Rectangle()
                                                .fill(ChromaticlyColor.inkSecondary.opacity(0.4))
                                                .frame(width: 1.5, height: 10)
                                                .offset(x: geo.size.width * floorFraction)
                                        }
                                    }
                                    .frame(height: 6)
                                }

                                Image(systemName: "chevron.right")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.7))
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func bandSubtitle(for summary: Grade5ReadinessSummary) -> String {
        if summary.projectedTotal == 0 {
            return "Answer a few questions to see your projected /75 exam score"
        }
        if let next = summary.nextBandName, summary.marksToNextBand > 0 {
            let unit = summary.marksToNextBand == 1 ? "mark" : "marks"
            return "On track for \(summary.band.rawValue): \(summary.marksToNextBand) \(unit) to \(next)"
        }
        return "On track for Distinction (65+ / 75)"
    }
}

private struct ReadinessArcGauge: View {
    let score: Int
    let total: Int
    let bandLabel: String

    private let thresholds: [(marks: Int, label: String)] = [
        (50, "50"),
        (60, "60"),
        (65, "65"),
    ]

    var body: some View {
        let safeTotal = Double(max(1, total))
        let progress = min(1.0, max(0.0, Double(score) / safeTotal))
        let radius: CGFloat = 92

        ZStack(alignment: .top) {
            ZStack {
                Circle()
                    .trim(from: 0.0, to: 0.5)
                    .stroke(ChromaticlyColor.hairline, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(180))

                Circle()
                    .trim(from: 0.0, to: 0.5 * progress)
                    .stroke(ChromaticlyColor.cobaltAccent, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(180))

                ForEach(thresholds, id: \.marks) { mark in
                    let angle = Angle.degrees(180.0 + (Double(mark.marks) / safeTotal) * 180.0)
                    let rad = angle.radians
                    let tickX = cos(rad) * radius
                    let tickY = sin(rad) * radius
                    let labelX = cos(rad) * (radius + 20)
                    let labelY = sin(rad) * (radius + 20)

                    Circle()
                        .fill(score >= mark.marks ? Color.white : ChromaticlyColor.inkSecondary.opacity(0.6))
                        .frame(width: 4, height: 4)
                        .offset(x: tickX, y: tickY)

                    Text(mark.label)
                        .font(.system(size: 10, weight: .semibold).monospacedDigit())
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .offset(x: labelX, y: labelY)
                }
            }
            .frame(width: radius * 2, height: radius * 2)
            .offset(y: 26)

            VStack(spacing: 4) {
                Text("\(score) / \(total)")
                    .font(.system(size: 34, weight: .bold, design: .default).monospacedDigit())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Text(bandLabel.uppercased())
                    .font(.caption2.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.12), in: Capsule())
            }
            .padding(.top, radius - 14)
        }
        .frame(width: 260, height: radius + 54, alignment: .top)
    }
}
