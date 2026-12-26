import Foundation
import MusicTheoryCore
import Observation
import StudyEngine

public struct ActiveMockDraft: Codable, Sendable, Identifiable {
    public var id: String { paper.id }
    public let paper: MockExamPaper
    public var index: Int
    public var answers: [String: Int]
    public var flaggedIDs: Set<String>
    public var remainingSeconds: Int
    public var savedAt: Date

    public init(
        paper: MockExamPaper,
        index: Int = 0,
        answers: [String: Int] = [:],
        flaggedIDs: Set<String> = [],
        remainingSeconds: Int,
        savedAt: Date = Date()
    ) {
        self.paper = paper
        self.index = index
        self.answers = answers
        self.flaggedIDs = flaggedIDs
        self.remainingSeconds = remainingSeconds
        self.savedAt = savedAt
    }
}

@MainActor
@Observable
public final class AppState {
    public static let startSmartReviewNotification = Notification.Name("chromaticly.startSmartReview")

    public var targetGrade: ExamGrade {
        didSet {
            UserDefaults.standard.set(targetGrade.rawValue, forKey: "chromaticly.targetGrade")
            syncNotifications()
        }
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
            syncNotifications()
        }
    }
    public var terminology: TerminologyStandard {
        didSet { UserDefaults.standard.set(terminology.rawValue, forKey: "chromaticly.terminology") }
    }
    public var audiationLockEnabled: Bool {
        didSet { UserDefaults.standard.set(audiationLockEnabled, forKey: "chromaticly.audiationLock") }
    }
    public var remindersEnabled: Bool {
        didSet {
            UserDefaults.standard.set(remindersEnabled, forKey: "chromaticly.remindersEnabled")
            syncNotifications()
        }
    }
    public var examMilestonesEnabled: Bool {
        didSet {
            UserDefaults.standard.set(examMilestonesEnabled, forKey: "chromaticly.examMilestonesEnabled")
            syncNotifications()
        }
    }
    public var reminderHour: Int {
        didSet {
            UserDefaults.standard.set(reminderHour, forKey: "chromaticly.reminderHour")
            syncNotifications()
        }
    }
    public var reminderMinute: Int {
        didSet {
            UserDefaults.standard.set(reminderMinute, forKey: "chromaticly.reminderMinute")
            syncNotifications()
        }
    }
    public var selectedTab: AppTab = .today
    public var pendingStartSmartReview: Bool = false
    public var activeMockDraft: ActiveMockDraft?
    public var weeklySessionsCompleted: Int {
        didSet {
            UserDefaults.standard.set(weeklySessionsCompleted, forKey: "chromaticly.weeklySessions")
        }
    }
    public let weeklySessionGoal: Int = 4

    public var cardStates: [StudyCardState]
    public var sessionHistory: [StudySessionRecord]
    public var mockResults: [MockExamResult]
    public var lastMockDate: Date? {
        didSet {
            if let lastMockDate {
                UserDefaults.standard.set(lastMockDate.timeIntervalSince1970, forKey: "chromaticly.lastMockDate")
            } else {
                UserDefaults.standard.removeObject(forKey: "chromaticly.lastMockDate")
            }
        }
    }
    public private(set) var isGrade5Unlocked: Bool = false

    private let scheduler = StudyScheduler()
    private var entitlementStreamTask: Task<Void, Never>?
    @ObservationIgnored
    private var iCloudObserver: (any NSObjectProtocol)?

    isolated deinit {
        if let iCloudObserver {
            NotificationCenter.default.removeObserver(iCloudObserver)
        }
    }

    public init() {
        let savedGrade = UserDefaults.standard.integer(forKey: "chromaticly.targetGrade")
        self.targetGrade = ExamGrade(rawValue: savedGrade) ?? .grade5
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: "chromaticly.onboarded")
        let ts = UserDefaults.standard.double(forKey: "chromaticly.examDate")
        self.examDate = ts > 0 ? Date(timeIntervalSince1970: ts) : nil
        let termRaw = UserDefaults.standard.string(forKey: "chromaticly.terminology") ?? "uk"
        self.terminology = TerminologyStandard(rawValue: termRaw) ?? .uk
        self.audiationLockEnabled = UserDefaults.standard.bool(forKey: "chromaticly.audiationLock")
        self.remindersEnabled = UserDefaults.standard.bool(forKey: "chromaticly.remindersEnabled")
        if UserDefaults.standard.object(forKey: "chromaticly.examMilestonesEnabled") != nil {
            self.examMilestonesEnabled = UserDefaults.standard.bool(forKey: "chromaticly.examMilestonesEnabled")
        } else {
            self.examMilestonesEnabled = true
        }
        if UserDefaults.standard.object(forKey: "chromaticly.reminderHour") != nil {
            self.reminderHour = UserDefaults.standard.integer(forKey: "chromaticly.reminderHour")
        } else {
            self.reminderHour = 18
        }
        self.reminderMinute = UserDefaults.standard.integer(forKey: "chromaticly.reminderMinute")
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
        let mockTS = UserDefaults.standard.double(forKey: "chromaticly.lastMockDate")
        self.lastMockDate = mockTS > 0 ? Date(timeIntervalSince1970: mockTS) : nil

        if let data = UserDefaults.standard.data(forKey: "chromaticly.activeMockDraft"),
           let draft = try? JSONDecoder().decode(ActiveMockDraft.self, from: data) {
            self.activeMockDraft = draft
        } else {
            self.activeMockDraft = nil
        }

        NSUbiquitousKeyValueStore.default.synchronize()
        mergeFromICloud()
        iCloudObserver = NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: NSUbiquitousKeyValueStore.default,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.mergeFromICloud()
            }
        }
    }

    public func saveMockDraft(_ draft: ActiveMockDraft) {
        activeMockDraft = draft
        if let data = try? JSONEncoder().encode(draft) {
            UserDefaults.standard.set(data, forKey: "chromaticly.activeMockDraft")
        }
    }

    public func clearMockDraft() {
        activeMockDraft = nil
        UserDefaults.standard.removeObject(forKey: "chromaticly.activeMockDraft")
    }

    public var daysUntilExam: Int? {
        guard let examDate else { return nil }
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: Date()), to: cal.startOfDay(for: examDate)).day
        return days.map { max(0, $0) }
    }

    public var practicedToday: Bool {
        let cal = Calendar.current
        if sessionHistory.contains(where: { cal.isDateInToday($0.completedAt) }) { return true }
        if let lastMockDate, cal.isDateInToday(lastMockDate) { return true }
        return false
    }

    public var sessionsCompletedTodayCount: Int {
        let cal = Calendar.current
        return sessionHistory.filter { $0.countsTowardDailyLimit && cal.isDateInToday($0.completedAt) }.count
    }

    public var completedMiniMockCount: Int {
        mockResults.filter { $0.totalMarks < 75 }.count
    }

    public func refreshEntitlement() async {
        if let active = await RevenueCatService.fetchEntitlementActive() {
            isGrade5Unlocked = active
        }
    }

    func applyVerifiedEntitlement(_ active: Bool) {
        isGrade5Unlocked = active
    }

    public func startEntitlementListener() {
        guard entitlementStreamTask == nil else { return }
        entitlementStreamTask = RevenueCatService.observeEntitlementUpdates { [weak self] active in
            self?.isGrade5Unlocked = active
        }
    }

    private var targetGradeCards: [StudyCardState] {
        cardStates.filter { matchesTargetGrade(atomID: $0.atomID) }
    }

    public var dueCardCount: Int {
        let now = Date()
        return targetGradeCards.filter { $0.card.due <= now }.count
    }

    public var reminderTime: Date {
        get {
            Calendar.current.date(bySettingHour: reminderHour, minute: reminderMinute, second: 0, of: Date()) ?? Date()
        }
        set {
            let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            reminderHour = comps.hour ?? 18
            reminderMinute = comps.minute ?? 0
        }
    }

    public func syncNotifications() {
        Task { @MainActor in
            await StudyNotificationManager.shared.syncSchedule(for: self)
        }
    }

    public var readiness: Grade5ReadinessSummary {
        StudyScheduler.computeReadiness(from: targetGradeCards)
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
        after: Grade5ReadinessSummary,
        countsTowardDailyLimit: Bool = true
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
            sectionDeltas: deltas,
            countsTowardDailyLimit: countsTowardDailyLimit
        )
        sessionHistory.append(record)
        if sessionHistory.count > 90 {
            sessionHistory.removeFirst(sessionHistory.count - 90)
        }
        if countsTowardDailyLimit {
            completeSession()
        }
        persistHistory()
        syncNotifications()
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
        lastMockDate = Date()
        syncNotifications()
        syncToICloud()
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

    private func matchesTargetGrade(atomID: String) -> Bool {
        let isLowerGrade = atomID.hasPrefix("g1:") || atomID.hasPrefix("g2:") || atomID.hasPrefix("g3:") || atomID.hasPrefix("g4:")
        return targetGrade == .grade5 ? !isLowerGrade : atomID.hasPrefix("g\(targetGrade.rawValue):")
    }

    public var practicedAtomCount: Int {
        cardStates.filter { matchesTargetGrade(atomID: $0.atomID) && $0.attempts > 0 }.count
    }

    public var totalConceptCount: Int {
        max(1, CurriculumStore.shared.totalAtoms(for: targetGrade))
    }

    public func sectionTopicCounts(for section: Grade5Section) -> (done: Int, total: Int) {
        let done = cardStates.filter { $0.section == section && matchesTargetGrade(atomID: $0.atomID) && $0.attempts > 0 }.count
        let total = max(1, min(8, CurriculumStore.shared.atomCount(for: section, grade: targetGrade)))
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
        let top = Array(order.prefix(3))
        var pills = top.map { section in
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
            return "\(n) \(L(short))"
        }
        let shownSum = top.reduce(0) { $0 + (counts[$1] ?? 0) }
        if plan.count > shownSum {
            pills.append(String(format: L("+%d more"), plan.count - shownSum))
        }
        return pills
    }

    public func smartReviewSections(count: Int = 8) -> [Grade5Section] {
        StudyScheduler.nextSmartReviewQueue(from: targetGradeCards, count: count)
    }

    public func smartReviewPlan(count: Int = 8) -> [ReviewTarget] {
        StudyScheduler.nextSmartReviewPlan(from: targetGradeCards, count: count)
    }

    public func hasSeenAtom(_ atomID: String) -> Bool {
        cardStates.contains { $0.atomID == atomID && $0.attempts > 0 }
    }

    private func persistCards() {
        if let data = try? JSONEncoder().encode(cardStates) {
            UserDefaults.standard.set(data, forKey: "chromaticly.cardStates")
        }
        syncToICloud()
    }

    private func persistHistory() {
        if let data = try? JSONEncoder().encode(sessionHistory) {
            UserDefaults.standard.set(data, forKey: "chromaticly.sessionHistory")
        }
        syncToICloud()
    }

    private func syncToICloud() {
        let store = NSUbiquitousKeyValueStore.default
        let perKeyCap = 250_000
        let encoder = JSONEncoder()

        if let data = try? encoder.encode(cardStates), data.count < perKeyCap {
            store.set(data, forKey: "chromaticly.cardStates")
        }

        var historyToSync = sessionHistory
        while !historyToSync.isEmpty {
            if let data = try? encoder.encode(historyToSync), data.count < perKeyCap {
                store.set(data, forKey: "chromaticly.sessionHistory")
                break
            }
            historyToSync.removeFirst()
        }

        var slimMocks = mockResults.map {
            MockExamResult(
                id: $0.id,
                paperID: $0.paperID,
                totalScore: $0.totalScore,
                totalMarks: $0.totalMarks,
                band: $0.band,
                sectionScores: $0.sectionScores,
                missedQuestions: [],
                completedAt: $0.completedAt
            )
        }
        while !slimMocks.isEmpty {
            if let data = try? encoder.encode(slimMocks), data.count < perKeyCap {
                store.set(data, forKey: "chromaticly.mockResults")
                break
            }
            slimMocks.removeFirst()
        }

        store.synchronize()
    }

    private func mergeFromICloud() {
        let store = NSUbiquitousKeyValueStore.default
        if let data = store.data(forKey: "chromaticly.cardStates"),
           let remote = try? JSONDecoder().decode([StudyCardState].self, from: data) {
            var merged = Dictionary(uniqueKeysWithValues: cardStates.map { ($0.atomID, $0) })
            var changed = false
            for card in remote {
                if let local = merged[card.atomID] {
                    let remoteNewerOnTie = card.attempts == local.attempts
                        && (card.card.lastReview ?? .distantPast) > (local.card.lastReview ?? .distantPast)
                    if card.attempts > local.attempts || remoteNewerOnTie {
                        merged[card.atomID] = card
                        changed = true
                    }
                } else {
                    merged[card.atomID] = card
                    changed = true
                }
            }
            if changed {
                cardStates = Array(merged.values)
                if let encoded = try? JSONEncoder().encode(cardStates) {
                    UserDefaults.standard.set(encoded, forKey: "chromaticly.cardStates")
                }
            }
        }
        if let data = store.data(forKey: "chromaticly.sessionHistory"),
           let remote = try? JSONDecoder().decode([StudySessionRecord].self, from: data) {
            let localIDs = Set(sessionHistory.map(\.id))
            let newRecords = remote.filter { !localIDs.contains($0.id) }
            if !newRecords.isEmpty {
                sessionHistory = (sessionHistory + newRecords).sorted { $0.completedAt < $1.completedAt }
                if sessionHistory.count > 90 { sessionHistory.removeFirst(sessionHistory.count - 90) }
                if let encoded = try? JSONEncoder().encode(sessionHistory) {
                    UserDefaults.standard.set(encoded, forKey: "chromaticly.sessionHistory")
                }
            }
        }
        if let data = store.data(forKey: "chromaticly.mockResults"),
           let remote = try? JSONDecoder().decode([MockExamResult].self, from: data) {
            let localIDs = Set(mockResults.map(\.id))
            let localPaperIDs = Set(mockResults.map(\.paperID))
            let newMocks = remote.filter { !localIDs.contains($0.id) && !localPaperIDs.contains($0.paperID) }
            if !newMocks.isEmpty {
                mockResults = (mockResults + newMocks).sorted { $0.completedAt < $1.completedAt }
                if mockResults.count > 30 { mockResults.removeFirst(mockResults.count - 30) }
                if let encoded = try? JSONEncoder().encode(mockResults) {
                    UserDefaults.standard.set(encoded, forKey: "chromaticly.mockResults")
                }
            }
        }
    }

    #if DEBUG
    /// Populates realistic in-memory progress for `#if DEBUG` App Store screenshot captures only.
    /// Never persists to iCloud KVS or runs in Release builds.
    func applyStoreScreenshotFixture(terminology: TerminologyStandard = .uk) {
        self.targetGrade = .grade5
        self.hasCompletedOnboarding = true
        self.isGrade5Unlocked = true
        self.terminology = terminology
        self.audiationLockEnabled = false
        self.remindersEnabled = false
        self.examDate = Calendar.current.date(byAdding: .day, value: 21, to: Date())
        self.weeklySessionsCompleted = 3
        self.activeMockDraft = nil

        let sectionSpecs: [(Grade5Section, Int, Int, Int)] = [
            (.rhythm, 8, 5, 5),
            (.pitchAndTransposition, 8, 5, 4),
            (.keysAndScales, 8, 5, 5),
            (.intervals, 8, 5, 4),
            (.chordsAndCadences, 8, 5, 3),
            (.termsAndSigns, 8, 5, 4),
            (.musicInContext, 8, 5, 4),
        ]

        let now = Date()
        var seededCards: [StudyCardState] = []
        for (section, count, attempts, correct) in sectionSpecs {
            for i in 0..<count {
                let atomID = "\(section.rawValue):fixture:\(i)"
                var state = StudyCardState(
                    id: atomID,
                    section: section,
                    atomID: atomID,
                    attempts: attempts,
                    correctCount: i == 0 && section == .chordsAndCadences ? max(1, correct - 1) : correct
                )
                state.card.reps = 3
                state.card.due = i == 0
                    ? now.addingTimeInterval(-3600)
                    : now.addingTimeInterval(Double(i + 1) * 86_400)
                seededCards.append(state)
            }
        }
        self.cardStates = seededCards
        self.mockResults = [
            MockExamResult(
                paperID: "fixture-mock-1",
                totalScore: 51,
                totalMarks: 75,
                band: .pass,
                sectionScores: [.rhythm: 8, .pitchAndTransposition: 7, .keysAndScales: 11, .intervals: 6, .chordsAndCadences: 5, .termsAndSigns: 7, .musicInContext: 7],
                missedQuestions: [],
                completedAt: now.addingTimeInterval(-14 * 86_400)
            ),
            MockExamResult(
                paperID: "fixture-mock-2",
                totalScore: 58,
                totalMarks: 75,
                band: .pass,
                sectionScores: [.rhythm: 9, .pitchAndTransposition: 8, .keysAndScales: 12, .intervals: 7, .chordsAndCadences: 6, .termsAndSigns: 8, .musicInContext: 8],
                missedQuestions: [],
                completedAt: now.addingTimeInterval(-7 * 86_400)
            ),
            MockExamResult(
                paperID: "fixture-mock-3",
                totalScore: 64,
                totalMarks: 75,
                band: .merit,
                sectionScores: [.rhythm: 10, .pitchAndTransposition: 9, .keysAndScales: 13, .intervals: 8, .chordsAndCadences: 7, .termsAndSigns: 9, .musicInContext: 8],
                missedQuestions: [],
                completedAt: now.addingTimeInterval(-2 * 86_400)
            ),
        ]
    }
    #endif
}
