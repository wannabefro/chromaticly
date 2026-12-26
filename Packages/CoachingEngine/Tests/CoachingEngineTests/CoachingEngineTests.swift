import Foundation
import Testing
@testable import CoachingEngine
@testable import MusicTheoryCore

@Suite("CoachingEngine")
struct CoachingEngineTests {
    @Test("CoachingEngine returns tailored conservatory headline, grounded prompt, and chips")
    func groundedCoachingFallback() async {
        let payload = DiagnosticPayload(
            errorCategory: .keySignatureOmission,
            section: .intervals,
            expectedAnswer: "Augmented 4th",
            submittedAnswer: "Perfect 4th",
            deterministicExplanation: "The key signature makes B into B♭.",
            socraticPrompt: "Count carefully from the bottom note—does the key signature alter that B?",
            reasoningChips: ["Check the key signature", "Count semitones from B♭", "Walk me through it"],
            highlightKeySigIndex: 0
        )

        let engine = CoachingEngine()
        let response = await engine.coach(for: payload)
        #expect(response.headline == "Check the key signature")
        #expect(!response.prompt.isEmpty)
        #expect(response.chips == payload.reasoningChips)
        #expect(SocraticSpoilerGuard.isSafe(response.prompt, for: payload))

        let walk = await engine.followUp(chip: "Walk me through it", for: payload)
        #expect(walk == payload.deterministicExplanation)
        let hintFollowUp = await engine.followUp(chip: "Check the key signature", for: payload)
        #expect(hintFollowUp.contains(payload.deterministicExplanation))
    }

    @Test("Every ErrorCategory has a distinct calm Tier 3 template and spoiler-free prompt")
    func allErrorCategoriesHaveDistinctTemplates() async {
        let categories: [ErrorCategory] = [
            .keySignatureOmission,
            .clefMisread,
            .enharmonicMisspelling,
            .compoundIntervalArithmetic,
            .transpositionDirection,
            .chordInversionConfusion,
            .irregularBeaming,
            .termConfusion,
            .cadenceMisidentification,
        ]
        var headlines = Set<String>()
        var stepChecks = Set<String>()
        let engine = CoachingEngine()

        for category in categories {
            let tpl = DeterministicCoachingTemplates.template(for: category)
            #expect(!tpl.headline.isEmpty)
            #expect(!tpl.stepCheck.isEmpty)
            headlines.insert(tpl.headline)
            stepChecks.insert(tpl.stepCheck)

            let payload = DiagnosticPayload(
                errorCategory: category,
                section: .intervals,
                expectedAnswer: "Minor 10th",
                submittedAnswer: "Major 10th",
                deterministicExplanation: "Check the accidental carefully.",
                socraticPrompt: "",
                reasoningChips: ["Walk me through it"]
            )
            let deterministic = DeterministicCoachingTemplates.prompt(for: payload)
            #expect(deterministic == tpl.stepCheck)
            #expect(SocraticSpoilerGuard.isSafe(deterministic, for: payload))

            let response = await engine.coach(for: payload)
            #expect(response.headline == tpl.headline)
            if !response.usedAppleIntelligence {
                #expect(response.prompt == tpl.stepCheck)
            }
            #expect(!response.prompt.isEmpty)
            #expect(SocraticSpoilerGuard.isSafe(response.prompt, for: payload))
        }
        #expect(headlines.count == categories.count)
        #expect(stepChecks.count == categories.count)
    }

    @Test("SocraticSpoilerGuard rejects real-world D# melodic minor leak and variants")
    func rejectsRealWorldLeak() {
        let diag = DiagnosticPayload(
            errorCategory: .keySignatureOmission,
            section: .keysAndScales,
            expectedAnswer: "C♯ and B♮",
            submittedAnswer: "C𝄪 and B♮",
            deterministicExplanation: "Descending melodic minor reverts to the key signature.",
            socraticPrompt: "Start from the key signature of D♯ minor, then decide which degrees this form of the minor scale raises.",
            reasoningChips: ["Check the key signature", "Walk me through it"]
        )
        let prompt = "In D♯ melodic minor descending, how are the 7th and 6th degrees written?"

        let leaked = "Notice how the 7th note leans toward C♯, and the 6th note naturally includes B♮—do these guide you toward the right choices?"
        #expect(SocraticSpoilerGuard.isSafe(leaked, for: diag, questionPrompt: prompt) == false)

        let asciiLeak = "Look closely at C# and B natural in this key."
        #expect(SocraticSpoilerGuard.isSafe(asciiLeak, for: diag, questionPrompt: prompt) == false)

        let partialLeak = "Check whether the 7th degree matches C♯."
        #expect(SocraticSpoilerGuard.isSafe(partialLeak, for: diag, questionPrompt: prompt) == false)

        let unintroducedAccidental = "Compare this against F♯ and G♭ in the key signature."
        #expect(SocraticSpoilerGuard.isSafe(unintroducedAccidental, for: diag, questionPrompt: prompt) == false)

        let safe = "Think about D♯ minor and whether melodic minor raises the 6th and 7th degrees going down."
        #expect(SocraticSpoilerGuard.isSafe(safe, for: diag, questionPrompt: prompt) == true)

        let fallback = SocraticSpoilerGuard.sanitizedOrFallback(leaked, for: diag, questionPrompt: prompt)
        #expect(fallback.usedCandidate == false)
        #expect(fallback.prompt == diag.socraticPrompt)
    }

