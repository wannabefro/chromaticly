import Foundation
import Testing
@testable import NotationKit
@testable import MusicTheoryCore

@Suite("NotationKit")
struct NotationKitTests {
    @Test("Clef staff positions place Middle C on line 3 for Alto and line 4 for Tenor")
    func middleCPlacement() {
        #expect(Clef.alto.staffPosition(for: .middleC) == 4)  // 3rd line (0,2,4,6,8)
        #expect(Clef.tenor.staffPosition(for: .middleC) == 6) // 4th line (0,2,4,6,8)
        #expect(Clef.treble.staffPosition(for: .middleC) == -2) // 1 ledger line below
        #expect(Clef.bass.staffPosition(for: .middleC) == 10)   // 1 ledger line above
    }
}
