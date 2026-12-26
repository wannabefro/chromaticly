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

    /// Builds an exact 75-mark mock exam (15 Keys & Scales + 6 × 10 marks) for the given grade, with no repeated questions.
    public static func build(grade: ExamGrade = .grade5, seed: UInt64, terminology: TerminologyStandard = .uk) -> MockExamPaper {
        struct Fingerprint: Hashable {
            let prompt: String
            let answer: String
            let stave: StaveScore?
        }
        var questions: [ExerciseQuestion] = []
        var seen = Set<Fingerprint>()
        var offset: UInt64 = 0
        for section in Grade5Section.dashboardOrder {
            if section == .musicInContext {
                let examSet = Grade5QuestionGenerator.musicInContextExamSet(grade: grade, seed: seed, count: section.maxMarks)
                for q in examSet {
                    questions.append(q.applying(terminology: terminology))
                    offset += 1
                }
                continue
            }
            for _ in 0..<section.maxMarks {
                let qSeed = seed &* 1000 &+ offset &+ 1
                // Re-roll duplicates by multiples of 840 (lcm of 2–8) so the sub-topic rotation (`seed % n`) is preserved.
                var question = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: qSeed)
                for attempt in 1...24 where seen.contains(Fingerprint(prompt: question.prompt, answer: question.correctAnswer, stave: question.stave)) {
                    question = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: qSeed &+ UInt64(attempt) &* 840_000)
                }
                seen.insert(Fingerprint(prompt: question.prompt, answer: question.correctAnswer, stave: question.stave))
                questions.append(question.applying(terminology: terminology))
                offset += 1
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
