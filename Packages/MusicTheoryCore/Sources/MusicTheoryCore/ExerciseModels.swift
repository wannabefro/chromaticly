import Foundation

public enum StaveOrnament: String, Codable, Hashable, Sendable {
    case trill
    case turn
    case upperMordent
    case lowerMordent
    case acciaccatura
    case appoggiatura
}

public enum StaveArticulation: String, Codable, Hashable, Sendable {
    case staccato
    case accent
    case marcato
    case tenuto
    case fermata
}

public struct StaveNote: Codable, Hashable, Sendable {
    public let pitches: [Pitch]
    /// Beat duration in crotchet/quarter-note units (e.g. 1.0 = crotchet, 0.5 = quaver, 2.0 = minim, 4.0 = semibreve).
    public let duration: Double
    public let isRest: Bool
    /// Explicit accidental to print (beyond key signature).
    public let printedAccidental: Accidental?
    /// Highlight this note with the amber diagnostic ring on error recovery.
    public let isHighlighted: Bool
    public let barlineBefore: Bool
    public let ornament: StaveOrnament?
    public let articulation: StaveArticulation?
    public let annotation: String?
    public let tupletNumber: Int?
    public let tiedToNext: Bool
    public let beamBreakBefore: Bool
    public let dynamicMark: String?

    public init(
        pitches: [Pitch],
        duration: Double = 1.0,
        isRest: Bool = false,
        printedAccidental: Accidental? = nil,
        isHighlighted: Bool = false,
        barlineBefore: Bool = false,
        ornament: StaveOrnament? = nil,
        articulation: StaveArticulation? = nil,
        annotation: String? = nil,
        tupletNumber: Int? = nil,
        tiedToNext: Bool = false,
        beamBreakBefore: Bool = false,
        dynamicMark: String? = nil
    ) {
        self.pitches = pitches
        self.duration = duration
        self.isRest = isRest
        self.printedAccidental = printedAccidental
        self.isHighlighted = isHighlighted
        self.barlineBefore = barlineBefore
        self.ornament = ornament
        self.articulation = articulation
        self.annotation = annotation
        self.tupletNumber = tupletNumber
        self.tiedToNext = tiedToNext
        self.beamBreakBefore = beamBreakBefore
        self.dynamicMark = dynamicMark
    }
}

public enum TimeSignatureStyle: String, Codable, Hashable, Sendable {
    case numeric
    case commonTime
    case cutTime
}

public struct TimeSignature: Codable, Hashable, Sendable {
    public let numerator: Int
    public let denominator: Int
    public let style: TimeSignatureStyle

    public init(_ numerator: Int, _ denominator: Int, style: TimeSignatureStyle = .numeric) {
        self.numerator = numerator
        self.denominator = denominator
        self.style = style
    }

    private enum CodingKeys: String, CodingKey {
        case numerator
        case denominator
        case style
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.numerator = try container.decode(Int.self, forKey: .numerator)
        self.denominator = try container.decode(Int.self, forKey: .denominator)
        self.style = try container.decodeIfPresent(TimeSignatureStyle.self, forKey: .style) ?? .numeric
    }

    public var display: String { "\(numerator)/\(denominator)" }

    public var isIrregular: Bool {
        [5, 7].contains(numerator)
    }

    /// Tactile accent grouping for irregular metres (e.g. 5/4 -> [3, 2]).
    public var defaultGrouping: [Int] {
        switch (numerator, denominator) {
        case (5, 4), (5, 8): [3, 2]
        case (7, 4), (7, 8): [3, 2, 2]
        case (6, 8): [3, 3]
        case (9, 8): [3, 3, 3]
        case (12, 8): [3, 3, 3, 3]
        default: Array(repeating: 1, count: numerator)
        }
    }
}

public struct StaveScore: Codable, Hashable, Sendable {
    public let clef: Clef
    public let keySignature: KeySignature?
    public let timeSignature: TimeSignature?
    public let notes: [StaveNote]
    /// Index in `keySignature` accidentals (0-based) to highlight with amber glow ring on error.
    public let highlightKeySigIndex: Int?
    /// Tempo in BPM for audio playback.
    public let tempoBPM: Int
    public let instrumentProgram: String
    public let tempoText: String?
    public let dynamicMark: String?
    public let secondaryClef: Clef?
    public let secondaryNotes: [StaveNote]?
    public let grandStaffBrace: Bool
    public let customKeySignaturePositions: [Int]?
    public let systemBreakBar: Int?

    public var barCount: Int {
        notes.isEmpty ? 0 : 1 + notes.dropFirst().filter(\.barlineBefore).count
    }

    public var isMultiSystem: Bool {
        secondaryNotes == nil && (systemBreakBar != nil || barCount > 4)
    }

    /// True when the score contains at least one sounding note to play aloud.
    public var hasPlayableAudio: Bool {
        notes.contains { !$0.isRest && !$0.pitches.isEmpty }
            || (secondaryNotes?.contains { !$0.isRest && !$0.pitches.isEmpty } ?? false)
    }

