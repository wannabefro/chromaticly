import Foundation
import MusicTheoryCore

#if canImport(FoundationModels)
import FoundationModels
#endif

public struct SocraticCoachingResponse: Sendable, Equatable {
    public let headline: String
    public let prompt: String
    public let chips: [String]
    public let usedAppleIntelligence: Bool

    public init(headline: String, prompt: String, chips: [String], usedAppleIntelligence: Bool) {
        self.headline = headline
        self.prompt = prompt
        self.chips = chips
        self.usedAppleIntelligence = usedAppleIntelligence
    }
}

/// Conservatory-voiced deterministic Tier 3 coaching templates covering every `ErrorCategory`.
public enum DeterministicCoachingTemplates {
    public struct Template: Sendable, Equatable {
        public let headline: String
        public let stepCheck: String
    }

    public static func template(for category: ErrorCategory) -> Template {
        switch category {
        case .keySignatureOmission:
            Template(
                headline: "Check the key signature",
                stepCheck: "Trace every sharp or flat from the key signature across the octave before checking any written accidentals."
            )
        case .clefMisread:
            Template(
                headline: "Anchor the clef first",
                stepCheck: "Fix your eye on the clef anchor line first, then count lines and spaces outward one step at a time."
            )
        case .enharmonicMisspelling:
            Template(
                headline: "Match the sound and letter",
                stepCheck: "Picture the keyboard key to match the exact pitch, then spell it using a different neighbouring letter name."
            )
        case .compoundIntervalArithmetic:
            Template(
                headline: "Count letters, then semitones",
                stepCheck: "Find the letter-name distance from bottom to top first, then count semitones to confirm the quality."
            )
        case .transpositionDirection:
            Template(
                headline: "Check the direction first",
                stepCheck: "Pause to confirm whether written pitch sits above or below sounding pitch, then move both note and key signature."
            )
        case .chordInversionConfusion:
            Template(
                headline: "Build from the bass up",
                stepCheck: "Stack the pitches in thirds to spot the root, then check which chord tone sits lowest in the bass."
            )
        case .irregularBeaming:
            Template(
                headline: "Group the beats cleanly",
                stepCheck: "Total every note and rest against the time signature, then check whether the beat splits into twos, threes, or mixed groups."
            )
        case .termConfusion:
            Template(
                headline: "Listen to the root word",
                stepCheck: "Sort the marking into tempo, volume, or expression first, then recall its root word or paired opposite."
            )
        case .cadenceMisidentification:
            Template(
                headline: "Follow the final two chords",
                stepCheck: "Identify the Roman numeral of the second-to-last chord and the final chord in order from left to right."
            )
        }
    }

    /// Composes a calm, spoiler-safe Tier 3 Socratic prompt grounded on the diagnostic payload.
    public static func prompt(for diagnostic: DiagnosticPayload, questionPrompt: String = "") -> String {
        let base = diagnostic.socraticPrompt.trimmingCharacters(in: .whitespacesAndNewlines)
        let tpl = template(for: diagnostic.errorCategory)
        if base.isEmpty {
            return tpl.stepCheck
        }
        // Append the category conservatory lens only when brief and guaranteed spoiler-free.
        let combined = "\(base) \(tpl.stepCheck)"
        if combined.count <= 220,
           !base.lowercased().contains(tpl.headline.lowercased()),
           SocraticSpoilerGuard.isSafe(combined, for: diagnostic, questionPrompt: questionPrompt)
        {
            return combined
        }
        return base
    }
}

#if canImport(FoundationModels)
@available(iOS 26.0, macOS 26.0, *)
@Generable
private struct GeneratedSocraticHint {
    @Guide(description: "One or two short encouraging sentences (max 32 words) rephrasing the provided Socratic clue without naming any note, accidental, interval, chord, Roman numeral, time signature, or answer choice.")
    var socraticPrompt: String
}
#endif

/// Tiered on-device coach grounded strictly on `DiagnosticPayload`.
/// Tier 1 uses on-device structured narration with strict input isolation and `SocraticSpoilerGuard`.
/// Tier 3 provides instant deterministic conservatory guidance on every device.
public actor CoachingEngine {
    public init() {}

    public static var isOnDeviceAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            return SystemLanguageModel.default.isAvailable
        }
        #endif
        return false
    }

    public func coach(
        for diagnostic: DiagnosticPayload,
        questionPrompt: String = "",
        includeSubmittedAnswer: Bool = true
    ) async -> SocraticCoachingResponse {
        let template = DeterministicCoachingTemplates.template(for: diagnostic.errorCategory)
        let fallbackPrompt = DeterministicCoachingTemplates.prompt(for: diagnostic, questionPrompt: questionPrompt)

        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            let model = SystemLanguageModel.default
            if model.isAvailable {
                do {
                    let session = LanguageModelSession(
                        instructions: """
                        You are a calm, encouraging music theory tutor.
                        Rephrase the provided ground-truth Socratic guidance in 1-2 short sentences (maximum 32 words).
                        Never state, hint at, or suggest specific note names, accidentals, intervals, chord names, Roman numerals, time signatures, or answer choices.
                        Never invent musical facts beyond the provided Socratic guidance.
                        """
                    )
                    let nonRevealChips = diagnostic.reasoningChips
                        .filter { !$0.lowercased().contains("walk me through") }
                        .joined(separator: "; ")
                    var lines: [String] = [
                        "Section: \(diagnostic.section.title)",
                        "Error type: \(diagnostic.errorCategory.rawValue)",
                        "Ground-truth Socratic guidance: \(fallbackPrompt)",
                    ]
                    if includeSubmittedAnswer && !diagnostic.submittedAnswer.isEmpty {
                        lines.append("Wrong choice already ruled out: \(diagnostic.submittedAnswer)")
                    }
                    if !nonRevealChips.isEmpty {
                        lines.append("Reasoning steps: \(nonRevealChips)")
                    }
                    let userPrompt = lines.joined(separator: "\n")
                    let response = try await session.respond(to: userPrompt, generating: GeneratedSocraticHint.self)
                    let guarded = SocraticSpoilerGuard.sanitizedOrFallback(
                        response.content.socraticPrompt,
                        for: diagnostic,
                        questionPrompt: questionPrompt
                    )
                    return SocraticCoachingResponse(
                        headline: template.headline,
                        prompt: guarded.usedCandidate ? guarded.prompt : fallbackPrompt,
                        chips: diagnostic.reasoningChips,
                        usedAppleIntelligence: guarded.usedCandidate
                    )
                } catch {
                    // Fall through cleanly to Tier 3 deterministic conservatory template.
                }
            }
        }
        #endif

        return SocraticCoachingResponse(
            headline: template.headline,
            prompt: fallbackPrompt,
            chips: diagnostic.reasoningChips,
            usedAppleIntelligence: false
        )
    }

    public func followUp(chip: String, for diagnostic: DiagnosticPayload) -> String {
        let lower = chip.lowercased()
        if lower.contains("walk me through") {
            return diagnostic.deterministicExplanation
        }
        let template = DeterministicCoachingTemplates.template(for: diagnostic.errorCategory)
        return "\(template.stepCheck) \(diagnostic.deterministicExplanation)"
    }
}
