import Foundation
import Testing
@testable import MusicTheoryCore

/// Behavioural quality gates for every question generator (Grades 1–5).
@Suite("Question generator quality")
struct GeneratorQualityTests {
    static let seeds = UInt64(1)...UInt64(600)

    static func ledgerLines(_ q: ExerciseQuestion) -> Int {
        guard let stave = q.stave else { return 0 }
        return stave.notes.filter { !$0.isRest }.flatMap(\.pitches).map { p in
            let pos = stave.clef.staffPosition(for: p)
            return pos < 0 ? (-pos) / 2 : (pos > 8 ? (pos - 8) / 2 : 0)
        }.max() ?? 0
    }

    static func dedupKey(_ q: ExerciseQuestion) -> String {
        "\(q.prompt)|\(q.correctAnswer)|\(q.stave.map { "\($0)" } ?? "")"
    }

    static func isImpossibleIntervalLabel(_ label: String) -> Bool {
        let parts = label.split(separator: " ").map(String.init)
        guard parts.count == 2, ["Major", "Minor", "Perfect", "Augmented", "Diminished"].contains(parts[0]) else { return false }
        let number = parts[1] == "octave" ? 8 : (parts[1] == "unison" ? 1 : Int(parts[1].dropLast(2)) ?? 0)
        let perfect = TheoryCalculator.isPerfectFamily(number)
        return perfect ? ["Major", "Minor"].contains(parts[0]) : parts[0] == "Perfect"
    }

