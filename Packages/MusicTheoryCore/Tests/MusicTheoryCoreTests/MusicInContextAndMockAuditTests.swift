import Foundation
import Testing
@testable import MusicTheoryCore

@Suite("Music in Context, Repertoire & Mock Stratification Audit")
struct MusicInContextAndMockAuditTests {
    @Test("ClassicalRepertoire.excerpts stays at 22 while allExcerpts adds extended public-domain coverage")
    func extendedRepertoireCoverageAndValidity() {
        #expect(ClassicalRepertoire.excerpts.count == 22)
        #expect(ClassicalRepertoire.extendedExcerpts.count >= 18)
        #expect(ClassicalRepertoire.allExcerpts.count == ClassicalRepertoire.excerpts.count + ClassicalRepertoire.extendedExcerpts.count)

        let clefs = Set(ClassicalRepertoire.allExcerpts.map(\.clef))
        #expect(clefs == Set([.treble, .bass, .alto, .tenor]))

        let timeSigs = Set(ClassicalRepertoire.allExcerpts.map(\.timeSignature.display))
        for required in ["2/2", "2/4", "3/4", "4/4", "3/8", "6/8", "9/8", "12/8", "5/4", "5/8", "7/8"] {
            #expect(timeSigs.contains(required), "Missing metre \(required) in allExcerpts")
        }

        let composers = Set(ClassicalRepertoire.allExcerpts.map(\.composer))
        for required in ["Bach", "Handel", "Haydn", "Mozart", "Beethoven", "Schubert", "Schumann", "Chopin", "Brahms"] {
            #expect(composers.contains(required), "Missing composer \(required)")
        }

        #expect(ClassicalRepertoire.extendedExcerpts.contains { $0.notes.contains { $0.ornament != nil } })
        #expect(ClassicalRepertoire.extendedExcerpts.contains { $0.key.mode == .minor && $0.notes.contains { $0.printedAccidental != nil } })
        #expect(ClassicalRepertoire.extendedExcerpts.contains { $0.notes.contains { $0.tiedToNext } })

        // Every excerpt (core + extended) must have 4 bars, exact beat sums, valid single noteheads, and <= 2 ledger lines.
        for ex in ClassicalRepertoire.allExcerpts {
            #expect(ex.notes.count >= 8, "\(ex.attribution)")
            #expect(ex.notes.filter(\.barlineBefore).count == 3, "\(ex.attribution) must have 4 bars")
            let expectedBarSum = Double(ex.timeSignature.numerator) * (4.0 / Double(ex.timeSignature.denominator))
            var barSum = 0.0
            var barNumber = 1
            for (idx, note) in ex.notes.enumerated() {
                if idx > 0 && note.barlineBefore {
                    #expect(abs(barSum - expectedBarSum) < 0.001, "\(ex.attribution) bar \(barNumber): \(barSum) != \(expectedBarSum)")
                    barSum = 0
                    barNumber += 1
                }
                #expect(note.duration > 0, "\(ex.attribution) non-positive duration")
                #expect(abs(note.duration - 4.5) > 0.001, "\(ex.attribution) uses non-single-notehead duration 4.5")
                barSum += note.duration
                for pitch in note.pitches {
                    let pos = ex.clef.staffPosition(for: pitch)
                    #expect((-4...12).contains(pos), "\(ex.attribution) \(pitch.displayName) pos=\(pos) in \(ex.clef)")
                }
            }
            #expect(abs(barSum - expectedBarSum) < 0.001, "\(ex.attribution) final bar \(barNumber): \(barSum) != \(expectedBarSum)")
        }
    }

