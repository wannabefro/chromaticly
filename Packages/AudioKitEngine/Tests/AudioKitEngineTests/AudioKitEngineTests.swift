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

    @Test("SoundFont resource resolves and is non-empty")
    @MainActor
    func soundFontResourceExists() throws {
        let url = try #require(AudioTheoryPlayer.soundFontURL)
        let values = try url.resourceValues(forKeys: [.fileSizeKey])
        let fileSize = try #require(values.fileSize)
        #expect(fileSize > 1_000_000)
    }

    @Test("Audio graph keeps both sampler and fallback connected via inputMixer")
    @MainActor
    func audioGraphConnectsBothSamplerAndFallback() {
        let player = AudioTheoryPlayer()
        player.configureIfNeeded()
        #expect(player.debugSamplerOutputConnectionCount > 0)
        #expect(player.debugFallbackOutputConnectionCount > 0)
        #expect(player.debugInputMixerOutputConnectionCount > 0)
        #expect(player.debugReverbOutputConnectionCount > 0)
        player.stop()
    }

    @Test("Sampler loads GeneralUser-GS SoundFont and renders audible PCM")
    @MainActor
    func samplerLoadsSoundFontAndRendersAudiblePCM() throws {
        let pianoPeak = try AudioTheoryPlayer.renderOfflinePeak(midiNote: 60, program: 0)
        #expect(pianoPeak > 0.01)

        let clarinetPeak = try AudioTheoryPlayer.renderOfflinePeak(midiNote: 64, program: 71)
        #expect(clarinetPeak > 0.01)
    }

    @Test("play and stop clean up scheduled work on single and grand-staff scores")
    @MainActor
    func playAndStopCleanUpScheduledWork() {
        let player = AudioTheoryPlayer()
        let singleScore = StaveScore(
            clef: .treble,
            notes: [StaveNote(pitches: [.middleC], duration: 1.0)],
            tempoBPM: 80
        )
        player.play(score: singleScore)
        player.stop()
        #expect(player.debugPendingWorkItemCount == 0)

        let grandScore = StaveScore(
            clef: .treble,
            notes: [StaveNote(pitches: [Pitch(letter: .g, octave: 4), Pitch(letter: .c, octave: 5)], duration: 1.0)],
            tempoBPM: 80,
            secondaryClef: .bass,
            secondaryNotes: [StaveNote(pitches: [Pitch(letter: .c, octave: 3)], duration: 1.0)],
            grandStaffBrace: true
        )
        player.play(score: grandScore)
        player.stop()
        #expect(player.debugPendingWorkItemCount == 0)
    }

    @Test("playMetrePulse schedules and cleans up audible ticks")
    @MainActor
    func playMetrePulseSchedulesCleanly() {
        let player = AudioTheoryPlayer()
        player.playMetrePulse(grouping: [3, 2], beatDuration: 0.3)
        player.stop()
        #expect(player.debugPendingWorkItemCount == 0)
    }
}
