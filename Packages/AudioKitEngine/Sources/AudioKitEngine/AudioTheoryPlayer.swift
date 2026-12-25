import AVFoundation
import CoreHaptics
import Foundation
import MusicTheoryCore

/// Offline multi-timbre audio playback using AVAudioEngine + expressive harmonic synthesis,
/// plus CoreHaptics irregular-metre accent pulse feedback.
@MainActor
public final class AudioTheoryPlayer {
    public static let shared = AudioTheoryPlayer()

    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private var hapticEngine: CHHapticEngine?
    private let sampleRate: Double = 44100.0
    private var isEngineConfigured = false

    private init() {}

    private func configureIfNeeded() {
        guard !isEngineConfigured else { return }
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        try? engine.start()
        isEngineConfigured = true
    }

    public func play(score: StaveScore) {
        guard !score.notes.isEmpty else { return }
        configureIfNeeded()
        playerNode.stop()

        let beatSeconds = 60.0 / Double(max(40, score.tempoBPM))
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!

        var totalSamples: [Float] = []
        for note in score.notes {
            let durationSec = max(0.25, min(2.0, note.duration * beatSeconds))
            let frameCount = Int(durationSec * sampleRate)
            var noteBuffer = [Float](repeating: 0, count: frameCount)

            if !note.isRest && !note.pitches.isEmpty {
                let count = Float(note.pitches.count)
                for pitch in note.pitches {
                    let freq = 440.0 * pow(2.0, Double(pitch.midiNumber - 69) / 12.0)
                    for i in 0..<frameCount {
                        let t = Double(i) / sampleRate
                        let env = envelope(t: t, duration: durationSec)
                        // Warm piano/reed harmonic profile
                        let fundamental = sin(2.0 * .pi * freq * t)
                        let second = 0.35 * sin(2.0 * .pi * freq * 2.0 * t)
                        let third = 0.14 * sin(2.0 * .pi * freq * 3.0 * t)
                        let sample = Float((fundamental + second + third) * env * 0.25) / max(1.0, count * 0.75)
                        noteBuffer[i] += sample
                    }
                }
            }
            totalSamples.append(contentsOf: noteBuffer)
        }

        guard let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(totalSamples.count)) else {
            return
        }
        pcm.frameLength = AVAudioFrameCount(totalSamples.count)
        if let channel = pcm.floatChannelData?[0] {
            totalSamples.withUnsafeBufferPointer { ptr in
                if let base = ptr.baseAddress {
                    channel.update(from: base, count: totalSamples.count)
                }
            }
        }
        playerNode.scheduleBuffer(pcm, at: nil, options: .interrupts, completionHandler: nil)
        playerNode.play()
    }

    public func playSinglePitch(_ pitch: Pitch, duration: Double = 0.75) {
        play(score: StaveScore(clef: .treble, notes: [StaveNote(pitches: [pitch], duration: 1.0)], tempoBPM: 80))
    }

    /// Plays a CoreHaptics accent pattern for irregular metres (e.g. [3, 2] for 5/4 or [3, 2, 2] for 7/8).
    public func playIrregularPulse(grouping: [Int], beatDuration: TimeInterval = 0.38) {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            if hapticEngine == nil {
                hapticEngine = try CHHapticEngine()
            }
            try hapticEngine?.start()
            var events: [CHHapticEvent] = []
            var offset: TimeInterval = 0

            for groupSize in grouping {
                for beat in 0..<groupSize {
                    let isGroupAccent = (beat == 0)
                    let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: isGroupAccent ? 1.0 : 0.42)
                    let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: isGroupAccent ? 0.85 : 0.35)
                    events.append(
                        CHHapticEvent(
                            eventType: .hapticTransient,
                            parameters: [intensity, sharpness],
                            relativeTime: offset
                        )
                    )
                    offset += beatDuration
                }
            }
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try hapticEngine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            // Haptics unavailable on simulator or unsupported device
        }
    }

    private func envelope(t: Double, duration: Double) -> Double {
        let attack = 0.015
        let release = min(0.18, duration * 0.35)
        if t < attack {
            return t / attack
        } else if t > duration - release {
            return max(0, (duration - t) / release) * exp(-2.2 * t)
        } else {
            return exp(-2.2 * t)
        }
    }
}
