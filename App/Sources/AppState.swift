import Foundation
import MusicTheoryCore
import Observation
import StudyEngine

@MainActor
@Observable
public final class AppState {
    public var targetGrade: ExamGrade {
        didSet { UserDefaults.standard.set(targetGrade.rawValue, forKey: "chromaticly.targetGrade") }
    }
    public var hasCompletedOnboarding: Bool {
        didSet { UserDefaults.standard.set(hasCompletedOnboarding, forKey: "chromaticly.onboarded") }
    }
    public var examDate: Date? {
        didSet {
            if let examDate {
                UserDefaults.standard.set(examDate.timeIntervalSince1970, forKey: "chromaticly.examDate")
            } else {
                UserDefaults.standard.removeObject(forKey: "chromaticly.examDate")
            }
        }
    }
    public var terminology: TerminologyStandard {
        didSet { UserDefaults.standard.set(terminology.rawValue, forKey: "chromaticly.terminology") }
    }
    public var audiationLockEnabled: Bool {
        didSet { UserDefaults.standard.set(audiationLockEnabled, forKey: "chromaticly.audiationLock") }
    }
    public var weeklySessionsCompleted: Int {
        didSet { UserDefaults.standard.set(weeklySessionsCompleted, forKey: "chromaticly.weeklySessions") }
    }
    public let weeklySessionGoal: Int = 4

    public var cardStates: [StudyCardState]
    public var sessionHistory: [StudySessionRecord]
    public var mockResults: [MockExamResult]
    public var isGrade5Unlocked: Bool = false

    private let scheduler = StudyScheduler()

    public init() {
        let savedGrade = UserDefaults.standard.integer(forKey: "chromaticly.targetGrade")
        self.targetGrade = ExamGrade(rawValue: savedGrade) ?? .grade5
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "chromaticly.onboarded")
        let ts = UserDefaults.standard.double(forKey: "chromaticly.examDate")
        self.examDate = ts > 0 ? Date(timeIntervalSince1970: ts) : nil
        let termRaw = UserDefaults.standard.string(forKey: "chromaticly.terminology") ?? "uk"
        self.terminology = TerminologyStandard(rawValue: termRaw) ?? .uk
        self.audiationLockEnabled = UserDefaults.standard.bool(forKey: "chromaticly.audiationLock")
        self.weeklySessionsCompleted = UserDefaults.standard.integer(forKey: "chromaticly.weeklySessions")

        if let data = UserDefaults.standard.data(forKey: "chromaticly.cardStates"),
           let decoded = try? JSONDecoder().decode([StudyCardState].self, from: data) {
            self.cardStates = decoded
        } else {
            self.cardStates = []
        }

        if let data = UserDefaults.standard.data(forKey: "chromaticly.sessionHistory"),
           let decoded = try? JSONDecoder().decode([StudySessionRecord].self, from: data) {
            self.sessionHistory = decoded
        } else {
            self.sessionHistory = []
        }