    @Test("Every question is well-formed: 4+ unique options, valid answer, diagnostics, no giveaways")
    func wellFormed() {
        for grade in ExamGrade.allCases {
            for section in Grade5Section.dashboardOrder {
                for seed in Self.seeds {
                    let q = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: seed)
                    let tag = "G\(grade.rawValue) \(section) seed \(seed): \(q.prompt) \(q.options)"
                    #expect(q.options.count >= 4, "\(tag)")
                    #expect(Set(q.options.map { $0.lowercased() }).count == q.options.count, "\(tag)")
                    #expect(q.options.indices.contains(q.correctIndex), "\(tag)")
                    for idx in q.options.indices where idx != q.correctIndex {
                        #expect(q.diagnostic(forSelectedIndex: idx) != nil, "\(tag)")
                    }
                    let wrong = q.options.enumerated().filter { $0.offset != q.correctIndex }.map(\.element)
                    let parenGiveaway = q.correctAnswer.contains("(") && !wrong.contains { $0.contains("(") }
                        && section != .termsAndSigns && !q.atomID.contains("dynamic_term")
                    #expect(!parenGiveaway, "\(tag)")
                    #expect(Self.ledgerLines(q) <= 3, "\(tag)")
                    if section == .intervals || q.atomID.contains("interval") {
                        #expect(!q.options.contains(where: Self.isImpossibleIntervalLabel), "\(tag)")
                    }
                }
            }
        }
    }

    @Test("Generators are deterministic for a given seed")
    func deterministic() {
        for section in Grade5Section.dashboardOrder {
            for seed in UInt64(1)...UInt64(40) {
                let a = Grade5QuestionGenerator.generate(section: section, seed: seed)
                let b = Grade5QuestionGenerator.generate(section: section, seed: seed)
                #expect(a == b)
            }
        }
    }

    @Test("Interval answers match the notes on the stave and stay within two ledger lines")
    func intervalGroundTruth() {
        for seed in Self.seeds {
            let q = Grade5QuestionGenerator.generate(section: .intervals, seed: seed)
            guard let stave = q.stave else { Issue.record("missing stave"); continue }
            if q.atomID.hasPrefix("interval_write:") {
                #expect(stave.notes.flatMap(\.pitches).count == 1)
                #expect(q.interactionMode == .pitchProduction)
                continue
            }
            let pitches = stave.notes.flatMap(\.pitches).sorted()
            #expect(pitches.count == 2)
            #expect(TheoryCalculator.intervalName(from: pitches[0], to: pitches[1]) == q.correctAnswer, "seed \(seed)")
            #expect(Self.ledgerLines(q) <= 2, "seed \(seed): \(stave.clef) \(pitches.map(\.displayName))")
        }
    }

    @Test("Chord answers match an independent root/inversion analysis of the stave")
    func chordGroundTruth() {
        let romans = [0: "I", 1: "II", 3: "IV", 4: "V"]
        for seed in Self.seeds where seed % 6 < 2 {
            let q = Grade5QuestionGenerator.generate(section: .chordsAndCadences, seed: seed)
            guard let stave = q.stave, let key = stave.keySignature, let chord = stave.notes.first?.pitches else { continue }
            let letters = Set(chord.map { $0.letter.diatonicIndex })
            guard let root = chord.first(where: { r in
                letters == Set([0, 2, 4].map { (r.letter.diatonicIndex + $0) % 7 })
            }) else { Issue.record("not a triad: \(chord)"); continue }
            let bass = chord.min()!
            let interval = ((bass.letter.diatonicIndex - root.letter.diatonicIndex) % 7 + 7) % 7
            let position = [0: "a", 2: "b", 4: "c"][interval] ?? "?"
            let degree = ((root.letter.diatonicIndex - key.tonic.diatonicIndex) % 7 + 7) % 7
            #expect(q.correctAnswer == "\(romans[degree] ?? "?")\(position)", "seed \(seed): \(chord.map(\.displayName)) in \(key.displayName)")
            for p in chord {
                let deg = ((p.letter.diatonicIndex - key.tonic.diatonicIndex) % 7 + 7) % 7 + 1
                let expected = key.accidental(ofDegree: deg, raised: key.mode == .minor && deg == 7 && degree == 4)
                #expect(p.accidental == expected, "seed \(seed): \(p.displayName) in \(key.displayName)")
            }
        }
    }

    @Test("Cadence prompts never reveal the chord progression")
    func cadencePromptsDontLeak() {
        for seed in Self.seeds where seed % 6 == 2 || seed % 6 == 3 {
            let q = Grade5QuestionGenerator.generate(section: .chordsAndCadences, seed: seed)
            #expect(!q.prompt.contains("→") && !q.prompt.contains("V–") && !q.prompt.contains("IV–"), "\(q.prompt)")
            #expect(!q.options.contains { $0.contains("(") }, "\(q.options)")
        }
    }

    @Test("Chromatic options: exactly one obeys the semitone and max-two-letters rules")
    func chromaticRules() {
        func pitches(_ label: String) -> [Pitch]? {
            let names = label.components(separatedBy: " – ")
            guard names.count >= 3 else { return nil }
            var result: [Pitch] = []
            for name in names {
                guard let letter = NoteLetter(rawValue: String(name.prefix(1))) else { return nil }
                let accText = String(name.dropFirst())
                let acc = Accidental.allCases.first { $0.symbol == accText } ?? .natural
                result.append(Pitch(letter: letter, accidental: acc, octave: 4))
            }
            return result
        }
        func valid(_ run: [Pitch], ascending: Bool) -> Bool {
            let expectedStep = ascending ? 1 : 11
            for i in 1..<run.count {
                let diff = ((run[i].midiNumber - run[i - 1].midiNumber) % 12 + 12) % 12
                if diff != expectedStep { return false }
                if i >= 2 && run[i].letter == run[i - 1].letter && run[i].letter == run[i - 2].letter { return false }
            }
            return true
        }
        var checked = 0
        for seed in Self.seeds where seed % 8 == 3 {
            let q = Grade5QuestionGenerator.generate(section: .keysAndScales, seed: seed)
            guard q.atomID == "chromatic:spelling" else { continue }
            checked += 1
            let ascending = !q.prompt.contains("descending")
            let validOptions = q.options.filter { pitches($0).map { valid($0, ascending: ascending) } ?? false }
            #expect(validOptions == [q.correctAnswer], "\(q.prompt) \(q.options)")
        }
        #expect(checked > 10)
    }

    @Test("Simple-time bar completions never answer with a dotted rest")
    func restConventions() {
        for seed in Self.seeds where seed % 8 == 4 {
            let q = Grade5QuestionGenerator.generate(section: .rhythm, seed: seed)
            guard let ts = q.stave?.timeSignature else { continue }
            let compound = ts.numerator % 3 == 0 && ts.numerator > 3
            if !compound && !ts.isIrregular {
                #expect(!q.correctAnswer.hasPrefix("Dotted"), "\(ts.display): \(q.correctAnswer)")
            }
        }
    }

    @Test("Key-signature options all share the mode named in the prompt")
    func keySignatureModes() {
        for grade in ExamGrade.allCases {
            var clefs = Set<Clef>()
            for seed in Self.seeds {
                let q = Grade5QuestionGenerator.generate(section: .keysAndScales, grade: grade, seed: seed)
                guard q.prompt.hasSuffix("has this key signature?") else { continue }
                let mode = q.prompt.contains(" major ") ? "major" : "minor"
                #expect(q.options.allSatisfy { $0.hasSuffix(mode) }, "\(q.prompt) \(q.options)")
                if let clef = q.stave?.clef { clefs.insert(clef) }
            }
            #expect(clefs.contains(.bass), "Grade \(grade.rawValue) key signatures never use the bass clef")
        }
    }

    @Test("Every emitted Grade 5 atom routes back to the same section and atom family")
    func atomRoundTrip() {
        for section in Grade5Section.dashboardOrder {
            for seed in UInt64(1)...UInt64(200) {
                let q = Grade5QuestionGenerator.generate(section: section, seed: seed)
                let routed = Grade5QuestionGenerator.generate(forAtomID: q.atomID, seed: seed &+ 99)
                #expect(routed.section == section, "\(q.atomID) routed to \(routed.section)")
                let family = { (id: String) in id.split(separator: ":").first.map(String.init) ?? "" }
                #expect(family(routed.atomID) == family(q.atomID), "\(q.atomID) → \(routed.atomID)")
            }
        }
    }

    @Test("Every curriculum atom routes to its lesson's section; targeted families hit the exact atom")
    func curriculumAtomsRoute() {
        let exactFamilies: Set<String> = [
            "key_sig", "chord", "chord_minor", "cadence", "cadence_choose", "term", "tuplet", "metre", "grouping",
            "ornament", "satb_voice", "voice_type", "instrument_clef_upper", "instrument_sound", "transpose_instrument",
        ]
        for lesson in CurriculumStore.shared.grade5Lessons {
            for atom in lesson.atoms {
                let q = Grade5QuestionGenerator.generate(forAtomID: atom, seed: 7)
                #expect(q.section == lesson.section, "\(atom) → \(q.section), lesson \(lesson.id) is \(lesson.section)")
                let family = atom.split(separator: ":").first.map(String.init) ?? ""
                if exactFamilies.contains(family) {
                    #expect(q.atomID == atom, "\(atom) → \(q.atomID)")
                }
            }
        }
    }

    @Test("Mock papers contain no duplicate questions and keep the 75-mark geometry")
    func mockPapersUnique() {
        for grade in ExamGrade.allCases {
            for seed in UInt64(1)...UInt64(15) {
                let paper = MockExamPaper.build(grade: grade, seed: seed)
                #expect(paper.totalMarks == 75)
                #expect(Set(paper.questions.map(Self.dedupKey)).count == 75, "G\(grade.rawValue) seed \(seed)")
                #expect(Set(paper.questions.map(\.id)).count == 75)
                #expect(paper.questions.filter { $0.section == .keysAndScales }.count == 15)
            }
        }
    }

    @Test("Each Grade 5 section offers wide variety across seeds")
    func variety() {
        for section in Grade5Section.dashboardOrder {
            let distinct = Set(Self.seeds.map { Self.dedupKey(Grade5QuestionGenerator.generate(section: section, seed: $0)) })
            #expect(distinct.count >= 150, "\(section): \(distinct.count)")
        }
    }

    @Test("Mock exam Music in Context shares one 8-bar two-system score with 10 valid unique questions")
    func mockExamMusicInContextSharesEightBarScore() {
        for grade in ExamGrade.allCases {
            for seed in UInt64(1)...UInt64(10) {
                let paper = MockExamPaper.build(grade: grade, seed: seed)
                let ctxQuestions = paper.questions.filter { $0.section == .musicInContext }
                #expect(ctxQuestions.count == 10, "G\(grade.rawValue) seed \(seed)")
                #expect(Set(ctxQuestions.map(\.prompt)).count == 10, "G\(grade.rawValue) seed \(seed)")
                let scores = Set(ctxQuestions.compactMap(\.stave))
                #expect(scores.count == 1, "G\(grade.rawValue) seed \(seed) had \(scores.count) distinct staves")
                if let shared = ctxQuestions.first?.stave {
                    #expect(shared.barCount == 8, "G\(grade.rawValue) seed \(seed) barCount=\(shared.barCount)")
                    #expect(shared.isMultiSystem, "G\(grade.rawValue) seed \(seed) expected isMultiSystem")
                    #expect(shared.systemBreakBar == 5)
                }
                for q in ctxQuestions {
                    #expect(q.options.count >= 4, "\(q.prompt)")
                    #expect(Set(q.options.map { $0.lowercased() }).count == q.options.count, "\(q.prompt) \(q.options)")
                    #expect(q.options.indices.contains(q.correctIndex), "\(q.prompt)")
                    if let optionStaves = q.optionStaves {
                        #expect(optionStaves.count == q.options.count)
                        #expect(Set(optionStaves).count == optionStaves.count, "\(q.prompt) duplicate option staves")
                    }
                }
            }
        }
    }

    @Test("Music in Context repertoire spans compound, irregular, minor, alto, and tenor with exact bar sums")
    func musicInContextRepertoireAndRandomization() {
        let excerpts = ClassicalRepertoire.excerpts
        #expect(excerpts.count >= 22)
        #expect(excerpts.contains { $0.metreKind == "Compound" })
        #expect(excerpts.contains { $0.metreKind == "Irregular" })
        #expect(excerpts.contains { $0.key.mode == .minor })
        #expect(excerpts.contains { $0.clef == .alto })
        #expect(excerpts.contains { $0.clef == .tenor })

        for ex in excerpts {
            var barSum = 0.0
            let expected = Double(ex.timeSignature.numerator) * (4.0 / Double(ex.timeSignature.denominator))
            var barNum = 1
            for (idx, note) in ex.notes.enumerated() {
                if idx > 0 && note.barlineBefore {
                    #expect(abs(barSum - expected) < 0.001, "\(ex.attribution) bar \(barNum): \(barSum) != \(expected)")
                    barSum = 0
                    barNum += 1
                }
                barSum += note.duration
                for p in note.pitches {
                    let pos = ex.clef.staffPosition(for: p)
                    #expect((-4...12).contains(pos), "\(ex.attribution) \(p.displayName) pos=\(pos) in \(ex.clef)")
                }
            }
            #expect(abs(barSum - expected) < 0.001, "\(ex.attribution) final bar \(barNum): \(barSum) != \(expected)")
        }

        // Procedural passages must vary rest/tie bar placement across seeds rather than fixing Bar 2/3.
        var restBarsSeen = Set<Int>()
        for seed in UInt64(1)...UInt64(40) {
            var rng = SeededRNG(seed: seed)
            let p = ContextPassageBuilder.build(rng: &rng, scope: Grade5QuestionGenerator.ContextScope(), barCount: 4, allowRepertoire: false)
            restBarsSeen.formUnion(p.analysis.restBars)
        }
        #expect(restBarsSeen.count >= 2, "restBarsSeen=\(restBarsSeen)")
    }
}
