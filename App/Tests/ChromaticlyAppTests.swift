import Foundation
import Testing
@testable import Chromaticly
@testable import MusicTheoryCore
@testable import StudyEngine

@Suite("ChromaticlyAppTests")
struct ChromaticlyAppTests {
    @Test("AppState starts empty without demo fixtures and updates readiness on review")
    @MainActor
    func emptyInitialStateAndReviewUpdate() {
        UserDefaults.standard.removeObject(forKey: "chromaticly.cardStates")
        let state = AppState()
        #expect(state.readiness.projectedTotal == 0)

        let q = Grade5QuestionGenerator.generate(section: .keysAndScales, seed: 1)
        state.recordAnswer(question: q, wasCorrect: true)
        #expect(state.readiness.projectedTotal > 0)
        #expect(state.readiness.projectedTotal < 5)
    }
}