        if let data = UserDefaults.standard.data(forKey: "chromaticly.mockResults"),
           let decoded = try? JSONDecoder().decode([MockExamResult].self, from: data) {
            self.mockResults = decoded
        } else {
            self.mockResults = []
        }
    }

    public var daysUntilExam: Int? {
        guard let examDate else { return nil }
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: Date()), to: cal.startOfDay(for: examDate)).day
        return days.map { max(0, $0) }
    }

    public var readiness: Grade5ReadinessSummary {
        StudyScheduler.computeReadiness(from: cardStates)
    }

    public func recordAnswer(question: ExerciseQuestion, wasCorrect: Bool, usedHint: Bool = false) {
        if let idx = cardStates.firstIndex(where: { $0.atomID == question.atomID }) {
            cardStates[idx] = scheduler.recordReview(
                state: cardStates[idx],
                wasCorrect: wasCorrect,
                usedHint: usedHint,
                daysUntilExam: daysUntilExam
            )
        } else {
            let initial = StudyCardState(
                id: question.atomID,
                section: question.section,
                atomID: question.atomID,
                confusableGroupID: question.confusableGroupID
            )
            let updated = scheduler.recordReview(
                state: initial,
                wasCorrect: wasCorrect,
                usedHint: usedHint,
                daysUntilExam: daysUntilExam
            )
            cardStates.append(updated)
        }
        persistCards()
    }

    public func completeSession() {
        weeklySessionsCompleted = min(weeklySessionGoal, weeklySessionsCompleted + 1)
    }

    @discardableResult
    public func recordSession(
        correctCount: Int,
        totalCount: Int,
        before: Grade5ReadinessSummary,
        after: Grade5ReadinessSummary
    ) -> StudySessionRecord {
        let deltas = after.sections.compactMap { item -> SectionDelta? in
            let prev = before.sections.first(where: { $0.section == item.section })?.projectedMarks ?? 0
            return SectionDelta(
                section: item.section,
                beforeMarks: prev,
                afterMarks: item.projectedMarks,
                maxMarks: item.maxMarks
            )
        }
        let record = StudySessionRecord(
            correctCount: correctCount,
            totalCount: totalCount,
            readinessBefore: before.projectedTotal,
            readinessAfter: after.projectedTotal,
            sectionDeltas: deltas
        )
        sessionHistory.append(record)
        if sessionHistory.count > 90 {
            sessionHistory.removeFirst(sessionHistory.count - 90)
        }
        completeSession()
        persistHistory()
        return record
    }

    public func recordMockResult(_ result: MockExamResult) {
        mockResults.append(result)
        if mockResults.count > 30 {
            mockResults.removeFirst(mockResults.count - 30)
        }
        if let data = try? JSONEncoder().encode(mockResults) {
            UserDefaults.standard.set(data, forKey: "chromaticly.mockResults")
        }
    }

    public var weeklyMarksDelta: Int {
        let cutoff = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return sessionHistory
            .filter { $0.completedAt >= cutoff }
            .reduce(0) { $0 + max(0, $1.readinessDelta) }
    }

    /// 0 = Monday ... 6 = Sunday for the current calendar week.
    public var currentWeekActiveDayIndices: Set<Int> {
        var cal = Calendar.current
        cal.firstWeekday = 2
        let now = Date()
        guard let weekStart = cal.dateInterval(of: .weekOfYear, for: now)?.start else { return [] }
        var active = Set<Int>()
        for record in sessionHistory where record.completedAt >= weekStart {
            let offset = cal.dateComponents([.day], from: weekStart, to: cal.startOfDay(for: record.completedAt)).day ?? -1
            if (0...6).contains(offset) {
                active.insert(offset)
            }
        }
        return active
    }

    /// 28 entries ordered oldest -> today for the calm 4-week consistency grid.
    public var last28DayActivity: [Bool] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let practicedDays = Set(sessionHistory.map { cal.startOfDay(for: $0.completedAt) })
        return (0..<28).reversed().map { daysAgo in
            guard let day = cal.date(byAdding: .day, value: -daysAgo, to: today) else { return false }
            return practicedDays.contains(day)
        }
    }

    public var practicedAtomCount: Int {
        cardStates.filter { $0.attempts > 0 }.count
    }

    public var totalConceptCount: Int {
        max(1, CurriculumStore.shared.totalGrade5Atoms)
    }

    public func sectionTopicCounts(for section: Grade5Section) -> (done: Int, total: Int) {
        let done = cardStates.filter { $0.section == section && $0.attempts > 0 }.count
        let total = max(1, min(8, CurriculumStore.shared.atomCount(for: section)))
        return (min(done, total), total)
    }

    public func lessonProgress(for lesson: Grade5Lesson) -> (done: Int, total: Int) {
        let atomSet = Set(lesson.atoms)
        let done = cardStates.filter { atomSet.contains($0.atomID) && $0.attempts > 0 }.count
        return (min(done, lesson.atoms.count), max(1, lesson.atoms.count))
    }

    public func sessionPreviewPills(for plan: [ReviewTarget]) -> [String] {
        var counts: [Grade5Section: Int] = [:]
        var order: [Grade5Section] = []
        for target in plan {
            if counts[target.section] == nil { order.append(target.section) }
            counts[target.section, default: 0] += 1
        }
        return order.prefix(3).map { section in
            let n = counts[section] ?? 0
            let short: String = switch section {
            case .keysAndScales: "Keys"
            case .pitchAndTransposition: "Pitch"
            case .rhythm: "Rhythm"
            case .intervals: "Intervals"
            case .chordsAndCadences: "Chords"
            case .termsAndSigns: "Terms"
            case .musicInContext: "Context"
            }
            return "\(n) \(short)"
        }
    }

    public func smartReviewSections(count: Int = 8) -> [Grade5Section] {
        StudyScheduler.nextSmartReviewQueue(from: cardStates, count: count)
    }

    public func smartReviewPlan(count: Int = 8) -> [ReviewTarget] {
        StudyScheduler.nextSmartReviewPlan(from: cardStates, count: count)
    }

    public func hasSeenAtom(_ atomID: String) -> Bool {
        cardStates.contains { $0.atomID == atomID && $0.attempts > 0 }
    }

    private func persistCards() {
        if let data = try? JSONEncoder().encode(cardStates) {
            UserDefaults.standard.set(data, forKey: "chromaticly.cardStates")
        }
    }

    private func persistHistory() {
        if let data = try? JSONEncoder().encode(sessionHistory) {
            UserDefaults.standard.set(data, forKey: "chromaticly.sessionHistory")
        }
    }
}
