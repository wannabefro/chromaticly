import Charts
import MusicTheoryCore
import StudyEngine
import SwiftUI

/// Calm progress overview and teacher/parent share sheet backed by Swift Charts.
public struct ProgressDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    public init() {}

    public var body: some View {
        let summary = appState.readiness
        let floorsMet = summary.sections.filter { $0.state == .floorMet }.count

        NavigationStack {
            ScrollView {
                VStack(spacing: ChromaticlySpacing.sectionGap) {
                    trajectoryCard(summary: summary)

                    HStack(spacing: 10) {
                        kpiTile("\(summary.projectedTotal) / 75", label: "Estimated score")
                        kpiTile("\(appState.practicedAtomCount) / \(appState.totalConceptCount)", label: "Concepts")
                        kpiTile("\(floorsMet) / 7", label: "Sections on track")
                    }

                    calmRhythmCard

                    ShareLink(item: shareSummary(summary: summary, floorsMet: floorsMet)) {
                        Label("Share with teacher", systemImage: ChromaticlyIcon.share)
                    }
                    .buttonStyle(ChromaticlySecondaryButtonStyle())
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationTitle("Progress")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func trajectoryCard(summary: Grade5ReadinessSummary) -> some View {
        let points = trajectoryPoints(current: summary.projectedTotal)
        return AlabasterCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Score over time")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Spacer()
                    Text("\(summary.projectedTotal) / 75")
                        .font(.caption.monospacedDigit().bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                }

                if points.count < 2 {
                    Text("Complete two sessions to chart your readiness over time.")
                        .font(.subheadline)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .frame(maxWidth: .infinity, minHeight: 84, alignment: .center)
                        .multilineTextAlignment(.center)
                } else {
                    Chart {
                        RuleMark(y: .value("Pass", 50))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.35))
                            .annotation(position: .top, alignment: .leading) {
                                Text("Pass 50").font(.system(size: 10)).foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                        RuleMark(y: .value("Merit", 60))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.35))
                        RuleMark(y: .value("Distinction", 65))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.35))

                        ForEach(Array(points.enumerated()), id: \.offset) { idx, score in
                            AreaMark(x: .value("Session", idx + 1), y: .value("Score", score))
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [ChromaticlyColor.cobaltAccent.opacity(0.20), ChromaticlyColor.cobaltAccent.opacity(0.01)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            LineMark(x: .value("Session", idx + 1), y: .value("Score", score))
                                .interpolationMethod(.catmullRom)
                                .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                    }
                    .chartYScale(domain: 0...75)
                    .chartXAxis(.hidden)
                    .chartYAxis(.hidden)
                    .frame(height: 170)
                }
            }
        }
    }

    private func kpiTile(_ value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.subheadline.monospacedDigit().bold())
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(label)
                .font(.caption2)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
    }

    private var calmRhythmCard: some View {
        let activity = appState.last28DayActivity
        let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 7)
        return AlabasterCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Last 4 weeks")
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)

                LazyVGrid(columns: cols, spacing: 10) {
                    ForEach(0..<activity.count, id: \.self) { idx in
                        Circle()
                            .fill(activity[idx] ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline)
                            .frame(width: 14, height: 14)
                    }
                }
                .padding(.vertical, 4)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Practised on \(activity.filter { $0 }.count) of the last \(activity.count) days")
            }
        }
    }

    private func trajectoryPoints(current: Int) -> [Int] {
        let hist = appState.sessionHistory.suffix(12).map(\.readinessAfter)
        if hist.isEmpty { return [] }
        return hist
    }

    private func shareSummary(summary: Grade5ReadinessSummary, floorsMet: Int) -> String {
        let lines = summary.sections.map { "- \($0.section.title): \($0.compactFractionText)" }.joined(separator: "\n")
        return """
        Chromaticly · \(appState.targetGrade.title) Readiness
        Estimated score: \(summary.projectedTotal) / 75 (\(summary.calmStageTitle))
        Sections on track: \(floorsMet) / 7 · Concepts: \(appState.practicedAtomCount) / \(appState.totalConceptCount)

        \(lines)
        """
    }
}
