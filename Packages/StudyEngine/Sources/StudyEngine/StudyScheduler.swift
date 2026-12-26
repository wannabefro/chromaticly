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

public enum SectionProgressState: String, Codable, Sendable {
    case notStarted
    case building
    case floorMet
}

public struct SectionReadiness: Codable, Sendable, Identifiable {
    public var id: Grade5Section { section }
    public let section: Grade5Section
    public let projectedMarks: Int
    public let maxMarks: Int
    public let masteryFloor: Int
    public let attemptedAtoms: Int
    public let targetAtoms: Int

    public init(
        section: Grade5Section,
        projectedMarks: Int,
        maxMarks: Int,
        masteryFloor: Int,
        attemptedAtoms: Int = 0,
        targetAtoms: Int = 8
    ) {
        self.section = section
        self.projectedMarks = projectedMarks
        self.maxMarks = maxMarks
        self.masteryFloor = masteryFloor
        self.attemptedAtoms = attemptedAtoms
        self.targetAtoms = targetAtoms
    }

    public var isBelowFloor: Bool { projectedMarks < masteryFloor }
    public var fractionText: String { "\(projectedMarks) / \(maxMarks)" }
    public var compactFractionText: String { "\(projectedMarks)/\(maxMarks)" }
    public var state: SectionProgressState {
        if attemptedAtoms == 0 { return .notStarted }
        return projectedMarks >= masteryFloor ? .floorMet : .building
    }
}

public struct SectionDelta: Codable, Sendable, Identifiable, Equatable {
    public var id: Grade5Section { section }
    public let section: Grade5Section
    public let beforeMarks: Int
    public let afterMarks: Int
    public let maxMarks: Int

    public var delta: Int { afterMarks - beforeMarks }

    public init(section: Grade5Section, beforeMarks: Int, afterMarks: Int, maxMarks: Int) {
        self.section = section
        self.beforeMarks = beforeMarks
        self.afterMarks = afterMarks
        self.maxMarks = maxMarks
    }
}

public struct StudySessionRecord: Codable, Sendable, Identifiable, Equatable {
    public let id: UUID
    public let completedAt: Date
    public let correctCount: Int
    public let totalCount: Int
    public let readinessBefore: Int
    public let readinessAfter: Int
    public let sectionDeltas: [SectionDelta]
    public let countsTowardDailyLimit: Bool

    public var readinessDelta: Int { readinessAfter - readinessBefore }

    public init(
        id: UUID = UUID(),
        completedAt: Date = Date(),
        correctCount: Int,
        totalCount: Int,
        readinessBefore: Int,
        readinessAfter: Int,
        sectionDeltas: [SectionDelta],
        countsTowardDailyLimit: Bool = true
    ) {
        self.id = id
        self.completedAt = completedAt
        self.correctCount = correctCount
        self.totalCount = totalCount
        self.readinessBefore = readinessBefore
        self.readinessAfter = readinessAfter
        self.sectionDeltas = sectionDeltas
        self.countsTowardDailyLimit = countsTowardDailyLimit
    }

    private enum CodingKeys: String, CodingKey {
        case id, completedAt, correctCount, totalCount, readinessBefore, readinessAfter, sectionDeltas, countsTowardDailyLimit
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        completedAt = try c.decode(Date.self, forKey: .completedAt)
        correctCount = try c.decode(Int.self, forKey: .correctCount)
        totalCount = try c.decode(Int.self, forKey: .totalCount)
        readinessBefore = try c.decode(Int.self, forKey: .readinessBefore)
        readinessAfter = try c.decode(Int.self, forKey: .readinessAfter)
        sectionDeltas = try c.decode([SectionDelta].self, forKey: .sectionDeltas)
        countsTowardDailyLimit = try c.decodeIfPresent(Bool.self, forKey: .countsTowardDailyLimit) ?? true
    }
}

