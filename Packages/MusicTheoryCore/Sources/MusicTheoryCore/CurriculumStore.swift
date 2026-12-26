import Foundation

public struct LessonConcept: Codable, Hashable, Sendable {
    public let title: String
    public let body: String
}

public struct LessonTeach: Codable, Hashable, Sendable {
    public let objectives: [String]
    public let concept: LessonConcept
    public let smartTip: String
    public let didYouKnow: String?
}

public struct Grade5Lesson: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let strand: String
    public let atoms: [String]
    public let templates: [String]
    public let teach: LessonTeach
    public let unlocks: String?
    public let grade: ExamGrade

    private enum CodingKeys: String, CodingKey {
        case id, title, strand, atoms, templates, teach, unlocks, grade
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.strand = try container.decode(String.self, forKey: .strand)
        self.atoms = try container.decode([String].self, forKey: .atoms)
        self.templates = try container.decode([String].self, forKey: .templates)
        self.teach = try container.decode(LessonTeach.self, forKey: .teach)
        self.unlocks = try container.decodeIfPresent(String.self, forKey: .unlocks)
        self.grade = try container.decodeIfPresent(ExamGrade.self, forKey: .grade) ?? .grade5
    }

    public init(
        id: String,
        title: String,
        strand: String,
        atoms: [String],
        templates: [String],
        teach: LessonTeach,
        unlocks: String?,
        grade: ExamGrade
    ) {
        self.id = id
        self.title = title
        self.strand = strand
        self.atoms = atoms
        self.templates = templates
        self.teach = teach
        self.unlocks = unlocks
        self.grade = grade
    }

    public func withGrade(_ grade: ExamGrade) -> Grade5Lesson {
        Grade5Lesson(
            id: id,
            title: title,
            strand: strand,
            atoms: atoms,
            templates: templates,
            teach: teach,
            unlocks: unlocks,
            grade: grade
        )
    }

    public var section: Grade5Section {
        switch strand {
        case "scales_keys": return .keysAndScales
        case "pitch": return .pitchAndTransposition
        case "rhythm": return .rhythm
        case "intervals": return .intervals
        case "chords": return .chordsAndCadences
        case "terms_signs": return .termsAndSigns
        case "context", "music_in_context": return .musicInContext
        default: return .keysAndScales
        }
    }
}

public struct PrerequisiteEdge: Codable, Hashable, Sendable, Identifiable {
    public var id: String { "\(lesson)_\(requiresStrand)_\(requiresGrade)" }
    public let lesson: String
    public let requiresStrand: String
    public let requiresGrade: Int
    public let why: String

    public var requiredSection: Grade5Section {
        switch requiresStrand {
        case "scales_keys": return .keysAndScales
        case "pitch": return .pitchAndTransposition
        case "rhythm": return .rhythm
        case "intervals": return .intervals
        case "chords": return .chordsAndCadences
        case "terms_signs": return .termsAndSigns
        case "context", "music_in_context": return .musicInContext
        default: return .keysAndScales
        }
    }
}

public struct DeckTerm: Codable, Hashable, Sendable, Identifiable {
    public var id: String { "\(grade)_\(term)" }
    public let grade: Int
    public let term: String
    public let abbr: String?
    public let meaning: String
    public let language: String
    public let category: String
    /// Every confusable group this term belongs to (a term may sit in more than one).
    public let confusableGroupIndices: [Int]

    public var confusableGroupIndex: Int? { confusableGroupIndices.first }
}

private struct Grade5LessonsFile: Decodable {
    let lessons: [Grade5Lesson]
}

private struct PrerequisitesFile: Decodable {
    let edges: [PrerequisiteEdge]
}

private struct RawTermItem: Decodable {
    let term: String?
    let sign: String?
    let abbr: String?
    let meaning: String
    let lang: String?
    let category: String?
}

private struct RawGradeBlock: Decodable {
    let dynamics: [RawTermItem]?
    let tempo: [RawTermItem]?
    let other_terms: [RawTermItem]?
    let signs: [RawTermItem]?

    func flattened(grade: Int, confusableLookup: [String: [Int]]) -> [DeckTerm] {
        var result: [DeckTerm] = []
        let groups: [(String, [RawTermItem]?)] = [
            ("dynamics", dynamics),
            ("tempo", tempo),
            ("other", other_terms),
            ("signs", signs),
        ]
        for (defaultCat, items) in groups {
            guard let items else { continue }
            for item in items {
                let label = item.term ?? item.sign ?? ""
                guard !label.isEmpty else { continue }
                let slug = DeckTerm.slug(for: label)
                let language: String = switch item.lang {
                case "fr": "French"
                case "de": "German"
                default: "Italian"
                }
                result.append(
                    DeckTerm(
                        grade: grade,
                        term: label,
                        abbr: item.abbr,
                        meaning: item.meaning,
                        language: language,
                        category: item.category ?? defaultCat,
                        confusableGroupIndices: confusableLookup[slug] ?? []
                    )
                )
            }
        }
        return result
    }
}

private struct RawTermsDeckFile: Decodable {
    let confusable_groups: [[String]]
    let grade_1: RawGradeBlock?
    let grade_2: RawGradeBlock?
    let grade_3: RawGradeBlock?
    let grade_4: RawGradeBlock?
    let grade_5: RawGradeBlock?
}

private struct Grade1To4LessonsFile: Decodable {
    let grade_1: [Grade5Lesson]
    let grade_2: [Grade5Lesson]
    let grade_3: [Grade5Lesson]
    let grade_4: [Grade5Lesson]
}

public struct GradeScopeSpec: Codable, Hashable, Sendable {
    public let clefs: [String]?
    public let time_signatures: [String]?
    public let note_values: [String]?
    public let keys_major: [String]?
    public let keys_minor: [String]?
}