    public init(
        clef: Clef,
        keySignature: KeySignature? = nil,
        timeSignature: TimeSignature? = nil,
        notes: [StaveNote],
        highlightKeySigIndex: Int? = nil,
        tempoBPM: Int = 84,
        instrumentProgram: String = "piano",
        tempoText: String? = nil,
        dynamicMark: String? = nil,
        secondaryClef: Clef? = nil,
        secondaryNotes: [StaveNote]? = nil,
        grandStaffBrace: Bool = true,
        customKeySignaturePositions: [Int]? = nil,
        systemBreakBar: Int? = nil
    ) {
        self.clef = clef
        self.keySignature = keySignature
        self.timeSignature = timeSignature
        self.notes = notes
        self.highlightKeySigIndex = highlightKeySigIndex
        self.tempoBPM = tempoBPM
        self.instrumentProgram = instrumentProgram
        self.tempoText = tempoText
        self.dynamicMark = dynamicMark
        self.secondaryClef = secondaryClef
        self.secondaryNotes = secondaryNotes
        self.grandStaffBrace = grandStaffBrace
        self.customKeySignaturePositions = customKeySignaturePositions
        self.systemBreakBar = systemBreakBar
    }
}

public enum ErrorCategory: String, Codable, Sendable {
    case keySignatureOmission
    case clefMisread
    case enharmonicMisspelling
    case compoundIntervalArithmetic
    case transpositionDirection
    case chordInversionConfusion
    case irregularBeaming
    case termConfusion
    case cadenceMisidentification
}

/// Deterministic ground-truth diagnostic emitted by `MusicTheoryCore`.
/// `CoachingEngine` uses this to narrate micro-Socratic hints without ever inventing music theory.
public struct DiagnosticPayload: Codable, Hashable, Sendable {
    public let errorCategory: ErrorCategory
    public let section: Grade5Section
    public let expectedAnswer: String
    public let submittedAnswer: String
    public let deterministicExplanation: String
    public let socraticPrompt: String
    public let reasoningChips: [String]
    public let highlightKeySigIndex: Int?
    public let highlightNoteIndex: Int?

    public init(
        errorCategory: ErrorCategory,
        section: Grade5Section,
        expectedAnswer: String,
        submittedAnswer: String,
        deterministicExplanation: String,
        socraticPrompt: String,
        reasoningChips: [String],
        highlightKeySigIndex: Int? = nil,
        highlightNoteIndex: Int? = nil
    ) {
        self.errorCategory = errorCategory
        self.section = section
        self.expectedAnswer = expectedAnswer
        self.submittedAnswer = submittedAnswer
        self.deterministicExplanation = deterministicExplanation
        self.socraticPrompt = socraticPrompt
        self.reasoningChips = reasoningChips
        self.highlightKeySigIndex = highlightKeySigIndex
        self.highlightNoteIndex = highlightNoteIndex
    }
}

public enum QuestionInteractionMode: String, Codable, Hashable, Sendable {
    case multipleChoice
    case pitchProduction
    case staveNotePlacement
}

public struct StaveNoteTarget: Codable, Hashable, Sendable {
    public let targetClef: Clef
    public let keySignature: KeySignature?
    public let expectedStaffPosition: Int
    public let expectedPitch: Pitch
    public let initialStaffPosition: Int
    public let sourceStaffPosition: Int?

    public init(
        targetClef: Clef,
        keySignature: KeySignature? = nil,
        expectedStaffPosition: Int,
        expectedPitch: Pitch,
        initialStaffPosition: Int = 4,
        sourceStaffPosition: Int? = nil
    ) {
        self.targetClef = targetClef
        self.keySignature = keySignature
        self.expectedStaffPosition = expectedStaffPosition
        self.expectedPitch = expectedPitch
        self.initialStaffPosition = initialStaffPosition
        self.sourceStaffPosition = sourceStaffPosition
    }
}

