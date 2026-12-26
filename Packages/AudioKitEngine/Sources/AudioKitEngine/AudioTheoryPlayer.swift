import AVFoundation
import CoreHaptics
import Foundation
import MusicTheoryCore

/// Multi-instrument SoundFont playback using AVAudioEngine + AVAudioUnitSampler (GeneralUser GS)
/// routed through a subtle conservatory hall reverb, with a warm damped-harmonic fallback
/// and CoreHaptics irregular-metre accent pulse feedback.
@MainActor
public final class AudioTheoryPlayer {
    public static let shared = AudioTheoryPlayer()

    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let reverb = AVAudioUnitReverb()
    private let fallbackPlayerNode = AVAudioPlayerNode()
    private var hapticEngine: CHHapticEngine?

    private let sampleRate: Double = 44100.0
    private var isEngineConfigured = false
    private var isSamplerLoaded = false
    private var loadedProgram: UInt8 = 0
    private var scheduledWorkItems: [DispatchWorkItem] = []

    private init() {}

    private func configureIfNeeded() {
        guard !isEngineConfigured else { return }
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif

        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = 16

        engine.attach(sampler)
        engine.attach(reverb)
        engine.attach(fallbackPlayerNode)

        engine.connect(sampler, to: reverb, format: nil)
        engine.connect(reverb, to: engine.mainMixerNode, format: nil)

        let monoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.connect(fallbackPlayerNode, to: reverb, format: monoFormat)

        do {
            try engine.start()
        } catch {
            // Audio hardware unavailable
        }

        loadSoundFontProgram(0)
        isEngineConfigured = true
    }

    private func loadSoundFontProgram(_ program: UInt8) {
        guard !isSamplerLoaded || loadedProgram != program else { return }
        guard let sf2URL = Bundle.module.url(forResource: "GeneralUser-GS", withExtension: "sf2") else {
            isSamplerLoaded = false
            return
        }
        do {
            try sampler.loadSoundBankInstrument(
                at: sf2URL,
                program: program,
                bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                bankLSB: UInt8(kAUSampler_DefaultBankLSB)
            )
            isSamplerLoaded = true
            loadedProgram = program
        } catch {
            isSamplerLoaded = false
        }
    }

    public func stop() {
        for item in scheduledWorkItems {
            item.cancel()
        }
        scheduledWorkItems.removeAll()
        guard isEngineConfigured else { return }
        fallbackPlayerNode.stop()
        if isSamplerLoaded {
            for midi: UInt8 in 21...108 {
                sampler.stopNote(midi, onChannel: 0)
            }
        }
    }

    public func play(score: StaveScore) {
        guard score.hasPlayableAudio else { return }
        configureIfNeeded()
        stop()

        let program = gmProgram(for: score.instrumentProgram)
        loadSoundFontProgram(program)

        if isSamplerLoaded {
            playWithSampler(score: score)
        } else {
            playWithWarmFallback(score: score)
        }
    }

    public func playSinglePitch(_ pitch: Pitch, duration: Double = 0.75) {
        play(score: StaveScore(clef: .treble, notes: [StaveNote(pitches: [pitch], duration: 1.0)], tempoBPM: 80))
    }

    private func playWithSampler(score: StaveScore) {
        let beatSeconds = 60.0 / Double(max(40, score.tempoBPM))
        scheduleSamplerLine(score.notes, beatSeconds: beatSeconds)
        if score.grandStaffBrace, let lower = score.secondaryNotes {
            scheduleSamplerLine(lower, beatSeconds: beatSeconds)
        }
    }

    private func scheduleSamplerLine(_ notes: [StaveNote], beatSeconds: TimeInterval) {
        var cursor: TimeInterval = 0.02
        for note in notes {
            let durationSec = max(0.22, min(2.2, note.duration * beatSeconds))
            if !note.isRest && !note.pitches.isEmpty {
                let midiNotes = note.pitches.compactMap { p -> UInt8? in
                    let m = p.midiNumber
                    return (0...127).contains(m) ? UInt8(m) : nil
                }
                let startAt = cursor
                let stopAt = cursor + durationSec * 0.92
                let velocity: UInt8 = midiNotes.count > 1 ? 76 : 86

                let onWork = DispatchWorkItem { [weak self] in
                    guard let self else { return }
                    for midi in midiNotes {
                        self.sampler.startNote(midi, withVelocity: velocity, onChannel: 0)
                    }
                }
                let offWork = DispatchWorkItem { [weak self] in
                    guard let self else { return }
                    for midi in midiNotes {
                        self.sampler.stopNote(midi, onChannel: 0)
                    }
                }
                scheduledWorkItems.append(onWork)
                scheduledWorkItems.append(offWork)
                DispatchQueue.main.asyncAfter(deadline: .now() + startAt, execute: onWork)
                DispatchQueue.main.asyncAfter(deadline: .now() + stopAt, execute: offWork)
            }
            cursor += durationSec
        }
    }

    private func synthesizeLine(_ notes: [StaveNote], beatSeconds: TimeInterval) -> [Float] {
        var totalSamples: [Float] = []
        for note in notes {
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
                        let h1 = sin(2.0 * .pi * freq * t) * exp(-2.4 * t)
                        let h2 = 0.42 * sin(2.0 * .pi * freq * 2.0 * t) * exp(-4.2 * t)
                        let h3 = 0.18 * sin(2.0 * .pi * freq * 3.0 * t) * exp(-6.8 * t)
                        let h4 = 0.08 * sin(2.0 * .pi * freq * 4.0 * t) * exp(-10.0 * t)
                        let sample = Float((h1 + h2 + h3 + h4) * env * 0.28) / max(1.0, count * 0.78)
                        noteBuffer[i] += sample
                    }
                }
            }
            totalSamples.append(contentsOf: noteBuffer)
        }
        return totalSamples
    }

    private func playWithWarmFallback(score: StaveScore) {
        let beatSeconds = 60.0 / Double(max(40, score.tempoBPM))
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!

        var totalSamples = synthesizeLine(score.notes, beatSeconds: beatSeconds)
        if score.grandStaffBrace, let lower = score.secondaryNotes {
            let lowerSamples = synthesizeLine(lower, beatSeconds: beatSeconds)
            if lowerSamples.count > totalSamples.count {
                totalSamples.append(contentsOf: repeatElement(0, count: lowerSamples.count - totalSamples.count))
            }
            for i in lowerSamples.indices {
                totalSamples[i] = max(-0.95, min(0.95, (totalSamples[i] + lowerSamples[i]) * 0.72))
            }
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
        fallbackPlayerNode.scheduleBuffer(pcm, at: nil, options: .interrupts, completionHandler: nil)
        fallbackPlayerNode.play()
    }

    private func gmProgram(for instrumentName: String) -> UInt8 {
        let lower = instrumentName.lowercased()
        if lower.contains("clarinet") { return 71 }
        if lower.contains("horn") { return 60 }
        if lower.contains("trumpet") { return 56 }
        if lower.contains("flute") { return 73 }
        if lower.contains("oboe") { return 68 }
        if lower.contains("sax") { return 65 }
        if lower.contains("cello") { return 42 }
        if lower.contains("viola") { return 41 }
        if lower.contains("violin") { return 40 }
        if lower.contains("string") { return 48 }
        if lower.contains("organ") { return 19 }
        return 0 // Acoustic Grand Piano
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
        let attack = 0.008
        let release = min(0.14, duration * 0.35)
        if t < attack {
            return t / attack
        } else if t > duration - release {
            return max(0.0, (duration - t) / release)
        }
        return 1.0
    }
}
