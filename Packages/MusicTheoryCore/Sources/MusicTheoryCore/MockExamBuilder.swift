import Foundation

public struct MockExamPaper: Codable, Sendable, Identifiable {
    public let id: String
    public let grade: ExamGrade
    public let seed: UInt64
    public let questions: [ExerciseQuestion]
    /// Official ABRSM online exam duration: 90 mins (Grades 1–3) or 2 hours (Grades 4–5).
    public var durationSeconds: Int

    public var totalMarks: Int { questions.count }

    public init(
        id: String,
        grade: ExamGrade,
        seed: UInt64,
        questions: [ExerciseQuestion],
        durationSeconds: Int
    ) {
        self.id = id
        self.grade = grade
        self.seed = seed
        self.questions = questions
        self.durationSeconds = durationSeconds
    }

    private struct Fingerprint: Hashable {
        let prompt: String
        let answer: String
        let stave: StaveScore?
    }

    /// Extracts the sub-topic family prefix from an atom ID (stripping any `gN:` grade prefix).
    private static func atomFamily(of atomID: String) -> String {
        let parts = atomID.split(separator: ":").map(String.init)
        guard !parts.isEmpty else { return "general" }
        if parts.count >= 2 && parts[0].count == 2 && parts[0].hasPrefix("g") && parts[0].last?.isNumber == true {
            return parts[1]
        }
        return parts[0]
    }

    /// Builds an exact 75-mark mock exam (15 Keys & Scales + 6 × 10 marks) for the given grade,
    /// stratifying sub-topics evenly within each section with no repeated questions.
    public static func build(grade: ExamGrade = .grade5, seed: UInt64, terminology: TerminologyStandard = .uk) -> MockExamPaper {
        var questions: [ExerciseQuestion] = []
        var seen = Set<Fingerprint>()
        var usedIDs = Set<String>()
        var sectionIndex: UInt64 = 0

        for section in Grade5Section.dashboardOrder {
            sectionIndex += 1
            if section == .musicInContext {
                let examSet = Grade5QuestionGenerator.musicInContextExamSet(grade: grade, seed: seed, count: section.maxMarks)
                for q in examSet {
                    questions.append(q.applying(terminology: terminology))
                    usedIDs.insert(q.id)
                }
                continue
            }

            let picked = stratifiedSectionQuestions(
                section: section,
                grade: grade,
                paperSeed: seed,
                sectionSalt: sectionIndex,
                count: section.maxMarks,
                seen: &seen,
                usedIDs: &usedIDs
            )
            for q in picked {
                questions.append(q.applying(terminology: terminology))
            }
        }

        return MockExamPaper(
            id: "mock_g\(grade.rawValue)_\(seed)",
            grade: grade,
            seed: seed,
            questions: questions,
            durationSeconds: grade.mockDurationSeconds
        )
    }

