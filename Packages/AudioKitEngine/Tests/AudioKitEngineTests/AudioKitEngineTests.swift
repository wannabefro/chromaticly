import Foundation
import Testing
@testable import AudioKitEngine
@testable import MusicTheoryCore

@Suite("AudioKitEngine")
struct AudioKitEngineTests {
    @Test("AudioTheoryPlayer initializes on MainActor")
    @MainActor
    func playerExists() {
        let player = AudioTheoryPlayer.shared
        #expect(player === AudioTheoryPlayer.shared)
    }
}
