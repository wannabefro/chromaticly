import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Screen 1: Calm, high-signal Readiness Dashboard ("Say More With Less").
public struct TodayView: View {
    @Environment(AppState.self) private var appState
    @State private var activeReviewPlan: [ReviewTarget]?
    @State private var sectionDrill: Grade5Section?
    @State private var showProgressSheet = false
    @State private var showSettings = false
    @State private var showPaywall = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    headerRow

                    DuoAdaptiveSplitView {
                        readinessHeroCard
                    } secondary: {
                        examBreakdownSection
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
                        title: "\(appState.targetGrade.title) Session",
                        plan: plan,
                        grade: appState.targetGrade
                    )
                }
            }
            .fullScreenCover(item: $sectionDrill) { section in
                ActiveDrillView(
                    title: section.title,
                    sections: Array(repeating: section, count: 6),
                    grade: appState.targetGrade,
                    seedOffset: UInt64.random(in: 1...999_999)
                )
            }
            .sheet(isPresented: $showProgressSheet) {
                ProgressDetailSheet()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showSettings) {
                SettingsSheetView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var headerRow: some View {
        HStack(spacing: 10) {
            ClefMedallion(glyph: SMuFLGlyph.gClef, size: 38)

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
                HStack(spacing: 4) {
                    Text(appState.targetGrade.title)
                        .font(.system(.title2, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Image(systemName: ChromaticlyIcon.chevronDown)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }

            if let days = appState.daysUntilExam {
                Text("\(days)d")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
            }

            Spacer()

            Button {
                showSettings = true
            } label: {
                Image(systemName: ChromaticlyIcon.settings)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .frame(width: 44, height: 44)
                    .chromaticlyGlassCircle()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
    }

    private var readinessHeroCard: some View {
        let summary = appState.readiness
        let previewPlan = appState.smartReviewPlan(count: 8)
        let pills = appState.sessionPreviewPills(for: previewPlan)
        let delta = appState.weeklyMarksDelta

        return AlabasterCard {
            VStack(spacing: 14) {
                Button {
                    showProgressSheet = true
                } label: {
                    ReadinessArcGauge(
                        score: summary.projectedTotal,
                        total: summary.maxTotal,
                        stageLabel: summary.calmStageTitle
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open progress details")

                HStack(spacing: 8) {
                    Text(targetLine(for: summary))
                        .font(.subheadline)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    if delta > 0 {
                        Text("+\(delta) this week")
                            .font(.caption2.monospacedDigit().bold())
                            .foregroundStyle(ChromaticlyColor.sageMastery)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(ChromaticlyColor.sageMastery.opacity(0.13), in: Capsule())
                    }
                }

                weeklyRhythmStrip

                if !pills.isEmpty {
                    Text(pills.joined(separator: "  ·  "))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .padding(.top, 2)
                }

                let canStartSession = EntitlementPolicy.canAccessTodaySession(
                    sessionsCompletedToday: appState.sessionsCompletedTodayCount,
                    isUnlocked: appState.isGrade5Unlocked
                )

                Button {
                    if canStartSession {
                        activeReviewPlan = previewPlan
                    } else {
                        showPaywall = true
                    }
                } label: {
                    HStack(spacing: 6) {
                        if !canStartSession {
                            Image(systemName: "lock.fill")
                        }
                        Text(canStartSession
                             ? (summary.projectedTotal == 0 ? "Start 8-question session" : "Start smart session")
                             : "Unlock unlimited practice")
                        if canStartSession {
                            Image(systemName: ChromaticlyIcon.arrowRight)
                        }
                    }
                }
                .buttonStyle(ChromaticlyPrimaryButtonStyle())

                if !canStartSession {
                    Text("1 free daily session used · Unlock Grades 1–5 Pass for unlimited practice")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .multilineTextAlignment(.center)
                }

                Button {
                    showProgressSheet = true
                } label: {
                    Text("View progress")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var weeklyRhythmStrip: some View {
        let letters = ["M", "T", "W", "T", "F", "S", "S"]
        let activeDays = appState.currentWeekActiveDayIndices
        return HStack(spacing: 8) {
            ForEach(0..<7, id: \.self) { idx in
                let isDone = activeDays.contains(idx)
                Text(letters[idx])
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(isDone ? .white : ChromaticlyColor.inkSecondary)
                    .frame(width: 26, height: 26)
                    .background(isDone ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterMuted, in: Circle())
            }
        }
        .padding(.vertical, 2)
    }

    private var examBreakdownSection: some View {
        let summary = appState.readiness
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Syllabus")
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                Text("75 marks")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
            }

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(summary.sections.enumerated()), id: \.element.id) { idx, item in
                        if idx > 0 { Divider() }
                        sectionRow(item)
                    }
                }
            }
        }
    }

    private func sectionRow(_ item: SectionReadiness) -> some View {
        let canDrill = EntitlementPolicy.canAccessSectionDrill(isUnlocked: appState.isGrade5Unlocked)
        let tint: Color = switch item.state {
        case .floorMet: ChromaticlyColor.sageMastery
        case .building: ChromaticlyColor.amberAttention
        case .notStarted: ChromaticlyColor.inkSecondary.opacity(0.65)
        }

        return Button {
            if canDrill {
                sectionDrill = item.section
            } else {
                showPaywall = true
            }
        } label: {
            HStack(spacing: 12) {
                SectionGlyphBadge(section: item.section, tint: tint)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.section.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Spacer(minLength: 8)
                        switch item.state {
                        case .floorMet:
                            HStack(spacing: 4) {
                                Text(item.compactFractionText)
                                    .font(.caption.monospacedDigit().weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Image(systemName: ChromaticlyIcon.masteryCheck)
                                    .font(.caption)
                                    .foregroundStyle(ChromaticlyColor.sageMastery)
                            }
                        case .building:
                            Text(item.compactFractionText)
                                .font(.caption.monospacedDigit().weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.amberAttention)
                        case .notStarted:
                            Text(canDrill ? "Start" : "Pass")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(ChromaticlyColor.alabasterMuted, in: Capsule())
                        }
                    }

                    GeometryReader { geo in
                        let fraction = CGFloat(item.projectedMarks) / CGFloat(max(1, item.maxMarks))
                        let floorFraction = CGFloat(item.masteryFloor) / CGFloat(max(1, item.maxMarks))
                        ZStack(alignment: .leading) {
                            Capsule().fill(ChromaticlyColor.hairline)
                            if item.state != .notStarted && item.projectedMarks > 0 {
                                Capsule()
                                    .fill(tint)
                                    .frame(width: max(6, geo.size.width * fraction))
                            }
                            if item.state == .building {
                                Rectangle()
                                    .fill(ChromaticlyColor.inkSecondary.opacity(0.45))
                                    .frame(width: 1.5, height: 10)
                                    .offset(x: geo.size.width * floorFraction)
                            }
                        }
                    }
                    .frame(height: 5)
                }

                Image(systemName: canDrill ? ChromaticlyIcon.chevronRight : "lock.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(canDrill ? 0.5 : 0.7))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func targetLine(for summary: Grade5ReadinessSummary) -> String {
        if summary.projectedTotal == 0 {
            return "8 mins a day to exam readiness"
        }
        if let next = summary.nextBandName, summary.marksToNextBand > 0 {
            return "\(summary.marksToNextBand) to \(next)"
        }
        return "Distinction ready"
    }
}

private struct ReadinessArcGauge: View {
    let score: Int
    let total: Int
    let stageLabel: String

    private let thresholds: [(marks: Int, label: String)] = [
        (50, "50"),
        (60, "60"),
        (65, "65"),
    ]

    var body: some View {
        let safeTotal = Double(max(1, total))
        let progress = min(1.0, max(0.0, Double(score) / safeTotal))
        let radius: CGFloat = 90

        ZStack(alignment: .top) {
            ZStack {
                Circle()
                    .trim(from: 0.0, to: 0.5)
                    .stroke(ChromaticlyColor.hairline, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(180))

                if progress > 0 {
                    Circle()
                        .trim(from: 0.0, to: 0.5 * progress)
                        .stroke(ChromaticlyColor.cobaltAccent, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(180))
                }

                ForEach(thresholds, id: \.marks) { mark in
                    let angle = Angle.degrees(180.0 + (Double(mark.marks) / safeTotal) * 180.0)
                    let rad = angle.radians
                    Circle()
                        .fill(score >= mark.marks ? Color.white : ChromaticlyColor.inkSecondary.opacity(0.55))
                        .frame(width: 4, height: 4)
                        .offset(x: cos(rad) * radius, y: sin(rad) * radius)

                    Text(mark.label)
                        .font(.system(size: 10, weight: .semibold).monospacedDigit())
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .offset(x: cos(rad) * (radius + 20), y: sin(rad) * (radius + 20))
                }
            }
            .frame(width: radius * 2, height: radius * 2)
            .offset(y: 24)

            VStack(spacing: 4) {
                Text("\(score) / \(total)")
                    .font(.system(size: 34, weight: .bold).monospacedDigit())
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Text(stageLabel.uppercased())
                    .font(.caption2.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 3)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.11), in: Capsule())
            }
            .padding(.top, radius - 14)
        }
        .frame(width: 260, height: radius + 48, alignment: .top)
    }
}