    @Test("SocraticSpoilerGuard rejects dynamic markings, spaced Roman numerals, smart-quoted lead-ins, and strict clue leaks")
    func rejectsExtendedSpoilerClasses() {
        let intervalDiag = DiagnosticPayload(
            errorCategory: .compoundIntervalArithmetic,
            section: .intervals,
            expectedAnswer: "Augmented 4th",
            submittedAnswer: "Perfect 4th",
            deterministicExplanation: "6 semitones over 4 letters.",
            socraticPrompt: "Count letter names first, then count semitones.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe("An augmented interval spans an extra semitone.", for: intervalDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("It’s a classic tritone here.", for: intervalDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("The answer is right in front of you.", for: intervalDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("", for: intervalDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe(String(repeating: "a", count: 241), for: intervalDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe(String(repeating: "a", count: 240), for: intervalDiag) == true)
        #expect(SocraticSpoilerGuard.isSafe("Count carefully. Check the bottom note. Check the top note. Count semitones.", for: intervalDiag) == false)

        let dynamicDiag = DiagnosticPayload(
            errorCategory: .termConfusion,
            section: .termsAndSigns,
            expectedAnswer: "pp",
            submittedAnswer: "mf",
            deterministicExplanation: "pp means very quiet.",
            socraticPrompt: "Compare the number of letters under the stave.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe("Notice the pp printed beneath the notes.", for: dynamicDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("Look closely at the dynamic letters beneath the notes.", for: dynamicDiag) == true)

        let inversionDiag = DiagnosticPayload(
            errorCategory: .chordInversionConfusion,
            section: .chordsAndCadences,
            expectedAnswer: "Ib",
            submittedAnswer: "Ia",
            deterministicExplanation: "First inversion puts the 3rd in the bass.",
            socraticPrompt: "Check which chord tone sits in the bass.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe("Could this be chord I b?", for: inversionDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("Could this be chord Ib?", for: inversionDiag) == false)

        // allowClueContext: false catches a leak even if it appeared inside socraticPrompt itself.
        let leakyClueDiag = DiagnosticPayload(
            errorCategory: .cadenceMisidentification,
            section: .chordsAndCadences,
            expectedAnswer: "Plagal",
            submittedAnswer: "Perfect",
            deterministicExplanation: "IV to I is plagal.",
            socraticPrompt: "Notice the plagal feel of the final chords.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe(leakyClueDiag.socraticPrompt, for: leakyClueDiag, questionPrompt: "Name this cadence.", allowClueContext: false) == false)

        let cadenceDiag = DiagnosticPayload(
            errorCategory: .cadenceMisidentification,
            section: .chordsAndCadences,
            expectedAnswer: "Perfect",
            submittedAnswer: "Plagal",
            deterministicExplanation: "V to I is perfect.",
            socraticPrompt: "Check which chord moves to the tonic.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe("Does this sound like a perfect resolution?", for: cadenceDiag) == false)

        let groupingDiag = DiagnosticPayload(
            errorCategory: .irregularBeaming,
            section: .rhythm,
            expectedAnswer: "3 + 2",
            submittedAnswer: "2 + 3",
            deterministicExplanation: "Beamed as 3 then 2.",
            socraticPrompt: "Check how the beam groups the quavers.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe("Try counting it as 3+2 beats.", for: groupingDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("Try counting it as 3 + 2 beats.", for: groupingDiag) == false)

        let letterDiag = DiagnosticPayload(
            errorCategory: .clefMisread,
            section: .pitchAndTransposition,
            expectedAnswer: "G",
            submittedAnswer: "F",
            deterministicExplanation: "The anchor line fixes it as G.",
            socraticPrompt: "Check the clef anchor line first.",
            reasoningChips: []
        )
        #expect(SocraticSpoilerGuard.isSafe("Count up carefully to see if the note is G.", for: letterDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("Consider the letter G on the stave.", for: letterDiag) == false)
        #expect(SocraticSpoilerGuard.isSafe("Check the anchor line and count each step carefully.", for: letterDiag) == true)
    }

    @Test("All generated Tier-3 Socratic prompts across Grades 1-5 pass SocraticSpoilerGuard")
    func tier3CorpusPassesGuard() {
        var checked = 0
        for grade in ExamGrade.allCases {
            let seeds: [UInt64] = grade == .grade5 ? Array(1...18) : [1, 2, 3, 4]
            for section in Grade5Section.dashboardOrder {
                for seed in seeds {
                    let q = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: seed)
                    for diag in q.diagnosticsByOption.values {
                        checked += 1
                        let ok = SocraticSpoilerGuard.isSafe(
                            diag.socraticPrompt,
                            for: diag,
                            questionPrompt: q.prompt
                        )
                        #expect(
                            ok,
                            "Tier-3 spoiler fail G\(grade.rawValue) \(section.rawValue) seed=\(seed) answer='\(diag.expectedAnswer)' prompt='\(q.prompt)' socratic='\(diag.socraticPrompt)'"
                        )
                    }
                }
            }
        }
        #expect(checked >= 150)
    }
}
