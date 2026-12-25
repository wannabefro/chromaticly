import Foundation
import Testing
@testable import StudyEngine
@testable import MusicTheoryCore

@Suite("StudyEngine")
struct StudyEngineTests {
    @Test("Exam-Date Countdown steps FSRS target retention up in final 28 and 14 days")
    func examDateRetentionRamp() {
        #expect(StudyScheduler.targetRetention(daysUntilExam: nil) == 0.85)
        #expect(StudyScheduler.targetRetention(daysUntilExam: 45) == 0.85)
        #expect(StudyScheduler.targetRetention(daysUntilExam: 28) == 0.90)
        #expect(StudyScheduler.targetRetention(daysUntilExam: 14) == 0.93)
        #expect(StudyScheduler.targetRetention(daysUntilExam: 3) == 0.93)
    }

    @Test("Readiness summary computes exact /75 score and next band gap")
    func readinessCalculation() {
        let states = Grade5Section.dashboardOrder.map { section in
            StudyCardState(
                id: section.rawValue,
                section: section,
                atomID: "seed",
                attempts: 10,
                correctCount: section == .keysAndScales ? 9 : 9 // 14/15 + 6*9/10 = 68 -> Distinction
            )
        }
        let summary = StudyScheduler.computeReadiness(from: states)
        #expect(summary.maxTotal == 75)
        #expect(summary.projectedTotal == 68)
        #expect(summary.band == .distinction)
        #expect(summary.marksToNextBand == 0)
    }

    @Test("FSRS-6 review schedules future due date on correct answer")
    func fsrsReview() {
        let scheduler = StudyScheduler()
        let initial = StudyCardState(id: "c1", section: .intervals, atomID: "interval:Aug4")
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let after = scheduler.recordReview(state: initial, wasCorrect: true, daysUntilExam: 18, now: now)
        #expect(after.attempts == 1)
        #expect(after.correctCount == 1)
        #expect(after.card.due > now)
    }
}
