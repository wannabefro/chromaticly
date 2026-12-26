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
            .onAppear { consumePendingSmartReview() }
            .onChange(of: appState.pendingStartSmartReview) { _, _ in
                consumePendingSmartReview()
            }
        }
    }

    private func consumePendingSmartReview() {
        guard appState.pendingStartSmartReview else { return }
        appState.pendingStartSmartReview = false
        activeReviewPlan = appState.smartReviewPlan(count: 8)
    }

    private var headerRow: some View {
        HStack(spacing: 8) {
            ClefMedallion(glyph: SMuFLGlyph.gClef, size: 38)

            Menu {
                ForEach(ExamGrade.allCases) { grade in
                    Button {
                        appState.targetGrade = grade
                    } label: {
                        if grade == appState.targetGrade {
                            Label(LocalizedStringKey(grade.title), systemImage: "checkmark")
                        } else {
                            Text(LocalizedStringKey(grade.title))
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text(LocalizedStringKey(appState.targetGrade.title))
                        .font(.system(.title2, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: true, vertical: false)
                    GradeStaveMark(grade: appState.targetGrade, compact: true)
                    Image(systemName: ChromaticlyIcon.chevronDown)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }

            if let days = appState.daysUntilExam {
                Text(String(format: L("%d days left"), days))
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
                    .accessibilityLabel(String(format: L("%d days until exam"), days))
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
                    MetronomeReadinessDial(
                        score: summary.projectedTotal,
                        total: summary.maxTotal,
                        stageLabel: summary.calmStageTitle
                    )
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: ChromaticlyIcon.chevronRight)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.55))
                            .padding(.top, 2)
                    }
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
            }
        }
    }

    private var weeklyRhythmStrip: some View {
        let symbols = Calendar.current.veryShortWeekdaySymbols
        let mondayFirst = symbols.count == 7 ? [1, 2, 3, 4, 5, 6, 0].map { symbols[$0] } : ["M", "T", "W", "T", "F", "S", "S"]
        let activeDays = appState.currentWeekActiveDayIndices
        return HStack(spacing: 14) {
            ForEach(0..<7, id: \.self) { idx in
                let isDone = activeDays.contains(idx)
                VStack(spacing: 5) {
                    Text(mondayFirst[idx])
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isDone ? ChromaticlyColor.inkPrimary : ChromaticlyColor.inkSecondary)
                    Circle()
                        .fill(isDone ? ChromaticlyColor.cobaltAccent : Color.clear)
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    isDone ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.inkSecondary.opacity(0.35),
                                    lineWidth: 1.4
                                )
                        )
                        .frame(width: 10, height: 10)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(activeDays.count) of 7 days practised this week")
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
                        Text(LocalizedStringKey(item.section.title))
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
                            Text(item.compactFractionText)
                                .font(.caption.monospacedDigit().weight(.medium))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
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
            return L("8 mins a day to exam readiness")
        }
        if let next = summary.nextBandName, summary.marksToNextBand > 0 {
            return String(format: L("%d marks to %@"), summary.marksToNextBand, L(next))
        }
        return L("Distinction ready")
    }
}
