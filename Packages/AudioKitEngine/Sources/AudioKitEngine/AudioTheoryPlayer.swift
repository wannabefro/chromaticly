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
    private let inputMixer = AVAudioMixerNode()
    private let reverb = AVAudioUnitReverb()
    private let fallbackPlayerNode = AVAudioPlayerNode()
    private var hapticEngine: CHHapticEngine?

    private let sampleRate: Double = 44100.0
    private var isEngineConfigured = false
    private var isSamplerLoaded = false
    private var loadedProgram: UInt8 = 0
    private var needsInstrumentReload = false
    private var activeMidiNotes: Set<UInt8> = []
    private var scheduledWorkItems: [DispatchWorkItem] = []
    nonisolated(unsafe) private var observerTokens: [NSObjectProtocol] = []

    internal static var soundFontURL: URL? {
        Bundle.module.url(forResource: "GeneralUser-GS", withExtension: "sf2")
    }

    internal init() {}

    deinit {
        for token in observerTokens {
            NotificationCenter.default.removeObserver(token)
        }
    }

    internal func configureIfNeeded() {
        guard !isEngineConfigured else { return }
        activateAudioSessionIfNeeded()

        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = 16

        engine.attach(sampler)
        engine.attach(fallbackPlayerNode)
        engine.attach(inputMixer)
        engine.attach(reverb)

        // Route both sources into a multi-bus mixer so fallback never disconnects the sampler.
        engine.connect(sampler, to: inputMixer, format: nil)
        let monoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        engine.connect(fallbackPlayerNode, to: inputMixer, format: monoFormat)
        engine.connect(inputMixer, to: reverb, format: nil)
        engine.connect(reverb, to: engine.mainMixerNode, format: nil)

        registerAudioObservers()

        do {
            engine.prepare()
            try engine.start()
        } catch {
            // Audio hardware unavailable
        }

        loadSoundFontProgram(0)
        isEngineConfigured = true
    }

    private func activateAudioSessionIfNeeded() {
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
    }

    private func registerAudioObservers() {
        let configToken = NotificationCenter.default.addObserver(
            forName: .AVAudioEngineConfigurationChange,
            object: engine,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.cancelScheduledWork()
                self.needsInstrumentReload = true
            }
        }
        observerTokens.append(configToken)

        #if os(iOS)
        let interruptionToken = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance(),
            queue: .main
        ) { [weak self] notification in
            guard
                let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                let type = AVAudioSession.InterruptionType(rawValue: rawType)
            else {
                return
            }
            Task { @MainActor [weak self] in
                guard let self else { return }
                if type == .began {
                    self.cancelScheduledWork()
                    self.needsInstrumentReload = true
                } else if type == .ended {
                    self.needsInstrumentReload = true
                }
            }
        }
        observerTokens.append(interruptionToken)
        #endif
    }

    private func ensureEngineRunning() -> Bool {
        activateAudioSessionIfNeeded()
        if !engine.isRunning {
            do {
                engine.prepare()
                try engine.start()
            } catch {
                return false
            }
        }
        if needsInstrumentReload {
            isSamplerLoaded = false
            needsInstrumentReload = false
        }
        return engine.isRunning
    }

    private func loadSoundFontProgram(_ program: UInt8) {
        guard !isSamplerLoaded || loadedProgram != program else { return }
        guard let sf2URL = Self.soundFontURL else {
            isSamplerLoaded = false
            return
        }
        if attemptLoadSoundFont(url: sf2URL, program: program) {
            return
        }
        if program != 0 && attemptLoadSoundFont(url: sf2URL, program: 0) {
            return
        }
        isSamplerLoaded = false
    }

    private func attemptLoadSoundFont(url: URL, program: UInt8) -> Bool {
        do {
            try sampler.loadSoundBankInstrument(
                at: url,
                program: program,
                bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                bankLSB: UInt8(kAUSampler_DefaultBankLSB)
            )
            isSamplerLoaded = true
            loadedProgram = program
            return true
        } catch {
            return false
        }
    }

    private func cancelScheduledWork() {
        for item in scheduledWorkItems {
            item.cancel()
        }
        scheduledWorkItems.removeAll()
    }

    public func stop() {
        cancelScheduledWork()
        guard isEngineConfigured else { return }
        fallbackPlayerNode.stop()
        if isSamplerLoaded {
            for midi in activeMidiNotes {
                sampler.stopNote(midi, onChannel: 0)
            }
            activeMidiNotes.removeAll()
            sampler.sendController(123, withValue: 0, onChannel: 0)
            sampler.sendController(64, withValue: 0, onChannel: 0)
        }
    }

    public func play(score: StaveScore) {
        guard score.hasPlayableAudio else { return }
        configureIfNeeded()
        stop()
        guard ensureEngineRunning() else { return }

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
            let durationSec = max(0.08, min(2.2, note.duration * beatSeconds))
            if !note.isRest && !note.pitches.isEmpty {
                let midiNotes = note.pitches.compactMap { p -> UInt8? in
                    let m = p.midiNumber
                    return (0...127).contains(m) ? UInt8(m) : nil
                }
                let startAt = cursor
                let stopAt = cursor + durationSec * 0.92
                let velocity: UInt8 = midiNotes.count > 1 ? 84 : 96

                let onWork = DispatchWorkItem { [weak self] in
                    guard let self else { return }
                    for midi in midiNotes {
                        self.activeMidiNotes.insert(midi)
                        self.sampler.startNote(midi, withVelocity: velocity, onChannel: 0)
                    }
                }
                let offWork = DispatchWorkItem { [weak self] in
                    guard let self else { return }
                    for midi in midiNotes {
                        self.activeMidiNotes.remove(midi)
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

        guard !totalSamples.isEmpty else { return }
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

    /// Plays both CoreHaptics and audible accented ticks for irregular metres (works on iPad and muted haptics).
    public func playMetrePulse(grouping: [Int], beatDuration: TimeInterval = 0.38) {
        playIrregularPulse(grouping: grouping, beatDuration: beatDuration)
        configureIfNeeded()
        stop()
        guard ensureEngineRunning() else { return }
        loadSoundFontProgram(0)

        let strong = Pitch(letter: .g, octave: 5)
        let weak = Pitch(letter: .c, octave: 5)
        let tempoBPM = max(40, Int((60.0 / max(0.18, beatDuration)).rounded()))
        var pulseNotes: [StaveNote] = []
        for groupSize in grouping {
            for beat in 0..<groupSize {
                pulseNotes.append(StaveNote(pitches: [beat == 0 ? strong : weak], duration: 0.45))
            }
        }
        let beatSeconds = 60.0 / Double(tempoBPM)
        let stepSeconds = beatDuration
        if isSamplerLoaded {
            var cursor: TimeInterval = 0.02
            for groupSize in grouping {
                for beat in 0..<groupSize {
                    let isAccent = (beat == 0)
                    let midi = UInt8((isAccent ? strong : weak).midiNumber)
                    let velocity: UInt8 = isAccent ? 98 : 60
                    let startAt = cursor
                    let stopAt = cursor + min(0.18, stepSeconds * 0.45)
                    let onWork = DispatchWorkItem { [weak self] in
                        guard let self else { return }
                        self.activeMidiNotes.insert(midi)
                        self.sampler.startNote(midi, withVelocity: velocity, onChannel: 0)
                    }
                    let offWork = DispatchWorkItem { [weak self] in
                        guard let self else { return }
                        self.activeMidiNotes.remove(midi)
                        self.sampler.stopNote(midi, onChannel: 0)
                    }
                    scheduledWorkItems.append(onWork)
                    scheduledWorkItems.append(offWork)
                    DispatchQueue.main.asyncAfter(deadline: .now() + startAt, execute: onWork)
                    DispatchQueue.main.asyncAfter(deadline: .now() + stopAt, execute: offWork)
                    cursor += stepSeconds
                }
            }
        } else {
            let score = StaveScore(clef: .treble, notes: pulseNotes, tempoBPM: Int((60.0 / max(0.18, beatSeconds)).rounded()))
            playWithWarmFallback(score: score)
        }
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

    internal var debugSamplerOutputConnectionCount: Int {
        engine.outputConnectionPoints(for: sampler, outputBus: 0).count
    }

    internal var debugFallbackOutputConnectionCount: Int {
        engine.outputConnectionPoints(for: fallbackPlayerNode, outputBus: 0).count
    }

    internal var debugInputMixerOutputConnectionCount: Int {
        engine.outputConnectionPoints(for: inputMixer, outputBus: 0).count
    }

    internal var debugReverbOutputConnectionCount: Int {
        engine.outputConnectionPoints(for: reverb, outputBus: 0).count
    }

    internal var debugPendingWorkItemCount: Int {
        scheduledWorkItems.count
    }

    internal var debugIsSamplerLoaded: Bool {
        isSamplerLoaded
    }

    internal static func renderOfflinePeak(midiNote: UInt8, program: UInt8) throws -> Float {
        guard let sf2URL = soundFontURL else {
            throw NSError(domain: "AudioTheoryPlayer", code: 1, userInfo: [NSLocalizedDescriptionKey: "GeneralUser-GS.sf2 not found"])
        }
        let sampleRate = 44100.0
        let maxFrames: AVAudioFrameCount = 4096
        let stereoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
        let monoFormat = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!

        let engine = AVAudioEngine()
        let sampler = AVAudioUnitSampler()
        let fallbackNode = AVAudioPlayerNode()
        let inputMixer = AVAudioMixerNode()
        let reverb = AVAudioUnitReverb()

        reverb.loadFactoryPreset(.mediumHall)
        reverb.wetDryMix = 16

        engine.attach(sampler)
        engine.attach(fallbackNode)
        engine.attach(inputMixer)
        engine.attach(reverb)

        engine.connect(sampler, to: inputMixer, format: nil)
        engine.connect(fallbackNode, to: inputMixer, format: monoFormat)
        engine.connect(inputMixer, to: reverb, format: nil)
        engine.connect(reverb, to: engine.mainMixerNode, format: nil)

        try engine.enableManualRenderingMode(.offline, format: stereoFormat, maximumFrameCount: maxFrames)
        engine.prepare()
        try engine.start()
        defer { engine.stop() }

        try sampler.loadSoundBankInstrument(
            at: sf2URL,
            program: program,
            bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
            bankLSB: UInt8(kAUSampler_DefaultBankLSB)
        )
        sampler.startNote(midiNote, withVelocity: 96, onChannel: 0)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: maxFrames) else {
            throw NSError(domain: "AudioTheoryPlayer", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to allocate render buffer"])
        }

        var peak: Float = 0
        for _ in 0..<4 {
            let status = try engine.renderOffline(maxFrames, to: buffer)
            guard status == .success || status == .insufficientDataFromInputNode else {
                continue
            }
            if let channelData = buffer.floatChannelData {
                let frameCount = Int(buffer.frameLength)
                let channelCount = Int(buffer.format.channelCount)
                for ch in 0..<channelCount {
                    let samples = channelData[ch]
                    for i in 0..<frameCount {
                        let mag = abs(samples[i])
                        if mag > peak {
                            peak = mag
                        }
                    }
                }
            }
        }
        sampler.stopNote(midiNote, onChannel: 0)
        return peak
    }
}
