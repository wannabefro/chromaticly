import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Cumulative Grades 1–5 Study Guides browser with grade selector pills and section filters.
public struct StudyGuidesView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedGrade: ExamGrade
    @State private var selectedSection: Grade5Section? = nil
    @State private var selectedLesson: Grade5Lesson?
    @State private var showPaywall = false

    public init(initialGrade: ExamGrade? = nil) {
        _selectedGrade = State(initialValue: initialGrade ?? .grade5)
    }

    private var availableGrades: [ExamGrade] {
        CurriculumStore.shared.availableGrades(upTo: appState.targetGrade)
    }

    private var lessonsForGrade: [Grade5Lesson] {
        CurriculumStore.shared.lessons(for: selectedGrade)
    }

    private var presentSections: [Grade5Section] {
        let ids = Set(lessonsForGrade.map(\.section))
        return Grade5Section.allCases.filter { ids.contains($0) }
    }

    private var filteredSections: [Grade5Section] {
        if let selectedSection, presentSections.contains(selectedSection) {
            return [selectedSection]
        }
        return presentSections
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(availableGrades.count > 1
                         ? String(format: L("Grades 1–%d · Cumulative syllabus"), appState.targetGrade.rawValue)
                         : L("Grade 1 syllabus"))
                        .font(.subheadline)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }

                gradeSelectorRow

                sectionFilterRow

                ForEach(filteredSections) { section in
                    let sectionLessons = lessonsForGrade.filter { $0.section == section }
                    if !sectionLessons.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(LocalizedStringKey(section.title))
                                .font(.headline)
                                .foregroundStyle(ChromaticlyColor.inkPrimary)

                            AlabasterCard {
                                VStack(spacing: 12) {
                                    ForEach(Array(sectionLessons.enumerated()), id: \.element.id) { localIdx, lesson in
                                        if localIdx > 0 { Divider() }
                                        let gradeIndex = lessonsForGrade.firstIndex(where: { $0.id == lesson.id }) ?? localIdx
                                        guideRow(lesson: lesson, gradeIndex: gradeIndex)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Guides")
        .navigationBarTitleDisplayMode(.large)
        .sheet(item: $selectedLesson) { lesson in
            MicroLessonView(lesson: lesson)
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
        .onAppear {
            if !availableGrades.contains(selectedGrade) {
                selectedGrade = appState.targetGrade
            }
        }
    }

    private var gradeSelectorRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(availableGrades) { grade in
                    let active = selectedGrade == grade
                    let count = CurriculumStore.shared.lessons(for: grade).count
                    let subtitle = grade == appState.targetGrade
                        ? String(format: L("%d guides"), count)
                        : L("Foundation")
                    Button {
                        withAnimation(.snappy) {
                            selectedGrade = grade
                            selectedSection = nil
                        }
                    } label: {
                        HStack(spacing: 8) {
                            GradeStaveMark(grade: grade, isSelected: active, compact: true)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(grade.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(active ? .white : ChromaticlyColor.inkPrimary)
                                Text(subtitle)
                                    .font(.caption2)
                                    .foregroundStyle(active ? .white.opacity(0.85) : ChromaticlyColor.inkSecondary)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .frame(minHeight: 50)
                        .background(
                            active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite,
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var sectionFilterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(title: "All", isActive: selectedSection == nil) {
                    withAnimation(.snappy) { selectedSection = nil }
                }
                ForEach(presentSections) { section in
                    filterChip(title: section.title, isActive: selectedSection == section) {
                        withAnimation(.snappy) { selectedSection = section }
                    }
                }
            }
        }
    }

    private func filterChip(title: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(LocalizedStringKey(title))
                .font(.caption.weight(.semibold))
                .foregroundStyle(isActive ? .white : ChromaticlyColor.inkSecondary)
                .padding(.horizontal, 14)
                .frame(minHeight: 36)
                .background(isActive ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: isActive ? 0 : 1))
        }
        .buttonStyle(.plain)
    }

    private func guideRow(lesson: Grade5Lesson, gradeIndex: Int) -> some View {
        let prog = appState.lessonProgress(for: lesson)
        let isDone = prog.done >= prog.total
        let canOpen = EntitlementPolicy.canAccessGuide(at: gradeIndex, isUnlocked: appState.isGrade5Unlocked)
        let tint = ChromaticlyColor.sectionAccent(for: lesson.section)
        let displayTitle = appState.terminology.localize(lesson.title)

        return Button {
            if canOpen {
                selectedLesson = lesson
            } else {
                showPaywall = true
            }
        } label: {
            HStack(spacing: 12) {
                SectionGlyphBadge(section: lesson.section, tint: tint)
                    .frame(width: 36, height: 36)
                    .background(ChromaticlyColor.alabasterCanvas, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text(displayTitle)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    GradeBadgePill(grade: lesson.grade)
                }
                Spacer()
                if !canOpen {
                    Image(systemName: "lock.fill")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.7))
                } else if isDone {
                    Image(systemName: ChromaticlyIcon.masteryCheck)
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                } else if prog.done > 0 {
                    Text("\(prog.done)/\(prog.total)")
                        .font(.caption2.monospacedDigit().bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(ChromaticlyColor.cobaltAccent, in: Capsule())
                } else {
                    Image(systemName: ChromaticlyIcon.chevronRight)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.5))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
