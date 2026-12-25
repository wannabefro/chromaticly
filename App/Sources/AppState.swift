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
            // Empty honest initial state for new learners
            self.cardStates = []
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
}