private struct KnowledgeBaseFile: Decodable {
    let grade_scopes: [String: GradeScopeSpec]
}

public final class CurriculumStore: @unchecked Sendable {
    public static let shared = CurriculumStore()

    public let grade5Lessons: [Grade5Lesson]
    public let lessonsByGrade: [ExamGrade: [Grade5Lesson]]
    public let gradeScopes: [ExamGrade: GradeScopeSpec]
    public let prerequisiteEdges: [PrerequisiteEdge]
    public let allTerms: [DeckTerm]
    public let confusableGroups: [[String]]

    public var totalGrade5Atoms: Int {
        Set(grade5Lessons.flatMap(\.atoms)).count
    }

    public func totalAtoms(for grade: ExamGrade) -> Int {
        max(1, Set(lessons(for: grade).flatMap(\.atoms)).count)
    }

    public init() {
        let g5Lessons: [Grade5Lesson]
        if let url = Bundle.module.url(forResource: "grade5-lessons", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? JSONDecoder().decode(Grade5LessonsFile.self, from: data) {
            g5Lessons = parsed.lessons.map { $0.withGrade(.grade5) }
        } else {
            g5Lessons = []
        }
        self.grade5Lessons = g5Lessons

        var byGrade: [ExamGrade: [Grade5Lesson]] = [.grade5: g5Lessons]
        if let url = Bundle.module.url(forResource: "grades1to4-lessons", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? JSONDecoder().decode(Grade1To4LessonsFile.self, from: data) {
            byGrade[.grade1] = parsed.grade_1.map { $0.withGrade(.grade1) }
            byGrade[.grade2] = parsed.grade_2.map { $0.withGrade(.grade2) }
            byGrade[.grade3] = parsed.grade_3.map { $0.withGrade(.grade3) }
            byGrade[.grade4] = parsed.grade_4.map { $0.withGrade(.grade4) }
        }
        self.lessonsByGrade = byGrade

        var scopes: [ExamGrade: GradeScopeSpec] = [:]
        if let url = Bundle.module.url(forResource: "knowledge-base", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? JSONDecoder().decode(KnowledgeBaseFile.self, from: data) {
            for grade in ExamGrade.allCases {
                if let spec = parsed.grade_scopes[String(grade.rawValue)] {
                    scopes[grade] = spec
                }
            }
        }
        self.gradeScopes = scopes

        if let url = Bundle.module.url(forResource: "prerequisites", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? JSONDecoder().decode(PrerequisitesFile.self, from: data) {
            self.prerequisiteEdges = parsed.edges
        } else {
            self.prerequisiteEdges = []
        }

        if let url = Bundle.module.url(forResource: "terms-signs-deck", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let parsed = try? JSONDecoder().decode(RawTermsDeckFile.self, from: data) {
            self.confusableGroups = parsed.confusable_groups
            var lookup: [String: [Int]] = [:]
            for (idx, group) in parsed.confusable_groups.enumerated() {
                for slug in group {
                    lookup[slug, default: []].append(idx)
                }
            }
            var terms: [DeckTerm] = []
            if let g1 = parsed.grade_1 { terms.append(contentsOf: g1.flattened(grade: 1, confusableLookup: lookup)) }
            if let g2 = parsed.grade_2 { terms.append(contentsOf: g2.flattened(grade: 2, confusableLookup: lookup)) }
            if let g3 = parsed.grade_3 { terms.append(contentsOf: g3.flattened(grade: 3, confusableLookup: lookup)) }
            if let g4 = parsed.grade_4 { terms.append(contentsOf: g4.flattened(grade: 4, confusableLookup: lookup)) }
            if let g5 = parsed.grade_5 { terms.append(contentsOf: g5.flattened(grade: 5, confusableLookup: lookup)) }
            self.allTerms = terms
        } else {
            self.confusableGroups = []
            self.allTerms = []
        }
    }

    public func lessons(for grade: ExamGrade) -> [Grade5Lesson] {
        lessonsByGrade[grade] ?? grade5Lessons
    }

    public func availableGrades(upTo grade: ExamGrade) -> [ExamGrade] {
        ExamGrade.allCases.filter { $0.rawValue <= grade.rawValue }.sorted { $0.rawValue > $1.rawValue }
    }

    public func cumulativeLessons(upTo grade: ExamGrade) -> [Grade5Lesson] {
        availableGrades(upTo: grade).flatMap { lessons(for: $0) }
    }

    public func lessons(for section: Grade5Section, grade: ExamGrade = .grade5) -> [Grade5Lesson] {
        lessons(for: grade).filter { $0.section == section }
    }

    public func lesson(containingAtom atomID: String, grade: ExamGrade = .grade5) -> Grade5Lesson? {
        if let match = lessons(for: grade).first(where: { $0.atoms.contains(atomID) }) {
            return match
        }
        return grade5Lessons.first { $0.atoms.contains(atomID) }
    }

    public func gradeScope(for grade: ExamGrade) -> GradeScopeSpec? {
        gradeScopes[grade]
    }

    public func prerequisites(forLessonID lessonID: String) -> [PrerequisiteEdge] {
        prerequisiteEdges.filter { $0.lesson == lessonID }
    }

    public func prerequisites(forAtomID atomID: String) -> [PrerequisiteEdge] {
        guard let lesson = lesson(containingAtom: atomID) else { return [] }
        return prerequisites(forLessonID: lesson.id)
    }

    public func atomCount(for section: Grade5Section, grade: ExamGrade = .grade5) -> Int {
        let count = Set(lessons(for: section, grade: grade).flatMap(\.atoms)).count
        return max(4, count)
    }
}
