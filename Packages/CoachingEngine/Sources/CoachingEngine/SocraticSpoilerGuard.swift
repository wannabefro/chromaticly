import Foundation
import MusicTheoryCore

/// Deterministic post-generation guardrail ensuring Socratic hints never reveal the expected answer
/// or introduce unprompted accidental pitches.
public enum SocraticSpoilerGuard {
    private static let maxLength = 240
    private static let maxSentences = 3

    private static let bannedLeadIns: [String] = [
        "the answer is",
        "correct answer",
        "correct choice",
        "correct option",
        "right answer",
        "right choice",
        "the right one is",
        "the correct one is",
        "should be ",
        "it is a ",
        "it's a ",
        "that would be ",
        "try picking ",
        "go with ",
        "pick option",
        "choose option",
        "select option",
        "answer:",
    ]

    private static let stopwords: Set<String> = [
        "with", "from", "that", "this", "into", "over", "then", "than",
        "note", "notes", "beat", "beats", "chord", "scale", "clef", "time",
        "mark", "marks", "same", "each", "both", "only", "more", "less",
        "very", "most", "some", "have", "what", "when", "your", "does",
        "will", "line", "space", "high", "low",
    ]

    private static let dynamicMarkings: Set<String> = [
        "ppp", "pp", "mp", "mf", "ff", "fff", "sf", "sfz", "fp", "rf", "rfz",
    ]

    private static let romanNumeralPattern = #"^v?i{1,3}[abc]?$|^iv[abc]?$|^vi{1,2}[abc]?$"#
    private static let explicitAccidentalSymbolPattern = #"(?<![a-z0-9])[a-g](?:##|bb|#|b|natural)(?![a-z0-9])"#
    private static let explicitAccidentalWordPattern = #"(?<![a-z0-9])[a-g]\s+(?:double\s+sharp|double\s+flat|sharp|flat|natural)(?![a-z0-9])"#

    public static func isSafe(
        _ candidate: String,
        for diagnostic: DiagnosticPayload,
        questionPrompt: String = "",
        allowClueContext: Bool = true
    ) -> Bool {
        let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= maxLength else { return false }
        guard sentenceCount(in: trimmed) <= maxSentences else { return false }

        let lower = trimmed
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .lowercased()
        if bannedLeadIns.contains(where: { lower.contains($0) }) {
            return false
        }

        let allowedSource = allowClueContext
            ? (questionPrompt + " " + diagnostic.socraticPrompt)
            : questionPrompt
        let normCandidate = normalize(trimmed)
        let normAnswer = normalize(diagnostic.expectedAnswer)
        let normAllowedContext = normalize(allowedSource)
        let compactCandidate = normCandidate.replacingOccurrences(of: " ", with: "")
        let compactAllowed = normAllowedContext.replacingOccurrences(of: " ", with: "")

        // 1. Full normalized answer check (unless already shown in allowed context)
        if normAnswer.count >= 2 && !containsToken(normAnswer, in: normAllowedContext) {
            if containsToken(normAnswer, in: normCandidate) {
                return false
            }
            let compactAnswer = normAnswer.replacingOccurrences(of: " ", with: "")
            if compactAnswer.count >= 3
                && !compactAllowed.contains(compactAnswer)
                && compactCandidate.contains(compactAnswer)
            {
                return false
            }
            // Catch spaced Roman-numeral inversions (e.g. "i b" or "v c" matching "Ib" or "Vc").
            if matches(romanNumeralPattern, in: compactAnswer), compactAnswer.count >= 2 {
                let spacedRegex = #"(?<![a-z0-9])"# + compactAnswer.map { NSRegularExpression.escapedPattern(for: String($0)) }.joined(separator: #"\s*"#) + #"(?![a-z0-9])"#
                if matches(spacedRegex, in: normCandidate) && !matches(spacedRegex, in: normAllowedContext) {
                    return false
                }
            }
        }

        // 2. Single note letter or dynamic answer check (e.g. .pitchProduction "G" or "p"/"f")
        if normAnswer.count == 1, let ch = normAnswer.first, "abcdefgp".contains(ch) {
            let letter = String(ch)
            let leakedPhrases = [
                #"(?<![a-z])(?:note|letter|answer|pitch|dynamic|is)\s+"# + letter + #"(?![a-z])"#,
                #"['\"]"# + letter + #"['\"]"#,
            ]
            for pattern in leakedPhrases {
                if matches(pattern, in: normCandidate) && !matches(pattern, in: normAllowedContext) {
                    return false
                }
            }
        }

        // 3. Atomic answer token check
        let answerTokens = extractAnswerTokens(from: normAnswer)
        for token in answerTokens where !containsToken(token, in: normAllowedContext) {
            if containsToken(token, in: normCandidate) {
                return false
            }
            let compactToken = token.replacingOccurrences(of: " ", with: "")
            if compactToken.count >= 3
                && !compactAllowed.contains(compactToken)
                && compactCandidate.contains(compactToken)
            {
                return false
            }
        }

        // 4. Reject unintroduced accidental pitches (e.g. LLM naming "C♯" or "B natural" not in stem/clue)
        let candidateAccidentals = extractAccidentalPitches(from: trimmed)
        if !candidateAccidentals.isEmpty {
            let allowedAccidentals = extractAccidentalPitches(from: allowedSource)
            if !candidateAccidentals.isSubset(of: allowedAccidentals) {
                return false
            }
        }

        return true
    }