public struct ReviewTarget: Codable, Hashable, Sendable, Identifiable {
    public var id: String { "\(section.rawValue)_\(atomID ?? "gen")_\(isFoundationRepair)_\(reason ?? "")" }
    public let section: Grade5Section
    public let atomID: String?
    public let isFoundationRepair: Bool
    public let reason: String?

    public init(
        section: Grade5Section,
        atomID: String? = nil,
        isFoundationRepair: Bool = false,
        reason: String? = nil
    ) {
        self.section = section
        self.atomID = atomID
        self.isFoundationRepair = isFoundationRepair
        self.reason = reason
    }
}

public struct Grade5ReadinessSummary: Codable, Sendable {
    public let projectedTotal: Int
    public let maxTotal: Int
    public let band: ExamBand
    public let marksToNextBand: Int
    public let nextBandName: String?
    public let sections: [SectionReadiness]
    public let weakestSection: Grade5Section

    public var calmStageTitle: String {
        if projectedTotal == 0 { return "Starting" }
        switch band {
        case .belowPass: return "Building"
        case .pass: return "Pass"
        case .merit: return "Merit"
        case .distinction: return "Distinction"
        }
    }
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

    /// Computes projected /75 readiness and per-section floors from current study card states,
    /// weighting both syllabus atom coverage and memory strength rather than inflating from 1 lucky answer.
    public static func computeReadiness(from states: [StudyCardState]) -> Grade5ReadinessSummary {
        var sectionResults: [SectionReadiness] = []
        var total = 0

        for section in Grade5Section.dashboardOrder {
            let sectionCards = states.filter { $0.section == section }
            let targetAtoms = max(1, min(8, CurriculumStore.shared.atomCount(for: section)))
            let projected: Int
            if sectionCards.isEmpty {
                projected = 0
            } else {
                let coverage = min(1.0, Double(sectionCards.count) / Double(targetAtoms))
                let avgStrength = sectionCards.map { cardState -> Double in
                    let base = cardState.accuracy
                    // First-attempt single-rep mastery is discounted slightly until verified across spaced reps.
                    return cardState.card.reps >= 2 ? base : base * 0.85
                }.reduce(0, +) / Double(sectionCards.count)
                projected = min(section.maxMarks, max(0, Int((coverage * avgStrength * Double(section.maxMarks)).rounded())))
            }
            total += projected
            sectionResults.append(
                SectionReadiness(
                    section: section,
                    projectedMarks: projected,
                    maxMarks: section.maxMarks,
                    masteryFloor: section.masteryFloor,
                    attemptedAtoms: sectionCards.count,
                    targetAtoms: targetAtoms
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

    /// Builds an interleaved review plan with deduplicated Grade 1–4 Foundation Repair
    /// (from `prerequisites.json`), side-by-side confusable-group pairing, and deferred due-card interleaving.
    public static func nextSmartReviewPlan(
        from states: [StudyCardState],
        count: Int = 8,
        now: Date = Date()
    ) -> [ReviewTarget] {
        guard count > 0 else { return [] }
        var plan: [ReviewTarget] = []
        var seenRepairEdges = Set<String>()
        var seenAtoms = Set<String>()

        // 1. Inject deduplicated Foundation Repair edges and pair struggling confusable atoms side by side.
        let struggling = states
            .filter { $0.card.lapses > 0 || ($0.attempts > 0 && $0.accuracy < 0.65) }
            .sorted { ($0.accuracy, -$0.card.lapses) < ($1.accuracy, -$1.card.lapses) }

        for card in struggling where plan.count < count {
            let prereqs = CurriculumStore.shared.prerequisites(forAtomID: card.atomID)
            for edge in prereqs where plan.count < count {
                let edgeKey = "\(edge.requiredSection.rawValue)_\(edge.requiresGrade)"
                guard seenRepairEdges.insert(edgeKey).inserted else { continue }
                plan.append(
                    ReviewTarget(
                        section: edge.requiredSection,
                        atomID: nil,
                        isFoundationRepair: true,
                        reason: "Foundation Repair (Grade \(edge.requiresGrade)): \(edge.why)"
                    )
                )
            }
            if let groupID = card.confusableGroupID, plan.count < count {
                let label = Self.readableGroupLabel(for: groupID)
                if seenAtoms.insert(card.atomID).inserted {
                    plan.append(
                        ReviewTarget(
                            section: card.section,
                            atomID: card.atomID,
                            isFoundationRepair: false,
                            reason: "Compare side by side: \(label)"
                        )
                    )
                }
                if plan.count < count,
                   let sibling = states.first(where: { $0.confusableGroupID == groupID && $0.atomID != card.atomID && !seenAtoms.contains($0.atomID) })
                {
                    seenAtoms.insert(sibling.atomID)
                    plan.append(
                        ReviewTarget(
                            section: sibling.section,
                            atomID: sibling.atomID,
                            isFoundationRepair: false,
                            reason: "Compare side by side: \(label)"
                        )
                    )
                }
            }
        }

        // 2. Interleaved due FSRS cards — defer matching-section cards instead of dropping them.
        var dueQueue = states
            .filter { $0.card.due <= now && !seenAtoms.contains($0.atomID) }
            .sorted { $0.card.due < $1.card.due }

        while !dueQueue.isEmpty && plan.count < count {
            let lastSection = plan.last?.section
            let lastAtom = plan.last?.atomID
            let pickIndex = dueQueue.firstIndex(where: { $0.section != lastSection && $0.atomID != lastAtom })
                ?? dueQueue.firstIndex(where: { $0.atomID != lastAtom })
                ?? 0
            let chosen = dueQueue.remove(at: pickIndex)
            seenAtoms.insert(chosen.atomID)
            plan.append(ReviewTarget(section: chosen.section, atomID: chosen.atomID))
        }

        // 3. Fill remaining slots from weakest sections, avoiding back-to-back repeats when alternatives exist.
        let readiness = computeReadiness(from: states)
        let weakestFirst = readiness.sections
            .sorted { (Double($0.projectedMarks) / Double($0.maxMarks)) < (Double($1.projectedMarks) / Double($1.maxMarks)) }
            .map(\.section)

        var idx = 0
        while plan.count < count {
            var candidate = weakestFirst[idx % weakestFirst.count]
            if weakestFirst.count > 1 && plan.last?.section == candidate {
                idx += 1
                candidate = weakestFirst[idx % weakestFirst.count]
            }
            plan.append(ReviewTarget(section: candidate))
            idx += 1
        }
        return plan
    }

    private static func readableGroupLabel(for groupID: String) -> String {
        if groupID.hasPrefix("terms_group_") { return "Similar musical terms" }
        switch groupID {
        case "enharmonics_double_acc": return "Double accidentals & enharmonics"
        case "transposing_instruments_bb_a_f": return "Transposing instruments (B♭, A, F)"
        case "chord_inversions_abc": return "Chord inversions"
        case "ornaments_grade5": return "Ornaments"
        case "harmonic_vs_melodic_minor", "melodic_vs_harmonic_minor": return "Harmonic vs melodic minor"
        case "cadences_perfect_plagal_imperfect", "cadence_types": return "Cadences"
        case "compound_intervals": return "Compound intervals"
        case "interval_quality": return "Interval qualities"
        case "relative_major_minor": return "Relative major & minor keys"
        case "simple_compound_irregular": return "Simple, compound & irregular metres"
        case "ledger_lines_clefs", "clef_reading_c_clefs": return "Alto & tenor clefs"
        default: return groupID.replacingOccurrences(of: "_", with: " ").capitalized
        }
    }

    /// Convenience wrapper returning ordered sections for smart review.
    public static func nextSmartReviewQueue(
        from states: [StudyCardState],
        count: Int = 8,
        now: Date = Date()
    ) -> [Grade5Section] {
        nextSmartReviewPlan(from: states, count: count, now: now).map(\.section)
    }
}
