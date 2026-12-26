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

#if canImport(FoundationModels)
@available(iOS 26.0, macOS 26.0, *)
@Generable
private struct GeneratedSocraticHint {
    @Guide(description: "One or two short encouraging sentences (max 32 words) rephrasing the provided Socratic clue without naming any note, accidental, interval, chord, Roman numeral, time signature, or answer choice.")
    var socraticPrompt: String
}
#endif

/// Tiered Apple Intelligence narrator grounded strictly on `DiagnosticPayload`.
/// Tier 1: On-device `SystemLanguageModel.default` with @Generable + strict input isolation + spoiler guard.
/// Tier 3: Instant deterministic fallback for A16 iPads, under-13 Child Accounts, Screen Time locks, or rejected outputs.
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
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            let model = SystemLanguageModel.default
            if model.isAvailable {
                do {
                    let session = LanguageModelSession(
                        instructions: """
                        You are a calm, encouraging ABRSM Music Theory tutor.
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
                        "Ground-truth Socratic guidance: \(diagnostic.socraticPrompt)",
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
                        headline: "Take a closer look",
                        prompt: guarded.prompt,
                        chips: diagnostic.reasoningChips,
                        usedAppleIntelligence: guarded.usedCandidate
                    )
                } catch {
                    // Fall through cleanly to Tier 3 deterministic fallback
                }
            }
        }
        #endif

        return SocraticCoachingResponse(
            headline: "Take a closer look",
            prompt: diagnostic.socraticPrompt,
            chips: diagnostic.reasoningChips,
            usedAppleIntelligence: false
        )
    }

    public func followUp(chip: String, for diagnostic: DiagnosticPayload) -> String {
        if chip.lowercased().contains("walk me through") {
            return diagnostic.deterministicExplanation
        }
        return "\(diagnostic.socraticPrompt) \(diagnostic.deterministicExplanation)"
    }
}
