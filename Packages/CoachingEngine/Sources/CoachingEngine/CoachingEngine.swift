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
    @Guide(description: "Two short encouraging sentences guiding the student to spot their mistake without giving away the answer letter.")
    var socraticPrompt: String
}
#endif

/// Tiered Apple Intelligence narrator grounded strictly on `DiagnosticPayload`.
/// Tier 1: On-device `SystemLanguageModel.default` with @Generable.
/// Tier 3: Instant deterministic fallback for A16 iPads, under-13 Child Accounts, or Screen Time locks.
public actor CoachingEngine {
    public init() {}

    public func coach(for diagnostic: DiagnosticPayload) async -> SocraticCoachingResponse {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, macOS 26.0, *) {
            let model = SystemLanguageModel.default
            if model.isAvailable {
                do {
                    let session = LanguageModelSession(
                        instructions: """
                        You are a calm, encouraging ABRSM Grade 5 music theory tutor.
                        Never invent musical facts or contradict the diagnostic payload.
                        Keep your response to 1-2 crisp sentences that help the student notice the musical clue themselves.
                        """
                    )
                    let userPrompt = """
                    Section: \(diagnostic.section.title)
                    Error type: \(diagnostic.errorCategory.rawValue)
                    Student answered: \(diagnostic.submittedAnswer)
                    Correct answer: \(diagnostic.expectedAnswer)
                    Theory clue: \(diagnostic.deterministicExplanation)
                    """
                    let response = try await session.respond(to: userPrompt, generating: GeneratedSocraticHint.self)
                    return SocraticCoachingResponse(
                        headline: "Take a closer look",
                        prompt: response.content.socraticPrompt,
                        chips: diagnostic.reasoningChips,
                        usedAppleIntelligence: true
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
