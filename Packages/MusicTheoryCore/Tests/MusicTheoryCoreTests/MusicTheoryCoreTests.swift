import Foundation
import Testing
@testable import MusicTheoryCore

@Suite("MusicTheoryCore")
struct MusicTheoryCoreTests {
    @Test("75-mark mock paper matches exact ABRSM Grade 5 section geometry")
    func mockExamMarkGeometry() {
        let paper = MockExamPaper.build(seed: 42)
        #expect(paper.totalMarks == 75)
        #expect(paper.durationSeconds == 7200)

        let keysCount = paper.questions.filter { $0.section == .keysAndScales }.count
        #expect(keysCount == 15)

        for section in Grade5Section.dashboardOrder where section != .keysAndScales {
            let count = paper.questions.filter { $0.section == section }.count
            #expect(count == 10)
        }
    }

    @Test("Interval calculator distinguishes Augmented 4th from Perfect 4th in F major")
    func intervalCalculator() {
        let bFlat4 = Pitch(letter: .b, accidental: .flat, octave: 4)
        let e5 = Pitch(letter: .e, accidental: .natural, octave: 5)
        #expect(TheoryCalculator.intervalName(from: bFlat4, to: e5) == "Augmented 4th")

        let f4 = Pitch(letter: .f, octave: 4)
        let a5 = Pitch(letter: .a, octave: 5)
        #expect(TheoryCalculator.intervalName(from: f4, to: a5) == "Major 10th")
    }

    @Test("Transposing instruments compute exact written pitch without enharmonic drift")
    func transposingInstruments() {
        let concertC4 = Pitch(letter: .c, octave: 4)
        let clarinetWritten = TheoryCalculator.TransposingInstrument.clarinetBb.writtenFromConcert(concertC4)
        #expect(clarinetWritten.pitchClassName == "D")
        #expect(TheoryCalculator.TransposingInstrument.clarinetBb.concertFromWritten(clarinetWritten) == concertC4)

        let hornWritten = TheoryCalculator.TransposingInstrument.hornInF.writtenFromConcert(concertC4)
        #expect(hornWritten.pitchClassName == "G")
    }

    @Test("Exam bands match ABRSM 75-mark thresholds (50 / 60 / 65)")
    func examBands() {
        #expect(ExamBand.forScore(49) == .belowPass)
        #expect(ExamBand.forScore(50) == .pass)
        #expect(ExamBand.forScore(59) == .pass)
        #expect(ExamBand.forScore(60) == .merit)
        #expect(ExamBand.forScore(64) == .merit)
        #expect(ExamBand.forScore(65) == .distinction)
    }

    @Test("CurriculumStore loads 25 Grade 5 lessons, prerequisites, and full Grades 1-5 terms deck")
    func curriculumStoreDecoding() {
        let store = CurriculumStore.shared
        #expect(store.grade5Lessons.count == 25)
        #expect(store.totalGrade5Atoms >= 100)
        #expect(store.prerequisiteEdges.count == 3)
        #expect(store.confusableGroups.count == 22)
        #expect(store.allTerms.count >= 100)
    }

    @Test("All 7 Grade 5 sections generate valid, non-duplicate options across syllabus sub-topics")
    func fullSyllabusGeneratorCoverage() {
        let validIntervalQualities = ["Major", "Minor", "Perfect", "Augmented", "Diminished"]
        for section in Grade5Section.dashboardOrder {
            for seed in UInt64(1)...UInt64(100) {
                let q = Grade5QuestionGenerator.generate(section: section, seed: seed)
                #expect(!q.prompt.isEmpty)
                #expect(q.options.count >= 4)
                #expect(q.correctIndex >= 0 && q.correctIndex < q.options.count)
                #expect(Set(q.options.map { $0.lowercased() }).count == q.options.count)
                for idx in q.options.indices where idx != q.correctIndex {
                    #expect(q.diagnostic(forSelectedIndex: idx) != nil)
                }
                if section == .intervals {
                    let firstWord = q.correctAnswer.split(separator: " ").first.map(String.init) ?? ""
                    #expect(validIntervalQualities.contains(firstWord))
                }
                if let stave = q.stave {
                    for note in stave.notes {
                        #expect(note.duration > 0)
                    }
                }
            }
        }
    }

    @Test("Grades 1-5 cumulative syllabus scopes and generators remain strictly grade-accurate")
    func grades1To5SyllabusAccuracy() {
        #expect(KeySignature.majorKeys(for: .grade1).count == 4)
        #expect(KeySignature.minorKeys(for: .grade1).isEmpty)
        #expect(KeySignature.majorKeys(for: .grade2).count == 7)
        #expect(KeySignature.minorKeys(for: .grade2).count == 3)
        #expect(KeySignature.majorKeys(for: .grade3).count == 9)
        #expect(KeySignature.minorKeys(for: .grade3).count == 9)
        #expect(KeySignature.majorKeys(for: .grade4).count == 11)
        #expect(KeySignature.minorKeys(for: .grade4).count == 11)
        #expect(KeySignature.majorKeys(for: .grade5).count == 13)
        #expect(KeySignature.minorKeys(for: .grade5).count == 13)

        for grade in ExamGrade.allCases {
            for section in Grade5Section.dashboardOrder {
                for seed in UInt64(1)...UInt64(30) {
                    let q = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: seed)
                    #expect(!q.prompt.isEmpty)
                    #expect(q.options.count >= 4)
                    #expect(q.correctIndex >= 0 && q.correctIndex < q.options.count)
                    #expect(Set(q.options.map { $0.lowercased() }).count == q.options.count)
                    for idx in q.options.indices where idx != q.correctIndex {
                        #expect(q.diagnostic(forSelectedIndex: idx) != nil)
                    }
                    if grade <= .grade3, let clef = q.stave?.clef {
                        #expect(clef == .treble || clef == .bass)
                    }
                    if grade == .grade4, let clef = q.stave?.clef {
                        #expect(clef != .tenor)
                    }
                    if grade <= .grade3 && section == .intervals {
                        #expect(q.options.allSatisfy { !$0.contains("Augmented") && !$0.contains("Diminished") })
                    }
                    if section == .intervals {
                        let hasOctave = q.options.contains { $0.localizedCaseInsensitiveContains("octave") }
                        let has8veOnly = q.options.contains { $0.localizedCaseInsensitiveContains("8ve") && !$0.localizedCaseInsensitiveContains("octave") }
                        #expect(!(hasOctave && has8veOnly))
                    }
                    if q.prompt.localizedCaseInsensitiveContains("time signature of this excerpt") {
                        #expect(q.stave?.timeSignature != nil)
                    }
                }
            }
            let paper = MockExamPaper.build(grade: grade, seed: 42)
            #expect(paper.totalMarks == 75)
            #expect(paper.durationSeconds == (grade.rawValue <= 3 ? 5400 : 7200))
        }

        // Chromatic unison tie-breaker regression
        #expect(TheoryCalculator.intervalName(
            from: Pitch(letter: .c, accidental: .sharp, octave: 4),
            to: Pitch(letter: .c, accidental: .natural, octave: 4)
        ) == "Augmented unison")
    }
}