    @Test("PassageAnalysis detects complete triads, raised leading notes, ornaments, and rhythm equality accurately")
    func passageAnalysisInvariants() {
        // Excerpt with complete tonic triad, raised leading note, ornament, and rest (38: Brahms Hungarian Dance No. 5)
        let brahms = ClassicalRepertoire.extendedExcerpts.first { $0.workTitle.contains("Hungarian Dance") }!
        let brahmsPassage = ContextPassage(
            key: brahms.key,
            clef: brahms.clef,
            metre: Grade5QuestionGenerator.metres.first { $0.ts == brahms.timeSignature }!,
            notes: brahms.notes,
            tempoText: brahms.tempoText,
            dynamicMark: brahms.dynamicMark,
            attribution: brahms.attribution,
            systemBreakBar: nil,
            tempoTerm: nil
        )
        let a = brahmsPassage.analysis
        #expect(a.completeTonicTriadBars.contains(1))
        #expect(a.raisedLeadingNoteBars.contains(2))
        #expect(a.raisedLeadingNoteBars.contains(3))
        #expect(a.restBars.contains(2))
        #expect(a.barsShareRhythm(1, 3))
        #expect(!a.barsShareRhythm(1, 2))
        #expect(a.endsOnTonic)

        // Two repeated tonic notes must NOT be classified as a complete tonic triad bar.
        let tonicOnly = ContextPassage(
            key: KeySignature.from(id: "C_major")!,
            clef: .treble,
            metre: Grade5QuestionGenerator.metres.first { $0.ts.display == "2/4" }!,
            notes: [
                StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 1),
                StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 1),
            ],
            tempoText: "Moderato",
            dynamicMark: "mf",
            attribution: nil,
            systemBreakBar: nil,
            tempoTerm: nil
        )
        #expect(tonicOnly.analysis.tonicTriadBars.isEmpty)
        #expect(tonicOnly.analysis.completeTonicTriadBars.isEmpty)

        // Extended repertoire with ornament is detected by ornamentsByBar
        let bachAir = ClassicalRepertoire.extendedExcerpts.first { $0.workTitle.contains("1068") }!
        let airPassage = ContextPassage(
            key: bachAir.key,
            clef: bachAir.clef,
            metre: Grade5QuestionGenerator.metres.first { $0.ts == bachAir.timeSignature }!,
            notes: bachAir.notes,
            tempoText: bachAir.tempoText,
            dynamicMark: bachAir.dynamicMark,
            attribution: bachAir.attribution,
            systemBreakBar: nil,
            tempoTerm: nil
        )
        #expect(airPassage.analysis.ornamentsByBar.count == 2)
        #expect(airPassage.analysis.tieBars.contains(1))
    }

    @Test("Section 7 kinds 0-15 emit valid copy, clean US localization, and zero duplicate or giveaway options")
    func section7QualityAndUSLocalization() {
        let leakedUK = ["crotchet", "minim", "quaver", "semibreve", "barline", "stave"]
        var seenAtoms = Set<String>()

        for seed in UInt64(0)..<UInt64(160) {
            let q = Grade5QuestionGenerator.generate(section: .musicInContext, grade: .grade5, seed: seed)
            seenAtoms.insert(q.atomID)
            #expect(q.options.count >= 4, "seed \(seed): \(q.options)")
            #expect(Set(q.options.map { $0.lowercased() }).count == q.options.count, "seed \(seed): \(q.options)")
            #expect(q.options.indices.contains(q.correctIndex))
            #expect(!q.prompt.contains("does two tied notes"))

            if q.atomID == "context:dynamic_term:5", let tempo = q.stave?.tempoText {
                #expect(q.prompt.contains("\"\(tempo)\""))
            }
            if q.atomID == "context:key:5", q.prompt.contains("ends on the tonic"), let stave = q.stave, let key = stave.keySignature {
                #expect(stave.notes.last?.isRest == false)
                #expect(stave.notes.last?.pitches.last?.pitchClassName == key.tonicName)
            }
            if q.atomID == "context:bar_compare:5", let optionStaves = q.optionStaves {
                #expect(optionStaves.count == 4)
                #expect(Set(optionStaves).count == 4)
            }

            let us = q.applying(terminology: .us)
            #expect(us.correctIndex == q.correctIndex)
            let combined = (us.prompt + " " + us.options.joined(separator: " "))
                .lowercased()
                .replacingOccurrences(of: "staves", with: "")
            for uk in leakedUK {
                #expect(!combined.contains(uk), "seed \(seed) \(q.atomID) leaked '\(uk)': \(combined)")
            }
        }
        #expect(seenAtoms.count >= 12, "Expected wide Section 7 atom coverage, saw \(seenAtoms)")
    }

    @Test("MockExamPaper stratifies sub-topics evenly across every section without clustering")
    func mockExamStratification() {
        func family(_ atomID: String) -> String {
            let parts = atomID.split(separator: ":").map(String.init)
            if parts.count >= 2 && parts[0].count == 2 && parts[0].hasPrefix("g") && parts[0].last?.isNumber == true {
                return parts[1]
            }
            return parts.first ?? "general"
        }

        for seed in UInt64(1)...UInt64(12) {
            let paper = MockExamPaper.build(grade: .grade5, seed: seed)
            #expect(paper.totalMarks == 75)
            #expect(paper.durationSeconds == 7200)
            #expect(Set(paper.questions.map(\.id)).count == 75)

            for section in Grade5Section.dashboardOrder {
                let qs = paper.questions.filter { $0.section == section }
                #expect(qs.count == section.maxMarks)
                let counts = Dictionary(grouping: qs, by: { family($0.atomID) }).mapValues(\.count)

                switch section {
                case .keysAndScales:
                    #expect(counts.count >= 7, "seed \(seed) keys families=\(counts)")
                    #expect((counts.values.max() ?? 99) <= 3, "seed \(seed) keys clustered: \(counts)")
                case .pitchAndTransposition:
                    #expect(counts.count >= 6, "seed \(seed) pitch families=\(counts)")
                    #expect((counts.values.max() ?? 99) <= 3, "seed \(seed) pitch clustered: \(counts)")
                case .rhythm:
                    #expect(counts.count >= 7, "seed \(seed) rhythm families=\(counts)")
                    #expect((counts.values.max() ?? 99) <= 2, "seed \(seed) rhythm clustered: \(counts)")
                case .chordsAndCadences:
                    #expect(counts.count >= 5, "seed \(seed) chords families=\(counts)")
                    #expect((counts.values.max() ?? 99) <= 3, "seed \(seed) chords clustered: \(counts)")
                case .musicInContext:
                    #expect(qs.compactMap(\.stave).count == 10)
                    #expect(Set(qs.compactMap(\.stave)).count == 1)
                    #expect(Set(qs.map(\.prompt)).count == 10)
                case .intervals, .termsAndSigns:
                    #expect(counts.count >= 2, "seed \(seed) \(section) families=\(counts)")
                }
            }
        }
    }

    @Test("MockExamPaper US localization preserves exact grading and answer indices")
    func mockExamUSLocalizationAndGrading() {
        let uk = MockExamPaper.build(grade: .grade5, seed: 77, terminology: .uk)
        let us = MockExamPaper.build(grade: .grade5, seed: 77, terminology: .us)
        #expect(uk.totalMarks == 75)
        #expect(us.totalMarks == 75)
        for (a, b) in zip(uk.questions, us.questions) {
            #expect(a.id == b.id)
            #expect(a.correctIndex == b.correctIndex)
            #expect(a.section == b.section)
        }
        let perfectAnswers = Dictionary(uniqueKeysWithValues: us.questions.map { ($0.id, $0.correctIndex) })
        let result = MockExamPaper.grade(paper: us, answers: perfectAnswers)
        #expect(result.totalScore == 75)
        #expect(result.band == .distinction)
        #expect(result.missedQuestions.isEmpty)
    }
}
