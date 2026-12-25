import Foundation
import Testing
@testable import CoachingEngine
@testable import MusicTheoryCore

@Suite("CoachingEngine")
struct CoachingEngineTests {
    @Test("CoachingEngine always returns grounded prompt and reasoning chips")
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
        #expect(response.headline == "Take a closer look")
        #expect(!response.prompt.isEmpty)
        #expect(response.chips == payload.reasoningChips)
    }
}
