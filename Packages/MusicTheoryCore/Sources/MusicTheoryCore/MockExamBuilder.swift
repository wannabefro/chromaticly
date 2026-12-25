import Foundation

public struct MockExamPaper: Codable, Sendable, Identifiable {
    public let id: String
    public let grade: ExamGrade
    public let seed: UInt64
    public let questions: [ExerciseQuestion]
    /// Official ABRSM online exam duration: 90 mins (Grades 1–3) or 2 hours (Grades 4–5).
    public var durationSeconds: Int

    public var totalMarks: Int { questions.count }

    /// Builds an exact 75-mark mock exam (15 Keys & Scales + 6 × 10 marks) for the given grade.
    public static func build(grade: ExamGrade = .grade5, seed: UInt64) -> MockExamPaper {
        var questions: [ExerciseQuestion] = []
        var offset: UInt64 = 0
        for section in Grade5Section.dashboardOrder {
            for _ in 0..<section.maxMarks {
                let qSeed = seed &* 1000 &+ offset &+ 1
                questions.append(Grade5QuestionGenerator.generate(section: section, grade: grade, seed: qSeed))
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
    public let paperID: String
    public let totalScore: Int
    public let totalMarks: Int
    public let band: ExamBand
    public let sectionScores: [Grade5Section: Int]
    public let missedQuestions: [ExerciseQuestion]
}

public enum MistakeReflectionTag: String, Codable, CaseIterable, Sendable, Identifiable {
    case readingSlip = "Reading Slip"
    case ruleConfusion = "Rule Confusion"
    case memoryLapse = "Memory Lapse"

    public var id: String { rawValue }

    public var subtitle: String {
        switch self {
        case .readingSlip: "Misread clef, key signature, or accidental"
        case .ruleConfusion: "Applied the wrong theory rule or direction"
        case .memoryLapse: "Forgot a term, sign, or key count"
        }
    }
}
