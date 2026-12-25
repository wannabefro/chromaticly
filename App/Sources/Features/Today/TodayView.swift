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
    @State private var activeDrillSections: [Grade5Section]?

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
                get: { activeDrillSections != nil },
                set: { if !$0 { activeDrillSections = nil } }
            )) {
                if let sections = activeDrillSections {
                    ActiveDrillView(
                        title: "Smart review",
                        sections: sections
                    )
                }
            }
        }
    }

    private var headerRow: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Chromaticly")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                Text("Grade 5 Readiness")
                    .font(.title.bold())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
            }
            Spacer()
            if let days = appState.daysUntilExam {
                Text("Exam in \(days) days")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
            }
        }
    }

    private var readinessHeroCard: some View {
        let summary = appState.readiness
        return AlabasterCard {
            VStack(spacing: 16) {
                ReadinessArcGauge(
                    score: summary.projectedTotal,
                    total: summary.maxTotal
                )

                VStack(spacing: 4) {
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
                    .padding(.top, 4)
                }

                Button {
                    activeDrillSections = appState.smartReviewSections(count: 8)
                } label: {
                    HStack(spacing: 6) {
                        Text("Start 8-min smart review")
                        Image(systemName: "arrow.right")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 50)
                    .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var syllabusMasteryFloorsSection: some View {
        let summary = appState.readiness
        return VStack(alignment: .leading, spacing: 10) {
            Text("Syllabus mastery floors")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            AlabasterCard {
                VStack(spacing: 14) {
                    ForEach(summary.sections) { item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.section.title)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Spacer()
                                Text(item.fractionText)
                                    .font(.subheadline.monospacedDigit().weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                            }
                            GeometryReader { geo in
                                let fraction = CGFloat(item.projectedMarks) / CGFloat(max(1, item.maxMarks))
                                let barColor: Color = if item.section == .keysAndScales {
                                    ChromaticlyColor.cobaltAccent
                                } else if item.isBelowFloor {
                                    ChromaticlyColor.amberAttention
                                } else {
                                    ChromaticlyColor.sageMastery
                                }
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(ChromaticlyColor.hairline)
                                    Capsule()
                                        .fill(barColor)
                                        .frame(width: max(6, geo.size.width * fraction))
                                }
                            }
                            .frame(height: 6)
                        }
                    }
                }
            }
        }
    }

    private func bandSubtitle(for summary: Grade5ReadinessSummary) -> String {
        if summary.projectedTotal == 0 {
            return "Complete your first review to calibrate your /75 score"
        }
        if let next = summary.nextBandName, summary.marksToNextBand > 0 {
            let unit = summary.marksToNextBand == 1 ? "mark" : "marks"
            return "Projected \(summary.band.rawValue) — \(summary.marksToNextBand) \(unit) from \(next)"
        }
        return "Projected Distinction (65+ / 75)"
    }
}

private struct ReadinessArcGauge: View {
    let score: Int
    let total: Int

    var body: some View {
        let progress = min(1.0, max(0.0, Double(score) / Double(max(1, total))))
        ZStack {
            Circle()
                .trim(from: 0.0, to: 0.5)
                .stroke(ChromaticlyColor.hairline, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(180))

            Circle()
                .trim(from: 0.0, to: 0.5 * progress)
                .stroke(ChromaticlyColor.cobaltAccent, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(180))

            VStack(spacing: 2) {
                Text("\(score) / \(total)")
                    .font(.system(size: 34, weight: .bold, design: .default).monospacedDigit())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
            }
            .offset(y: 12)
        }
        .frame(width: 200, height: 115)
        .padding(.top, 8)
    }
}
