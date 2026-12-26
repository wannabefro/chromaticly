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

    @Test("CurriculumStore loads 30 Grade 5 lessons, 28 Grades 1-4 lessons, grade scopes, and expanded terms & signs deck")
    func curriculumStoreDecoding() {
        let store = CurriculumStore.shared
        #expect(store.grade5Lessons.count == 30)
        #expect(store.lessons(for: .grade1).count == 7)
        #expect(store.lessons(for: .grade2).count == 7)
        #expect(store.lessons(for: .grade3).count == 7)
        #expect(store.lessons(for: .grade4).count == 7)
        #expect(store.gradeScope(for: .grade1) != nil)
        #expect(store.gradeScope(for: .grade5) != nil)
        #expect(store.totalGrade5Atoms >= 120)
        #expect(store.prerequisiteEdges.count == 3)
        #expect(store.confusableGroups.count >= 35)
        #expect(store.allTerms.filter { $0.language == "French" }.count >= 20)
        #expect(store.allTerms.filter { $0.language == "German" }.count >= 20)
        #expect(store.allTerms.filter { $0.grade == 3 && $0.category == "signs" }.count >= 4)
        #expect(store.allTerms.filter { $0.grade == 4 && $0.category == "signs" }.count >= 5)
        #expect(store.allTerms.filter { $0.grade == 5 && $0.category == "signs" }.count >= 4)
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
                    if q.atomID.hasPrefix("interval_write:") {
                        #expect(q.interactionMode == .pitchProduction)
                        #expect(ExerciseQuestion.parsePitchClass(q.expectedPitchName ?? q.correctAnswer) != nil)
                    } else {
                        let firstWord = q.correctAnswer.split(separator: " ").first.map(String.init) ?? ""
                        #expect(validIntervalQualities.contains(firstWord))
                    }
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

    @Test("TerminologyStandard localizes UK terms to US terms without touching substrings like baritone")
    func terminologyLocalization() {
        #expect(TerminologyStandard.us.localize("Dotted crotchet rest") == "Dotted quarter rest")
        #expect(TerminologyStandard.us.localize("Which single rest completes this bar of 6/8?") == "Which single rest completes this measure of 6/8?")
        #expect(TerminologyStandard.us.localize("baritone voice and barline in two bars") == "baritone voice and bar line in two measures")
        #expect(TerminologyStandard.us.localize("Four semiquavers equal one crotchet.") == "Four sixteenth notes equal one quarter note.")
        #expect(TerminologyStandard.uk.localize("Dotted crotchet rest") == "Dotted crotchet rest")
    }

    @Test("ExerciseQuestion.applying(terminology: .us) localizes copy and keeps correctIndex intact")
    func questionTerminologyAndBaseExplanation() {
        let q = Grade5QuestionGenerator.generate(forAtomID: "bar_completion:6/8", seed: 4)
        let us = q.applying(terminology: .us)
        #expect(us.correctIndex == q.correctIndex)
        #expect(!us.prompt.localizedCaseInsensitiveContains(" bar "))
        #expect(us.prompt.localizedCaseInsensitiveContains("measure"))
        #expect(!us.options.contains { $0.localizedCaseInsensitiveContains("crotchet") || $0.localizedCaseInsensitiveContains("quaver") })

        let keyQ = Grade5QuestionGenerator.generate(forAtomID: "key_sig:A_major", seed: 1)
        #expect(keyQ.baseExplanation.contains("A major"))
        #expect(!keyQ.baseExplanation.contains("also has"))
    }

    @Test("Grade 5 intervals include keyed staves across seeds")
    func keyedIntervalsPresent() {
        let keyedCount = (UInt64(1)...UInt64(60)).filter { seed in
            Grade5QuestionGenerator.generate(section: .intervals, grade: .grade5, seed: seed).stave?.keySignature != nil
        }.count
        #expect(keyedCount > 10)
    }

    @Test("Cadence diagnostic highlights chord 1 for perfect/plagal and chord 2 for imperfect")
    func cadenceDiagnosticHighlight() {
        let plagal = Grade5QuestionGenerator.generate(forAtomID: "cadence:plagal", seed: 1)
        #expect(plagal.diagnosticsByOption.values.first?.highlightNoteIndex == 0)
        if let perfectIdx = plagal.options.firstIndex(of: "Perfect cadence") {
            #expect(plagal.diagnostic(forSelectedIndex: perfectIdx)?.deterministicExplanation.contains("first chord") == true)
        }
        let imperfect = Grade5QuestionGenerator.generate(forAtomID: "cadence:imperfect", seed: 1)
        #expect(imperfect.diagnosticsByOption.values.first?.highlightNoteIndex == 1)
    }

    @Test("parsePitchClass handles bare, Unicode, ASCII, and double accidentals and rejects invalid text")
    func pitchClassParsing() {
        #expect(ExerciseQuestion.parsePitchClass("G")?.letter == .g)
        #expect(ExerciseQuestion.parsePitchClass("G")?.accidental == .natural)
        #expect(ExerciseQuestion.parsePitchClass("G♮")?.accidental == .natural)
        #expect(ExerciseQuestion.parsePitchClass("C♯")?.accidental == .sharp)
        #expect(ExerciseQuestion.parsePitchClass("C#")?.accidental == .sharp)
        #expect(ExerciseQuestion.parsePitchClass("B♭")?.accidental == .flat)
        #expect(ExerciseQuestion.parsePitchClass("Bb")?.accidental == .flat)
        #expect(ExerciseQuestion.parsePitchClass("C𝄪")?.accidental == .doubleSharp)
        #expect(ExerciseQuestion.parsePitchClass("E𝄫")?.accidental == .doubleFlat)
        #expect(ExerciseQuestion.parsePitchClass("Perfect 5th") == nil)
        #expect(ExerciseQuestion.parsePitchClass("") == nil)
    }

    @Test("Single-note and clef-transposition generators emit tactile pitch/stave modes")
    func interactiveModesWired() {
        let noteQ = Grade5QuestionGenerator.generate(forAtomID: "note_read:tenor:C4", seed: 2)
        #expect(noteQ.interactionMode == .pitchProduction)
        #expect(noteQ.expectedPitchName != nil)
        if let parsed = ExerciseQuestion.parsePitchClass(noteQ.expectedPitchName!) {
            #expect(noteQ.matchesPitch(letter: parsed.letter, accidental: parsed.accidental))
        }

        let enharmQ = Grade5QuestionGenerator.generate(forAtomID: "enharmonic:Cx", seed: 5)
        #expect(enharmQ.interactionMode == .pitchProduction)
        #expect(enharmQ.expectedPitchName != nil)

        let transQ = Grade5QuestionGenerator.generate(forAtomID: "transpose_instrument:bb", seed: 3)
        #expect(transQ.interactionMode == .pitchProduction)
        #expect(transQ.expectedPitchName != nil)

        let clefTransQ = Grade5QuestionGenerator.generate(forAtomID: "transpose:clef", seed: 7)
        #expect(clefTransQ.interactionMode == .staveNotePlacement)
        if let target = clefTransQ.staveNoteTarget {
            #expect(clefTransQ.optionIndex(matchingStaffPosition: target.expectedStaffPosition) == clefTransQ.correctIndex)
        } else {
            Issue.record("Expected staveNoteTarget on transpose:clef question")
        }
    }

    @Test("optionStaves shuffles in lockstep and grand-staff secondaryNotes reports playable audio")
    func optionStavesAndGrandStaffAudio() {
        let sCorrect = StaveScore(clef: .treble, notes: [StaveNote(pitches: [.middleC], duration: 4)])
        let s1 = StaveScore(clef: .bass, notes: [StaveNote(pitches: [.middleC], duration: 4)])
        let s2 = StaveScore(clef: .alto, notes: [StaveNote(pitches: [.middleC], duration: 4)])
        let s3 = StaveScore(clef: .tenor, notes: [StaveNote(pitches: [.middleC], duration: 4)])
        var rng = SeededRNG(seed: 42)
        let q = QuestionFactory.make(
            id: "test_staves",
            section: .rhythm,
            atomID: "beaming:4/4",
            prompt: "Pick the stave",
            stave: nil,
            correct: "Option A",
            distractors: ["Option B", "Option C", "Option D"],
            rng: &rng,
            feedback: .init(category: .irregularBeaming, explanation: "e", socratic: "s", chips: []),
            reason: nil,
            correctStave: sCorrect,
            distractorStaves: [s1, s2, s3]
        )
        #expect(q.optionStaves?.count == 4)
        #expect(q.optionStaves?[q.correctIndex] == sCorrect)
        #expect(q.retagged(id: "r", atomID: "a").optionStaves == q.optionStaves)
        #expect(q.applying(terminology: .us).optionStaves == q.optionStaves)

        let bassOnly = StaveScore(
            clef: .treble,
            notes: [],
            secondaryClef: .bass,
            secondaryNotes: [StaveNote(pitches: [.middleC], duration: 4)]
        )
        #expect(bassOnly.hasPlayableAudio)
    }

    @Test("Every new Tier 1-2 Grade 5 generator family emits valid questions and visual staves")
    func newGrade5GeneratorFamilies() {
        let atoms: [String] = [
            "beaming:4/4", "barlines:5/8", "values_g5:breve",
            "transpose_melody:M2", "pitch_compare:tenor_bass",
            "key_sig_layout:tenor", "key_deduce:E_major", "scale_visual:F#_minor",
            "interval_write:5", "chord_4part:I:b", "cadence_melody:cadential64",
            "context:true_false:5", "context:rhythm_compare:5", "context:bar_feature:5",
        ]
        for atom in atoms {
            let q = Grade5QuestionGenerator.generate(forAtomID: atom, seed: 11)
            #expect(q.options.count == 4, "\(atom): \(q.options)")
            #expect(Set(q.options.map { $0.lowercased() }).count == 4, "\(atom)")
            if atom.hasPrefix("beaming:") || atom.hasPrefix("transpose_melody:") || atom.hasPrefix("key_sig_layout:") {
                #expect(q.optionStaves?.count == 4, "\(atom) missing 4 optionStaves")
            }
            if atom.hasPrefix("pitch_compare:") || atom.hasPrefix("chord_4part:") {
                #expect(q.stave?.secondaryNotes != nil, "\(atom) missing secondaryNotes")
            }
            if atom.hasPrefix("interval_write:") || atom.hasPrefix("scale_visual:") {
                #expect(q.interactionMode == .pitchProduction, "\(atom) expected pitchProduction")
            }
        }
    }

    @Test("Every Grades 1-4 lesson atom routes cleanly to its lesson section")
    func grades1To4LessonAtomsRoute() {
        for grade in [ExamGrade.grade1, .grade2, .grade3, .grade4] {
            for lesson in CurriculumStore.shared.lessons(for: grade) {
                for atom in lesson.atoms {
                    let q = Grade5QuestionGenerator.generate(forAtomID: atom, grade: grade, seed: 7)
                    #expect(q.section == lesson.section, "G\(grade.rawValue) \(atom) → \(q.section) != \(lesson.section)")
                    #expect(q.atomID.hasPrefix("g\(grade.rawValue):"), "G\(grade.rawValue) \(atom) missing prefix: \(q.atomID)")
                }
            }
        }
    }

    @Test("All curated public-domain ClassicalRepertoire excerpts are valid and stay within 2 ledger lines")
    func classicalRepertoireValidity() {
        #expect(ClassicalRepertoire.excerpts.count == 22)
        for ex in ClassicalRepertoire.excerpts {
            #expect(ex.notes.count >= 8, "\(ex.attribution)")
            #expect(ex.notes.filter(\.barlineBefore).count == 3, "\(ex.attribution) should have 4 bars")
            for note in ex.notes where !note.isRest {
                for p in note.pitches {
                    let pos = ex.clef.staffPosition(for: p)
                    let ledger = pos < 0 ? (-pos) / 2 : (pos > 8 ? (pos - 8) / 2 : 0)
                    #expect(ledger <= 2, "\(ex.attribution): \(p.displayName) has \(ledger) ledger lines in \(ex.clef)")
                }
            }
        }
    }

    @Test("barlinePlacement covers Before B, Before C, and Before D across seeds")
    func barlinePlacementVariety() {
        var answers = Set<String>()
        for seed: UInt64 in 1...40 {
            let q = Grade5QuestionGenerator.generate(forAtomID: "barlines:5/8", grade: .grade5, seed: seed)
            answers.insert(q.correctAnswer)
        }
        for seed: UInt64 in 1...40 {
            let q = Grade5QuestionGenerator.generate(forAtomID: "barlines:3/4", grade: .grade5, seed: seed)
            answers.insert(q.correctAnswer)
        }
        #expect(answers.contains("Before B"))
        #expect(answers.contains("Before C"))
        #expect(answers.contains("Before D"))
    }

    @Test("musicInContext Kind 7 matches stave term and Kind 10 uses correct grammar")
    func musicInContextTermAndGrammar() {
        var checkedKind7 = false
        for seed: UInt64 in 0..<240 {
            let q = Grade5QuestionGenerator.generate(section: .musicInContext, grade: .grade5, seed: seed)
            if q.atomID == "context:dynamic_term:5", let tempo = q.stave?.tempoText {
                #expect(q.prompt.contains("\"\(tempo)\""), "Prompt mismatch: \(q.prompt) vs \(tempo)")
                checkedKind7 = true
            } else if q.atomID == "context:bar_feature:5" {
                #expect(!q.prompt.contains("does two tied notes"), "Grammar error: \(q.prompt)")
            }
        }
        #expect(checkedKind7)
    }

    @Test("Terms deck confusables, deduplication, German count, and Italian pedal terms are valid")
    func termsDeckAuditInvariants() {
        let store = CurriculumStore.shared
        let allSlugs = Set(store.allTerms.map(\.slug))
        for group in store.confusableGroups {
            for slug in group {
                #expect(allSlugs.contains(slug), "Unknown confusable slug: \(slug)")
            }
        }
        let eightVa = store.allTerms.filter { $0.term == "8va" }
        #expect(eightVa.count == 1)
        let ds = store.allTerms.filter { $0.term == "D.S." }
        #expect(ds.isEmpty)
        let g5German = store.allTerms.filter { $0.grade == 5 && $0.language == "German" }
        #expect(g5German.count == 24)
        for pedalTerm in ["una corda", "tre corde"] {
            let matches = store.allTerms.filter { $0.term == pedalTerm }
            #expect(matches.count == 1)
            #expect(matches[0].category == "other")
            #expect(matches[0].language == "Italian")
        }
    }

    @Test("All lessons stamp their grade, support cumulative browsing, and use Unicode accidentals")
    func guidesAuditInvariants() {
        let store = CurriculumStore.shared
        #expect(store.cumulativeLessons(upTo: .grade5).count == 58)
        #expect(store.availableGrades(upTo: .grade3) == [.grade3, .grade2, .grade1])

        let forbiddenASCII = ["F# ", "Gb ", "D# ", "Eb ", "Cx"]
        let forbiddenMeta = ["this syllabus asks for", "nothing else in the course", "Examiners write", "Four speeds and two moods", "Two quick examples", "Worked example —", "Worked examples:"]
        for grade in ExamGrade.allCases {
            for lesson in store.lessons(for: grade) {
                #expect(lesson.grade == grade, "\(lesson.id) stamped with wrong grade \(lesson.grade)")
                let bodyWords = lesson.teach.concept.body.split { $0.isWhitespace }.count
                #expect(bodyWords >= 45, "\(lesson.id) concept.body is too short (\(bodyWords) words)")
                let prose = ([lesson.title, lesson.teach.concept.title, lesson.teach.concept.body, lesson.teach.smartTip, lesson.teach.didYouKnow ?? ""] + lesson.teach.objectives).joined(separator: " ")
                for bad in forbiddenASCII {
                    #expect(!prose.contains(bad), "\(lesson.id) contains ASCII '\(bad)'")
                }
                for meta in forbiddenMeta {
                    #expect(!prose.contains(meta), "\(lesson.id) contains internal meta-talk '\(meta)'")
                }
                if prose.lowercased().contains("tenor") {
                    #expect(!prose.lowercased().contains("bottom space"), "\(lesson.id) claims tenor-clef F♯ starts on bottom space")
                }
            }
        }
        #expect(TerminologyStandard.us.localize("first-time bar") == "first ending")
        #expect(TerminologyStandard.us.localize("second-time bar") == "second ending")
        #expect(TerminologyStandard.us.localize("whole-bar rest") == "whole-measure rest")
        #expect(TerminologyStandard.us.localize("1st & 2nd time bars") == "1st & 2nd endings")
        #expect(TerminologyStandard.us.localize("Read the stave") == "Read the staff")

        let leakedUK = ["crotchet", "minim", "quaver", "semibreve", "barline", "stave"]
        for grade in ExamGrade.allCases {
            for lesson in store.lessons(for: grade) {
                let usText = TerminologyStandard.us.localize(
                    ([lesson.title, lesson.teach.concept.title, lesson.teach.concept.body, lesson.teach.smartTip, lesson.teach.didYouKnow ?? ""] + lesson.teach.objectives).joined(separator: " ")
                ).lowercased().replacingOccurrences(of: "staves", with: "")
                for word in leakedUK {
                    #expect(!usText.contains(word), "\(lesson.id) leaked UK word '\(word)' in US mode")
                }
            }
        }
    }

    @Test("Every Study Guide provides 2+ bespoke playable staves and scale guides show full 8-note scales")
    func studyGuideExamplesValidity() {
        let store = CurriculumStore.shared
        let scaleGuideIDs: Set<String> = [
            "g1-keys-scales", "g2-keys-scales", "g3-keys-scales", "g4-keys-scales",
            "major-keys-5", "major-scales-5", "minor-keys-5", "minor-scales-5",
        ]
        for lesson in store.cumulativeLessons(upTo: .grade5) {
            let examples = StudyGuideExamples.examples(for: lesson)
            #expect(examples.count >= 2, "\(lesson.id) has fewer than 2 visual examples")
            for ex in examples {
                #expect(!ex.title.isEmpty && !ex.caption.isEmpty && !ex.takeaway.isEmpty)
                #expect(!ex.stave.notes.isEmpty, "\(lesson.id)/\(ex.id) has empty stave notes")
                let prose = "\(ex.title) \(ex.caption) \(ex.takeaway)"
                for bad in ["F# ", "Gb ", "D# ", "Eb ", "Cx"] {
                    #expect(!prose.contains(bad), "\(ex.id) contains ASCII '\(bad)'")
                }
            }
            if scaleGuideIDs.contains(lesson.id) {
                #expect(examples.contains { $0.stave.notes.count == 8 }, "\(lesson.id) missing full 8-note engraved scale")
            }
        }
    }

    @Test("Grade 4 note_read atoms respect explicitly requested treble and bass clefs")
    func grade4NoteReadRespectsClef() {
        let treble = Grade5QuestionGenerator.generate(forAtomID: "g4:note_read:treble:G4", grade: .grade4, seed: 1)
        let bass = Grade5QuestionGenerator.generate(forAtomID: "g4:note_read:bass:F3", grade: .grade4, seed: 1)
        #expect(treble.stave?.clef == .treble)
        #expect(bass.stave?.clef == .bass)
    }

    @Test("Visual stave choice option labels contain no answer spoilers")
    func visualStaveChoiceLabelsNoSpoilers() {
        let banned = ["canonical", "exact transposition", "correct ", "trap"]
        for atom in ["key_sig_layout:tenor", "transpose_melody:M2_up", "beaming:4/4"] {
            let q = Grade5QuestionGenerator.generate(forAtomID: atom, grade: .grade5, seed: 3)
            #expect(q.optionStaves?.count == 4, "\(atom)")
            for opt in q.options {
                let lower = opt.lowercased()
                for word in banned {
                    #expect(!lower.contains(word), "\(atom) option '\(opt)' contains '\(word)'")
                }
            }
        }
    }

    @Test("barCompletion, chromatic spelling, and ornament realization emit engraved optionStaves")
    func visualOptionStavesUpgrades() {
        let barQ = Grade5QuestionGenerator.generate(forAtomID: "bar_completion:6/8", grade: .grade5, seed: 4)
        #expect(barQ.optionStaves?.count == 4)
        for stave in barQ.optionStaves ?? [] {
            #expect(stave.notes.count == 1 && stave.notes[0].isRest)
        }

        let chromQ = Grade5QuestionGenerator.generate(forAtomID: "chromatic:spelling", grade: .grade5, seed: 3)
        #expect(chromQ.optionStaves?.count == 4)
        for stave in chromQ.optionStaves ?? [] {
            #expect(stave.notes.count == 4)
        }

        var sawOrnamentOptionStaves = false
        for seed: UInt64 in 1...30 {
            let ornQ = Grade5QuestionGenerator.generate(forAtomID: "ornament:trill:written_to_sign", grade: .grade5, seed: seed)
            if let optionStaves = ornQ.optionStaves {
                #expect(optionStaves.count == 4)
                for stave in optionStaves {
                    #expect(stave.notes.first?.ornament != nil)
                }
                sawOrnamentOptionStaves = true
            }
        }
        #expect(sawOrnamentOptionStaves)

        for slug in ["staccato_dot", "pause", "tie"] {
            let signQ = Grade5QuestionGenerator.generate(forAtomID: "term:\(slug)", grade: .grade1, seed: 2)
            #expect(signQ.stave != nil, "Missing engraved stave for sign \(slug)")
            #expect(signQ.prompt == "What does this sign tell the performer?")
        }
    }

    @Test("US localization preserves alla breve, fixes articles, parentheticals, and compound beats")
    func usLocalizationCopyAuditFixes() {
        #expect(TerminologyStandard.us.localize("alla breve") == "alla breve")
        #expect(TerminologyStandard.us.localize("A breve (double whole note)") == "A double whole note")
        #expect(TerminologyStandard.us.localize("demisemiquavers (32nd notes)") == "thirty-second notes")
        #expect(TerminologyStandard.us.localize("a quaver beat") == "an eighth-note beat")
        #expect(TerminologyStandard.us.localize("3 crotchet beats") == "3 quarter-note beats")
        #expect(TerminologyStandard.us.localize("A quaver rest") == "An eighth rest")
        #expect(TerminologyStandard.us.localize("minim-beat") == "half-note-beat")
    }

    @Test("context:key:5 never asks about a passage claiming tonic end when final note is not tonic")
    func contextKeyEndsOnTonicAccuracy() {
        for seed: UInt64 in 1...120 {
            let q = Grade5QuestionGenerator.generate(forAtomID: "context:key:5", grade: .grade5, seed: seed)
            if q.prompt.contains("ends on the tonic"),
               let stave = q.stave,
               let key = stave.keySignature,
               let last = stave.notes.last {
                #expect(!last.isRest, "seed \(seed): rest ending should not claim tonic end")
                #expect(last.pitches.last?.pitchClassName == key.tonicName, "seed \(seed): \(last.pitches.last?.pitchClassName ?? "nil") != \(key.tonicName)")
            }
        }
    }

    @Test("Every Grade 1–5 study guide has a bespoke playable Exam Tip visual stave")
    func examTipVisualExamplesInvariants() {
        let lessons = CurriculumStore.shared.cumulativeLessons(upTo: .grade5)
        #expect(lessons.count == 58)

        var seenIDs = Set<String>()
        let forbiddenASCII = ["F# ", "Gb ", "D# ", "Eb ", "Cx"]
        let leakedUK = ["crotchet", "minim", "quaver", "semibreve", "barline", "stave"]

        for lesson in lessons {
            let tip = StudyGuideExamples.tipExample(for: lesson)
            #expect(seenIDs.insert(tip.id).inserted, "Duplicate tip example id: \(tip.id)")
            #expect(tip.id.hasPrefix("tip-"), "\(lesson.id) fell through to non-tip example \(tip.id)")
            #expect(!tip.caption.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(lesson.id) missing tip caption")
            #expect(!tip.takeaway.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(lesson.id) missing tip takeaway")
            #expect(!tip.stave.notes.isEmpty, "\(lesson.id) tip stave has no notes")
            #expect(tip.stave.hasPlayableAudio, "\(lesson.id) tip stave has no playable audio")

            let rawText = [tip.title, tip.caption, tip.takeaway].joined(separator: " ")
            for bad in forbiddenASCII {
                #expect(!rawText.contains(bad), "\(lesson.id) tip contains ASCII '\(bad)'")
            }

            let usText = TerminologyStandard.us.localize(tip.caption + " " + tip.takeaway)
                .lowercased()
                .replacingOccurrences(of: "staves", with: "")
            for uk in leakedUK {
                #expect(!usText.contains(uk), "\(lesson.id) tip leaked UK word '\(uk)' in US mode: \(usText)")
            }
        }
    }
}
