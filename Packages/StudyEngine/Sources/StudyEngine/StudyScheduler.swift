import Foundation
import FSRS
import MusicTheoryCore

public struct StudyCardState: Codable, Sendable, Identifiable {
    public let id: String
    public let section: Grade5Section
    public let atomID: String
    public let confusableGroupID: String?
    public var card: Card
    public var attempts: Int
    public var correctCount: Int

    public init(
        id: String,
        section: Grade5Section,
        atomID: String,
        confusableGroupID: String? = nil,
        card: Card = Card(),
        attempts: Int = 0,
        correctCount: Int = 0
    ) {
        self.id = id
        self.section = section
        self.atomID = atomID
        self.confusableGroupID = confusableGroupID
        self.card = card
        self.attempts = attempts
        self.correctCount = correctCount
    }

    public var accuracy: Double {
        guard attempts > 0 else { return 0 }
        return Double(correctCount) / Double(attempts)
    }
}

public struct SectionReadiness: Codable, Sendable, Identifiable {
    public var id: Grade5Section { section }
    public let section: Grade5Section
    public let projectedMarks: Int
    public let maxMarks: Int
    public let masteryFloor: Int

    public var isBelowFloor: Bool { projectedMarks < masteryFloor }
    public var fractionText: String { "\(projectedMarks) / \(maxMarks)" }
}

public struct Grade5ReadinessSummary: Codable, Sendable {
    public let projectedTotal: Int
    public let maxTotal: Int
    public let band: ExamBand
    public let marksToNextBand: Int
    public let nextBandName: String?
    public let sections: [SectionReadiness]
    public let weakestSection: Grade5Section
}

public final class StudyScheduler: @unchecked Sendable {
    public init() {}

    /// Target retrievability ramps from 0.85 during general study up to 0.93 in the final 14 days before exam day.
    public static func targetRetention(daysUntilExam: Int?) -> Double {
        guard let days = daysUntilExam else { return 0.85 }
        if days <= 14 { return 0.93 }
        if days <= 28 { return 0.90 }
        return 0.85
    }

    public func makeFSRS(daysUntilExam: Int?) -> FSRS {
        let retention = Self.targetRetention(daysUntilExam: daysUntilExam)
        return FSRS(parameters: FSRSParameters(requestRetention: retention))
    }

    public func recordReview(
        state: StudyCardState,
        wasCorrect: Bool,
        usedHint: Bool = false,
        daysUntilExam: Int?,
        now: Date = Date()
    ) -> StudyCardState {
        let fsrs = makeFSRS(daysUntilExam: daysUntilExam)
        let rating: Rating = if !wasCorrect {
            .again
        } else if usedHint {
            .hard
        } else {
            .good
        }
        guard let log = try? fsrs.next(card: state.card, now: now, grade: rating) else {
            return state
        }
        var updated = state
        updated.card = log.card
        updated.attempts += 1
        if wasCorrect {
            updated.correctCount += 1
        }
        return updated
    }

    /// Computes projected /75 readiness and per-section floors from current study card states.
    public static func computeReadiness(from states: [StudyCardState]) -> Grade5ReadinessSummary {
        var sectionResults: [SectionReadiness] = []
        var total = 0

        for section in Grade5Section.dashboardOrder {
            let sectionCards = states.filter { $0.section == section }
            let projected: Int
            if sectionCards.isEmpty {
                projected = 0
            } else {
                let avgAccuracy = sectionCards.map(\.accuracy).reduce(0, +) / Double(sectionCards.count)
                projected = min(section.maxMarks, max(0, Int((avgAccuracy * Double(section.maxMarks)).rounded())))
            }
            total += projected
            sectionResults.append(
                SectionReadiness(
                    section: section,
                    projectedMarks: projected,
                    maxMarks: section.maxMarks,
                    masteryFloor: section.masteryFloor
                )
            )
        }

        let band = ExamBand.forScore(total, outOf: 75)
        let (marksToNext, nextName): (Int, String?) = switch band {
        case .belowPass: (50 - total, "Pass")
        case .pass: (60 - total, "Merit")
        case .merit: (65 - total, "Distinction")
        case .distinction: (0, nil)
        }

        let weakest = sectionResults
            .min { (Double($0.projectedMarks) / Double($0.maxMarks)) < (Double($1.projectedMarks) / Double($1.maxMarks)) }?
            .section ?? .keysAndScales

        return Grade5ReadinessSummary(
            projectedTotal: total,
            maxTotal: 75,
            band: band,
            marksToNextBand: max(0, marksToNext),
            nextBandName: nextName,
            sections: sectionResults,
            weakestSection: weakest
        )
    }

    /// Builds an interleaved 8-minute smart review queue prioritising due FSRS cards and weak/confusable sections.
    public static func nextSmartReviewQueue(
        from states: [StudyCardState],
        count: Int = 8,
        now: Date = Date()
    ) -> [Grade5Section] {
        let dueCards = states.filter { $0.card.due <= now }
        var queue: [Grade5Section] = []

        let sortedDue = dueCards.sorted { $0.card.due < $1.card.due }
        for card in sortedDue where queue.count < count {
            // Interleave: avoid repeating the exact same section back-to-back when alternatives exist.
            if queue.last != card.section || sortedDue.allSatisfy({ $0.section == card.section }) {
                queue.append(card.section)
            }
        }

        let readiness = computeReadiness(from: states)
        let weakestFirst = readiness.sections
            .sorted { (Double($0.projectedMarks) / Double($0.maxMarks)) < (Double($1.projectedMarks) / Double($1.maxMarks)) }
            .map(\.section)

        var idx = 0
        while queue.count < count {
            let candidate = weakestFirst[idx % weakestFirst.count]
            queue.append(candidate)
            idx += 1
        }
        return queue
    }
}