    /// Draws a deterministic candidate pool per section and deals round-robin across distinct atom families
    /// so no sub-topic clusters while preserving exact section mark totals and zero duplicate fingerprints.
    private static func stratifiedSectionQuestions(
        section: Grade5Section,
        grade: ExamGrade,
        paperSeed: UInt64,
        sectionSalt: UInt64,
        count: Int,
        seen: inout Set<Fingerprint>,
        usedIDs: inout Set<String>
    ) -> [ExerciseQuestion] {
        let baseSeed = paperSeed &* 1000 &+ sectionSalt &* 41
        let poolSize = max(count * 5, 64)
        var byFamily: [String: [ExerciseQuestion]] = [:]
        var fallbackPool: [ExerciseQuestion] = []
        var localFingerprints = Set<Fingerprint>()

        for step in 0..<poolSize {
            let qSeed = baseSeed &+ UInt64(step)
            var candidate = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: qSeed)
            var fp = Fingerprint(prompt: candidate.prompt, answer: candidate.correctAnswer, stave: candidate.stave)
            var retry = 1
            while (seen.contains(fp) || localFingerprints.contains(fp)) && retry <= 8 {
                let altSeed = qSeed &+ UInt64(retry) &* 840_000
                candidate = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: altSeed)
                fp = Fingerprint(prompt: candidate.prompt, answer: candidate.correctAnswer, stave: candidate.stave)
                retry += 1
            }
            guard !seen.contains(fp), !localFingerprints.contains(fp) else { continue }
            localFingerprints.insert(fp)
            let family = atomFamily(of: candidate.atomID)
            byFamily[family, default: []].append(candidate)
            fallbackPool.append(candidate)
        }

        var rng = SeededRNG(seed: paperSeed &* 7919 &+ sectionSalt &* 97)
        var families = Array(byFamily.keys).sorted()
        families.shuffle(using: &rng)

        var selected: [ExerciseQuestion] = []
        var round = 0
        let maxRounds = max(count, 16)

        while selected.count < count && round < maxRounds {
            var addedThisRound = false
            for family in families where selected.count < count {
                guard let bucket = byFamily[family], bucket.count > round else { continue }
                let candidate = bucket[round]
                let fp = Fingerprint(prompt: candidate.prompt, answer: candidate.correctAnswer, stave: candidate.stave)
                guard !seen.contains(fp) else { continue }
                let safeID = uniqueID(for: candidate, section: section, grade: grade, paperSeed: paperSeed, slot: selected.count, usedIDs: &usedIDs)
                seen.insert(fp)
                selected.append(candidate.retagged(id: safeID, atomID: candidate.atomID))
                addedThisRound = true
            }
            if !addedThisRound { break }
            round += 1
        }

        // Safety fill if a narrow section scope had fewer distinct buckets than required.
        for candidate in fallbackPool where selected.count < count {
            let fp = Fingerprint(prompt: candidate.prompt, answer: candidate.correctAnswer, stave: candidate.stave)
            guard !seen.contains(fp) else { continue }
            let safeID = uniqueID(for: candidate, section: section, grade: grade, paperSeed: paperSeed, slot: selected.count, usedIDs: &usedIDs)
            seen.insert(fp)
            selected.append(candidate.retagged(id: safeID, atomID: candidate.atomID))
        }

        var attempt = 0
        while selected.count < count && attempt < 80 {
            let extraSeed = baseSeed &+ UInt64(poolSize + attempt) &* 131
            let candidate = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: extraSeed)
            let fp = Fingerprint(prompt: candidate.prompt, answer: candidate.correctAnswer, stave: candidate.stave)
            if !seen.contains(fp) {
                let safeID = uniqueID(for: candidate, section: section, grade: grade, paperSeed: paperSeed, slot: selected.count, usedIDs: &usedIDs)
                seen.insert(fp)
                selected.append(candidate.retagged(id: safeID, atomID: candidate.atomID))
            }
            attempt += 1
        }
        return selected
    }

    private static func uniqueID(
        for candidate: ExerciseQuestion,
        section: Grade5Section,
        grade: ExamGrade,
        paperSeed: UInt64,
        slot: Int,
        usedIDs: inout Set<String>
    ) -> String {
        if !usedIDs.contains(candidate.id) {
            usedIDs.insert(candidate.id)
            return candidate.id
        }
        let fallback = "mock_g\(grade.rawValue)_\(section.rawValue)_\(paperSeed)_\(slot)"
        usedIDs.insert(fallback)
        return fallback
    }

    public static func grade(paper: MockExamPaper, answers: [String: Int]) -> MockExamResult {
        var sectionScores: [Grade5Section: Int] = [:]
        var missed: [ExerciseQuestion] = []
        var total = 0

        for section in Grade5Section.dashboardOrder {
            sectionScores[section] = 0
        }

        for q in paper.questions {
            if let chosen = answers[q.id], chosen == q.correctIndex {
                total += 1
                sectionScores[q.section, default: 0] += 1
            } else {
                missed.append(q)
            }
        }

        return MockExamResult(
            paperID: paper.id,
            totalScore: total,
            totalMarks: paper.totalMarks,
            band: ExamBand.forScore(total, outOf: paper.totalMarks),
            sectionScores: sectionScores,
            missedQuestions: missed
        )
    }
}

public struct MockExamResult: Codable, Sendable {
    public let id: UUID
    public let paperID: String
    public let totalScore: Int
    public let totalMarks: Int
    public let band: ExamBand
    public let sectionScores: [Grade5Section: Int]
    public let missedQuestions: [ExerciseQuestion]
    public let completedAt: Date

    public init(
        id: UUID = UUID(),
        paperID: String,
        totalScore: Int,
        totalMarks: Int,
        band: ExamBand,
        sectionScores: [Grade5Section: Int],
        missedQuestions: [ExerciseQuestion],
        completedAt: Date = Date()
    ) {
        self.id = id
        self.paperID = paperID
        self.totalScore = totalScore
        self.totalMarks = totalMarks
        self.band = band
        self.sectionScores = sectionScores
        self.missedQuestions = missedQuestions
        self.completedAt = completedAt
    }

    private enum CodingKeys: String, CodingKey {
        case id, paperID, totalScore, totalMarks, band, sectionScores, missedQuestions, completedAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        paperID = try c.decode(String.self, forKey: .paperID)
        totalScore = try c.decode(Int.self, forKey: .totalScore)
        totalMarks = try c.decode(Int.self, forKey: .totalMarks)
        band = try c.decode(ExamBand.self, forKey: .band)
        sectionScores = try c.decode([Grade5Section: Int].self, forKey: .sectionScores)
        missedQuestions = try c.decode([ExerciseQuestion].self, forKey: .missedQuestions)
        completedAt = try c.decodeIfPresent(Date.self, forKey: .completedAt) ?? Date()
    }
}

public enum MistakeReflectionTag: String, Codable, CaseIterable, Sendable, Identifiable {
    case readingSlip = "Reading slip"
    case ruleConfusion = "Rule confusion"
    case memoryLapse = "Memory lapse"

    public var id: String { rawValue }

    public var subtitle: String {
        switch self {
        case .readingSlip: "Misread clef, key signature, or accidental"
        case .ruleConfusion: "Applied the wrong theory rule or direction"
        case .memoryLapse: "Forgot a term, sign, or key count"
        }
    }
}
