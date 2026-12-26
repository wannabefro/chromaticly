import Foundation
import Testing
@testable import MusicTheoryCore

@Suite("CurriculumDepthAudit")
struct CurriculumDepthAuditTests {
    @Test("Every Grade 1–5 Study Guide provides at least 3 unique, playable, clean visual examples")
    func everyGuideHasAtLeastThreeRichPlayableExamples() {
        let lessons = CurriculumStore.shared.cumulativeLessons(upTo: .grade5)
        #expect(lessons.count == 58)

        var seenExampleIDs = Set<String>()
        let forbiddenASCII = ["F# ", "Gb ", "D# ", "Eb ", "Cx"]
        let leakedUK = ["crotchet", "minim", "quaver", "semibreve", "barline", "stave"]

        for lesson in lessons {
            let examples = StudyGuideExamples.examples(for: lesson)
            #expect(examples.count >= 3, "\(lesson.id) has only \(examples.count) visual examples")

            for ex in examples {
                #expect(seenExampleIDs.insert(ex.id).inserted, "Shared/duplicate example id \(ex.id) in \(lesson.id)")
                #expect(!ex.stave.notes.isEmpty, "\(lesson.id)/\(ex.id) has no notes")
                #expect(ex.stave.hasPlayableAudio, "\(lesson.id)/\(ex.id) has no playable audio")

                let raw = "\(ex.title) \(ex.caption) \(ex.takeaway)"
                for bad in forbiddenASCII {
                    #expect(!raw.contains(bad), "\(ex.id) contains ASCII '\(bad)'")
                }

                let us = TerminologyStandard.us.localize(raw)
                    .lowercased()
                    .replacingOccurrences(of: "staves", with: "")
                for uk in leakedUK {
                    #expect(!us.contains(uk), "\(ex.id) leaked UK word '\(uk)' in US mode: \(us)")
                }
            }
        }
    }

    @Test("Formerly combined Grade 5 Study Guides now render distinct bespoke visual sets")
    func uncombinedGrade5GuidesAreDistinct() {
        let store = CurriculumStore.shared
        let pairs: [(String, String)] = [
            ("major-keys-5", "major-scales-5"),
            ("cadences-5", "cadence-choice-5"),
            ("tenor-reading-5", "tenor-keyed-5"),
            ("irregular-time-5", "grouping-5"),
            ("italian-expression-5", "italian-dynamics-5"),
            ("instrument-clefs-5", "instruments-5"),
        ]
        for (aID, bID) in pairs {
            guard let a = store.grade5Lessons.first(where: { $0.id == aID }),
                  let b = store.grade5Lessons.first(where: { $0.id == bID }) else {
                Issue.record("Missing lesson pair \(aID) / \(bID)")
                continue
            }
            let aIDs = Set(StudyGuideExamples.examples(for: a).map(\.id))
            let bIDs = Set(StudyGuideExamples.examples(for: b).map(\.id))
            #expect(aIDs.isDisjoint(with: bIDs), "\(aID) and \(bID) still share example IDs")
        }
    }

    @Test("Expanded ABRSM Grades 1–5 terms deck preserves counts, avoids duplicates, and resolves every confusable slug")
    func expandedTermsDeckInvariants() {
        let store = CurriculumStore.shared
        #expect(store.allTerms.count >= 230)
        #expect(store.allTerms.filter { $0.language == "French" }.count >= 35)
        #expect(store.allTerms.filter { $0.grade == 5 && $0.language == "German" }.count == 24)
        #expect(store.allTerms.filter { $0.grade == 3 && $0.category == "signs" }.count >= 6)
        #expect(store.allTerms.filter { $0.grade == 5 && $0.category == "signs" }.count >= 8)
        #expect(store.confusableGroups.count >= 55)

        let slugs = store.allTerms.map(\.slug)
        #expect(Set(slugs).count == slugs.count, "Duplicate term slugs found in terms-signs-deck.json")
        let slugSet = Set(slugs)
        for group in store.confusableGroups {
            for s in group {
                #expect(slugSet.contains(s), "Unresolved confusable slug: \(s)")
            }
        }
        for required in ["bar_line", "double_bar_line", "up_bow", "down_bow", "calando", "con_fuoco", "tacet", "d_tach", "arco", "pizzicato", "divisi", "unisono", "m_d", "m_s"] {
            #expect(slugSet.contains(required), "Missing expected official term/sign slug: \(required)")
        }
    }

    @Test("All 58 Study Guides meet depth floor, fix g2-terms tranquillo leak, and use valid atom prefixes")
    func studyGuideDepthAndAtomValidity() {
        let store = CurriculumStore.shared
        let validFamilies = Set(Grade5QuestionGenerator.atomFamilySections.keys)

        for lesson in store.cumulativeLessons(upTo: .grade5) {
            let wc = lesson.teach.concept.body.split { $0.isWhitespace }.count
            #expect(wc >= 80, "\(lesson.id) body too thin (\(wc) words)")
            if lesson.id == "g2-terms" {
                let text = "\(lesson.teach.concept.body) \(lesson.teach.smartTip) \(lesson.teach.didYouKnow ?? "")".lowercased()
                #expect(!text.contains("tranquillo"), "g2-terms still leaks Grade 3 term tranquillo")
            }
            for atom in lesson.atoms {
                let parts = atom.split(separator: ":").map(String.init)
                let familyIdx = parts.first.map { $0.count == 2 && $0.hasPrefix("g") } == true ? 1 : 0
                let family = parts.indices.contains(familyIdx) ? parts[familyIdx] : ""
                #expect(validFamilies.contains(family), "\(lesson.id) contains invalid atom family '\(family)' in \(atom)")
            }
        }
    }

    @Test("Prerequisites preserve 3 cross-lane edges while root curriculum mirrors stay byte-identical to Resources")
    func prerequisitesAndMirrorSync() throws {
        let store = CurriculumStore.shared
        #expect(store.prerequisiteEdges.count == 3)
        for edge in store.prerequisiteEdges {
            #expect(edge.why.split(separator: " ").count >= 6, "Prerequisite edge \(edge.id) why copy is thin")
        }

        let pkgFile = URL(fileURLWithPath: #filePath)
        let repoRoot = pkgFile
            .deletingLastPathComponent() // MusicTheoryCoreTests
            .deletingLastPathComponent() // Tests
            .deletingLastPathComponent() // MusicTheoryCore
            .deletingLastPathComponent() // Packages
            .deletingLastPathComponent() // repo root
        let resourcesDir = repoRoot.appendingPathComponent("Packages/MusicTheoryCore/Sources/MusicTheoryCore/Resources")
        let curriculumDir = repoRoot.appendingPathComponent("curriculum")

        for name in ["terms-signs-deck.json", "knowledge-base.json", "prerequisites.json", "grade5-lessons.json"] {
            let resData = try Data(contentsOf: resourcesDir.appendingPathComponent(name))
            let curData = try Data(contentsOf: curriculumDir.appendingPathComponent(name))
            #expect(resData == curData, "Drift detected between Resources/\(name) and curriculum/\(name)")
        }
    }
}