    public static func sanitizedOrFallback(
        _ candidate: String,
        for diagnostic: DiagnosticPayload,
        questionPrompt: String = ""
    ) -> (prompt: String, usedCandidate: Bool) {
        let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
        if isSafe(trimmed, for: diagnostic, questionPrompt: questionPrompt) {
            return (trimmed, true)
        }
        return (diagnostic.socraticPrompt, false)
    }

    private static func normalize(_ text: String) -> String {
        text
            .replacingOccurrences(of: "’", with: "'")
            .replacingOccurrences(of: "‘", with: "'")
            .replacingOccurrences(of: "“", with: "\"")
            .replacingOccurrences(of: "”", with: "\"")
            .replacingOccurrences(of: "𝄪", with: "##")
            .replacingOccurrences(of: "𝄫", with: "bb")
            .replacingOccurrences(of: "♯", with: "#")
            .replacingOccurrences(of: "♭", with: "b")
            .replacingOccurrences(of: "♮", with: " natural ")
            .replacingOccurrences(of: "⁄", with: "/")
            .replacingOccurrences(of: "−", with: "-")
            .replacingOccurrences(of: "–", with: " ")
            .replacingOccurrences(of: "—", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .lowercased()
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func sentenceCount(in text: String) -> Int {
        var count = 0
        var inTerminal = false
        for ch in text {
            if ".!?".contains(ch) {
                if !inTerminal {
                    count += 1
                    inTerminal = true
                }
            } else {
                inTerminal = false
            }
        }
        return max(1, count)
    }

    private static func extractAnswerTokens(from normalizedAnswer: String) -> [String] {
        let rawParts = normalizedAnswer
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: " and ", with: " ")
            .components(separatedBy: .whitespacesAndNewlines)
            .map { $0.trimmingCharacters(in: CharacterSet.alphanumerics.inverted.subtracting(CharacterSet(charactersIn: "#/"))) }
            .filter { !$0.isEmpty }

        var tokens: [String] = []
        var i = 0
        while i < rawParts.count {
            let part = rawParts[i]
            // Preserve two-word accidental pitches like "b natural"
            if i + 1 < rawParts.count,
               part.count == 1,
               "abcdefg".contains(part),
               ["natural", "sharp", "flat"].contains(rawParts[i + 1])
            {
                tokens.append("\(part) \(rawParts[i + 1])")
                i += 2
                continue
            }

            if isMeaningfulToken(part) {
                tokens.append(part)
            }
            i += 1
        }
        return tokens
    }

    private static func isMeaningfulToken(_ token: String) -> Bool {
        if stopwords.contains(token) { return false }
        if dynamicMarkings.contains(token) { return true }
        if token.contains("#") || (token.contains("b") && token.count <= 3 && token.first.map({ "abcdefg".contains($0) }) == true) {
            return true
        }
        if token.contains("sharp") || token.contains("flat") || token.contains("natural") || token.contains("double") {
            return true
        }
        if token.rangeOfCharacter(from: .decimalDigits) != nil {
            return true
        }
        if matches(romanNumeralPattern, in: token) {
            return true
        }
        return token.count >= 4
    }

    private static func extractAccidentalPitches(from text: String) -> Set<String> {
        let norm = normalize(text)
        var results: Set<String> = []
        for pattern in [explicitAccidentalSymbolPattern, explicitAccidentalWordPattern] {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(norm.startIndex..., in: norm)
            for match in regex.matches(in: norm, range: range) {
                if let swiftRange = Range(match.range, in: norm) {
                    results.insert(canonicalAccidentalPitch(String(norm[swiftRange])))
                }
            }
        }
        return results
    }

    private static func canonicalAccidentalPitch(_ raw: String) -> String {
        let s = raw.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let letter = s.first else { return s }
        let rest = s.dropFirst().trimmingCharacters(in: .whitespaces)
        let suffix: String = switch rest {
        case "##", "double sharp": "##"
        case "bb", "double flat": "bb"
        case "#", "sharp": "#"
        case "b", "flat": "b"
        case "natural": "natural"
        default: rest
        }
        return "\(letter)\(suffix)"
    }

    private static func containsToken(_ token: String, in text: String) -> Bool {
        guard !token.isEmpty else { return false }
        let escaped = NSRegularExpression.escapedPattern(for: token)
        let pattern = #"(?<![a-z0-9#])"# + escaped + #"(?![a-z0-9#])"#
        return matches(pattern, in: text)
    }

    private static func matches(_ pattern: String, in text: String) -> Bool {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return false }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, range: range) != nil
    }
}