public struct ExerciseQuestion: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let section: Grade5Section
    public let atomID: String
    public let prompt: String
    public let stave: StaveScore?
    public let options: [String]
    public let optionStaves: [StaveScore]?
    public let correctIndex: Int
    public let interactionMode: QuestionInteractionMode
    public let expectedPitchName: String?
    public let staveNoteTarget: StaveNoteTarget?
    public let confusableGroupID: String?
    public let isFoundationRepair: Bool
    public let pedagogicalReason: String?
    public let explanation: String?
    /// Precomputed deterministic diagnostic per distractor index.
    public let diagnosticsByOption: [Int: DiagnosticPayload]

    public init(
        id: String,
        section: Grade5Section,
        atomID: String,
        prompt: String,
        stave: StaveScore?,
        options: [String],
        correctIndex: Int,
        optionStaves: [StaveScore]? = nil,
        interactionMode: QuestionInteractionMode = .multipleChoice,
        expectedPitchName: String? = nil,
        staveNoteTarget: StaveNoteTarget? = nil,
        confusableGroupID: String? = nil,
        isFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil,
        explanation: String? = nil,
        diagnosticsByOption: [Int: DiagnosticPayload]
    ) {
        self.id = id
        self.section = section
        self.atomID = atomID
        self.prompt = prompt
        self.stave = stave
        self.options = options
        self.optionStaves = optionStaves
        self.correctIndex = correctIndex
        self.interactionMode = interactionMode
        self.expectedPitchName = expectedPitchName
        self.staveNoteTarget = staveNoteTarget
        self.confusableGroupID = confusableGroupID
        self.isFoundationRepair = isFoundationRepair
        self.pedagogicalReason = pedagogicalReason
        self.explanation = explanation
        self.diagnosticsByOption = diagnosticsByOption
    }

    public var baseExplanation: String {
        explanation ?? diagnosticsByOption.values.first?.deterministicExplanation ?? ""
    }

    /// Same question under a new identity (used when Grades 1–4 reuse a Grade 5 builder).
    func retagged(id: String, atomID: String) -> ExerciseQuestion {
        ExerciseQuestion(
            id: id, section: section, atomID: atomID, prompt: prompt, stave: stave, options: options,
            correctIndex: correctIndex, optionStaves: optionStaves, interactionMode: interactionMode, expectedPitchName: expectedPitchName,
            staveNoteTarget: staveNoteTarget, confusableGroupID: confusableGroupID,
            isFoundationRepair: isFoundationRepair, pedagogicalReason: pedagogicalReason, explanation: explanation, diagnosticsByOption: diagnosticsByOption
        )
    }

    public func applying(terminology: TerminologyStandard) -> ExerciseQuestion {
        guard terminology == .us else { return self }
        let localizedDiagnostics = diagnosticsByOption.mapValues { d in
            DiagnosticPayload(
                errorCategory: d.errorCategory,
                section: d.section,
                expectedAnswer: terminology.localize(d.expectedAnswer),
                submittedAnswer: terminology.localize(d.submittedAnswer),
                deterministicExplanation: terminology.localize(d.deterministicExplanation),
                socraticPrompt: terminology.localize(d.socraticPrompt),
                reasoningChips: d.reasoningChips.map { terminology.localize($0) },
                highlightKeySigIndex: d.highlightKeySigIndex,
                highlightNoteIndex: d.highlightNoteIndex
            )
        }
        return ExerciseQuestion(
            id: id,
            section: section,
            atomID: atomID,
            prompt: terminology.localize(prompt),
            stave: stave,
            options: options.map { terminology.localize($0) },
            correctIndex: correctIndex,
            optionStaves: optionStaves,
            interactionMode: interactionMode,
            expectedPitchName: expectedPitchName,
            staveNoteTarget: staveNoteTarget,
            confusableGroupID: confusableGroupID,
            isFoundationRepair: isFoundationRepair,
            pedagogicalReason: pedagogicalReason.map { terminology.localize($0) },
            explanation: explanation.map { terminology.localize($0) },
            diagnosticsByOption: localizedDiagnostics
        )
    }

    public var correctAnswer: String {
        options[correctIndex]
    }

    public func diagnostic(forSelectedIndex index: Int) -> DiagnosticPayload? {
        guard index != correctIndex else { return nil }
        return diagnosticsByOption[index]
    }

    public static func parsePitchClass(_ text: String) -> (letter: NoteLetter, accidental: Accidental)? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let first = trimmed.first,
              let letter = NoteLetter.allCases.first(where: { $0.rawValue.uppercased() == String(first).uppercased() })
        else { return nil }
        let suffix = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
        let acc: Accidental? = switch suffix {
        case "", "♮": .natural
        case "♯", "#": .sharp
        case "♭", "b": .flat
        case "𝄪", "##", "x": .doubleSharp
        case "𝄫", "bb": .doubleFlat
        default: nil
        }
        guard let acc else { return nil }
        return (letter, acc)
    }

    public func matchesPitch(letter: NoteLetter, accidental: Accidental) -> Bool {
        let targetText = expectedPitchName ?? correctAnswer
        guard let parsed = Self.parsePitchClass(targetText) else { return false }
        return parsed.letter == letter && parsed.accidental == accidental
    }

    public func optionIndex(matchingPitch letter: NoteLetter, accidental: Accidental) -> Int? {
        options.firstIndex { opt in
            guard let parsed = Self.parsePitchClass(opt) else { return false }
            return parsed.letter == letter && parsed.accidental == accidental
        }
    }

    public func optionIndex(matchingStaffPosition pos: Int) -> Int? {
        guard let target = staveNoteTarget else { return nil }
        if pos == target.expectedStaffPosition {
            return correctIndex
        }
        let desc = "\(target.targetClef.title) clef, \(Clef.describe(position: pos))"
        if let idx = options.firstIndex(of: desc) {
            return idx
        }
        if let sourcePos = target.sourceStaffPosition, pos == sourcePos {
            let sameDesc = "\(target.targetClef.title) clef, \(Clef.describe(position: sourcePos))"
            return options.firstIndex(of: sameDesc)
        }
        return nil
    }
}
