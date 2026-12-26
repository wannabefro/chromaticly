import Foundation
import FSRS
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

    @Test("Readiness summary weights syllabus coverage + memory strength instead of inflating 1/1")
    func readinessCalculation() {
        let singleCard = [
            StudyCardState(id: "k1", section: .keysAndScales, atomID: "key_sig:F#_major", attempts: 1, correctCount: 1)
        ]
        let singleSummary = StudyScheduler.computeReadiness(from: singleCard)
        #expect(singleSummary.projectedTotal > 0)
        #expect(singleSummary.projectedTotal < 5)

        var fullStates: [StudyCardState] = []
        for section in Grade5Section.dashboardOrder {
            let target = min(8, CurriculumStore.shared.atomCount(for: section))
            for i in 0..<target {
                var card = Card()
                card.reps = 2
                fullStates.append(
                    StudyCardState(
                        id: "\(section.rawValue)_\(i)",
                        section: section,
                        atomID: "atom_\(i)",
                        card: card,
                        attempts: 10,
                        correctCount: 9
                    )
                )
            }
        }
        let fullSummary = StudyScheduler.computeReadiness(from: fullStates)
        #expect(fullSummary.maxTotal == 75)
        #expect(fullSummary.projectedTotal == 68)
        #expect(fullSummary.band == .distinction)
        #expect(fullSummary.marksToNextBand == 0)
    }

    @Test("Smart review plan injects Foundation Repair from prerequisites.json on struggling atoms")
    func foundationRepairInjection() {
        let atom = CurriculumStore.shared.grade5Lessons.first(where: { $0.id == "transposing-instruments-5" })?.atoms.first
            ?? "transposing:Clarinet in Bb"
        var card = Card()
        card.lapses = 1
        let struggling = [
            StudyCardState(id: "s1", section: .pitchAndTransposition, atomID: atom, card: card, attempts: 2, correctCount: 0)
        ]
        let plan = StudyScheduler.nextSmartReviewPlan(from: struggling, count: 6)
        #expect(plan.contains(where: { $0.isFoundationRepair }))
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

    @Test("SectionReadiness exposes 3 distinct states without flagging unstarted sections")
    func threeStateSectionReadiness() {
        let empty = SectionReadiness(section: .rhythm, projectedMarks: 0, maxMarks: 10, masteryFloor: 7, attemptedAtoms: 0, targetAtoms: 8)
        let building = SectionReadiness(section: .rhythm, projectedMarks: 6, maxMarks: 10, masteryFloor: 7, attemptedAtoms: 3, targetAtoms: 8)
        let met = SectionReadiness(section: .rhythm, projectedMarks: 7, maxMarks: 10, masteryFloor: 7, attemptedAtoms: 5, targetAtoms: 8)
        #expect(empty.state == .notStarted)
        #expect(building.state == .building)
        #expect(met.state == .floorMet)
    }

    @Test("calmStageTitle uses calm stage labels across exact band boundaries")
    func calmStageBoundaries() {
        func stage(for score: Int) -> String {
            Grade5ReadinessSummary(
                projectedTotal: score,
                maxTotal: 75,
                band: ExamBand.forScore(score, outOf: 75),
                marksToNextBand: 0,
                nextBandName: nil,
                sections: [],
                weakestSection: .keysAndScales
            ).calmStageTitle
        }
        #expect(stage(for: 0) == "Starting")
        #expect(stage(for: 1) == "Building")
        #expect(stage(for: 49) == "Building")
        #expect(stage(for: 50) == "Pass")
        #expect(stage(for: 59) == "Pass")
        #expect(stage(for: 60) == "Merit")
        #expect(stage(for: 64) == "Merit")
        #expect(stage(for: 65) == "Distinction")
    }

    @Test("Smart review plan deduplicates Foundation Repair edges and returns empty when count <= 0")
    func deduplicatedFoundationRepairAndZeroCount() {
        #expect(StudyScheduler.nextSmartReviewPlan(from: [], count: 0).isEmpty)
        #expect(StudyScheduler.nextSmartReviewPlan(from: [], count: -3).isEmpty)

        let lessonAtoms = CurriculumStore.shared.grade5Lessons.first(where: { $0.id == "transposing-instruments-5" })?.atoms
            ?? ["transpose_instrument:bb", "transpose_instrument:f"]
        var lapsed = Card()
        lapsed.lapses = 2
        let states = lessonAtoms.prefix(2).enumerated().map { idx, atom in
            StudyCardState(id: "rep_\(idx)", section: .pitchAndTransposition, atomID: atom, card: lapsed, attempts: 3, correctCount: 0)
        }
        let plan = StudyScheduler.nextSmartReviewPlan(from: states, count: 8)
        let repairIDs = plan.filter(\.isFoundationRepair).map(\.id)
        #expect(!repairIDs.isEmpty)
        #expect(Set(repairIDs).count == repairIDs.count)
    }

    @Test("Smart review plan pairs confusable siblings and defers instead of dropping due FSRS cards")
    func confusablePairingAndDeferredInterleaving() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        var lapsed = Card()
        lapsed.lapses = 1
        lapsed.due = now.addingTimeInterval(-3600)

        var dueEarlier = Card()
        dueEarlier.due = now.addingTimeInterval(-7200)
        var dueSameSection = Card()
        dueSameSection.due = now.addingTimeInterval(-7100)
        var dueOtherSection = Card()
        dueOtherSection.due = now.addingTimeInterval(-7000)

        let states = [
            StudyCardState(id: "c1", section: .chordsAndCadences, atomID: "chord:I:b", confusableGroupID: "chord_inversions_abc", card: lapsed, attempts: 4, correctCount: 1),
            StudyCardState(id: "c2", section: .chordsAndCadences, atomID: "chord:I:c", confusableGroupID: "chord_inversions_abc", card: Card(), attempts: 2, correctCount: 2),
            StudyCardState(id: "d1", section: .rhythm, atomID: "metre:5/8", card: dueEarlier, attempts: 2, correctCount: 2),
            StudyCardState(id: "d2", section: .rhythm, atomID: "tuplet:5", card: dueSameSection, attempts: 2, correctCount: 2),
            StudyCardState(id: "d3", section: .intervals, atomID: "interval_compound:9", card: dueOtherSection, attempts: 2, correctCount: 2),
        ]

        let plan = StudyScheduler.nextSmartReviewPlan(from: states, count: 6, now: now)
        let plannedAtoms = plan.compactMap(\.atomID)
        #expect(plannedAtoms.contains("chord:I:b"))
        #expect(plannedAtoms.contains("chord:I:c"))
        // Deferred due card d2 (tuplet:5) must still be scheduled rather than dropped.
        #expect(plannedAtoms.contains("metre:5/8"))
        #expect(plannedAtoms.contains("tuplet:5"))
        #expect(plannedAtoms.contains("interval_compound:9"))
        // Verify d1 and d2 are separated by another section rather than back-to-back.
        if let i1 = plan.firstIndex(where: { $0.atomID == "metre:5/8" }),
           let i2 = plan.firstIndex(where: { $0.atomID == "tuplet:5" }) {
            #expect(abs(i1 - i2) >= 2)
        }
    }

    @Test("Fill phase avoids back-to-back identical sections when multiple sections exist")
    func fillPhaseAvoidsConsecutiveRepeats() {
        let plan = StudyScheduler.nextSmartReviewPlan(from: [], count: 8)
        #expect(plan.count == 8)
        for i in 1..<plan.count {
            #expect(plan[i].section != plan[i - 1].section)
        }
    }
}
