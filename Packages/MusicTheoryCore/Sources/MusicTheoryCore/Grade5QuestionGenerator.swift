import Foundation

/// Inputs shared by every Grade 5 sub-generator.
struct GenContext {
    let seed: UInt64
    let foundation: Bool
    let reason: String?
}

public enum Grade5QuestionGenerator {
    /// Generates a deterministic question covering the official ABRSM syllabus for `grade` (Grades 1–5).
    public static func generate(
        section: Grade5Section,
        grade: ExamGrade = .grade5,
        seed: UInt64,
        includeFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        if grade != .grade5 {
            return Grade1To4QuestionGenerator.generate(
                section: section,
                grade: grade,
                seed: seed,
                includeFoundationRepair: includeFoundationRepair,
                pedagogicalReason: pedagogicalReason
            )
        }
        var rng = SeededRNG(seed: seed)
        let ctx = GenContext(seed: seed, foundation: includeFoundationRepair, reason: pedagogicalReason)
        switch section {
        case .keysAndScales:
            if ctx.foundation { return keySignature(ctx, &rng) }
            switch seed % 8 {
            case 0: return keySignature(ctx, &rng)
            case 1: return minorScale(ctx, &rng)
            case 2: return technicalDegree(ctx, &rng)
            case 3: return chromaticScale(ctx, &rng)
            case 4: return relativeKey(ctx, &rng)
            case 5: return keySignatureLayout(ctx, &rng)
            case 6: return keyFromUnkeyedMelody(ctx, &rng)
            default: return writtenScaleCheck(ctx, &rng)
            }
        case .pitchAndTransposition:
            if ctx.foundation { return clefReading(ctx, &rng) }
            switch seed % 7 {
            case 0: return clefReading(ctx, &rng)
            case 1: return transposingInstrument(ctx, &rng)
            case 2: return enharmonic(ctx, &rng)
            case 3: return clefTransposition(ctx, &rng)
            case 4: return seed % 14 == 4 ? clefReading(ctx, &rng, keyed: true) : instrumentsAndVoices(ctx, &rng, atomFamily: "satb_voice")
            case 5: return melodyTransposition(ctx, &rng)
            default: return pitchComparison(ctx, &rng)
            }
        case .rhythm:
            switch seed % 8 {
            case 0: return metreClassification(ctx, &rng)
            case 1: return irregularGrouping(ctx, &rng)
            case 2: return tuplet(ctx, &rng)
            case 3: return simpleCompoundRewrite(ctx, &rng)
            case 4: return barCompletion(ctx, &rng)
            case 5: return visualBeamingGrouping(ctx, &rng)
            case 6: return barlinePlacement(ctx, &rng)
            default: return noteValuesGrade5(ctx, &rng)
            }
        case .intervals:
            return seed % 3 == 2 ? intervalConstruction(ctx, &rng) : interval(ctx, &rng)
        case .chordsAndCadences:
            switch seed % 6 {
            case 0: return chordInversion(ctx, &rng, mode: .major)
            case 1: return chordInversion(ctx, &rng, mode: .minor)
            case 2: return cadence(ctx, &rng)
            case 3: return cadenceChoice(ctx, &rng)
            case 4: return grandStaffChordInversion(ctx, &rng)
            default: return melodyCadenceHarmonization(ctx, &rng)
            }
        case .termsAndSigns:
            if ctx.foundation { return termMeaning(ctx, &rng) }
            switch seed % 4 {
            case 0: return termMeaning(ctx, &rng)
            case 1: return termFromMeaning(ctx, &rng)
            case 2: return ornament(ctx, &rng)
            default: return instrumentsAndVoices(ctx, &rng)
            }
        case .musicInContext:
            return musicInContext(ctx, &rng)
        }
    }

    /// Generates a question for a specific curriculum atom (e.g. `chord:V:b`, `key_sig:F#_major`, `term:morendo`).
    /// Unknown atoms fall back to their section, so every emitted `atomID` routes back to the same family.
    public static func generate(
        forAtomID atomID: String,
        grade: ExamGrade = .grade5,
        seed: UInt64,
        isFoundationRepair: Bool = false,
        pedagogicalReason: String? = nil
    ) -> ExerciseQuestion {
        let section = Self.section(forAtomID: atomID)
        guard grade == .grade5 else {
            return Grade1To4QuestionGenerator.generate(forAtomID: atomID, grade: grade, seed: seed, isFoundationRepair: isFoundationRepair, pedagogicalReason: pedagogicalReason)
        }
        var rng = SeededRNG(seed: seed)
        let ctx = GenContext(seed: seed, foundation: isFoundationRepair, reason: pedagogicalReason)
        let parts = atomID.split(separator: ":").map(String.init)
        let arg = parts.count > 1 ? parts[1] : nil
        switch parts.first ?? "" {
        case "key_sig": return keySignature(ctx, &rng, target: arg.flatMap(KeySignature.from(id:)))
        case "key_sig_layout": return keySignatureLayout(ctx, &rng, targetClef: arg.flatMap(Clef.init(rawValue:)))
        case "key_deduce": return keyFromUnkeyedMelody(ctx, &rng, target: arg.flatMap(KeySignature.from(id:)))
        case "scale_visual": return writtenScaleCheck(ctx, &rng, target: arg.flatMap(KeySignature.from(id:)))
        case "relative": return relativeKey(ctx, &rng)
        case "scale":
            let key = arg.map { $0.replacingOccurrences(of: "_harmonic", with: "").replacingOccurrences(of: "_melodic", with: "") }
            return minorScale(ctx, &rng, target: key.flatMap(KeySignature.from(id:)), melodic: arg.map { $0.hasSuffix("_melodic") })
        case "major_steps": return technicalDegree(ctx, &rng, target: arg.flatMap { KeySignature.from(id: "\($0)_major") })
        case "degree": return technicalDegree(ctx, &rng, target: arg.flatMap(KeySignature.from(id:)))
        case "chromatic": return chromaticScale(ctx, &rng)
        case "note_read": return clefReading(ctx, &rng, clef: arg.flatMap(Clef.init(rawValue:)))
        case "note_read_keyed": return clefReading(ctx, &rng, keyed: true, clef: arg.flatMap(Clef.init(rawValue:)))
        case "transpose_instrument": return transposingInstrument(ctx, &rng, family: arg)
        case "transpose_melody": return melodyTransposition(ctx, &rng, intervalTag: arg)
        case "pitch_compare": return pitchComparison(ctx, &rng, pairTag: arg)
        case "enharmonic": return enharmonic(ctx, &rng)
        case "transpose": return clefTransposition(ctx, &rng)
        case "metre": return metreClassification(ctx, &rng, target: arg)
        case "grouping": return irregularGrouping(ctx, &rng, target: arg)
        case "tuplet": return tuplet(ctx, &rng, target: arg.flatMap(Int.init))
        case "rewrite": return simpleCompoundRewrite(ctx, &rng)
        case "bar_completion": return barCompletion(ctx, &rng)
        case "beaming": return visualBeamingGrouping(ctx, &rng, targetTS: arg)
        case "barlines": return barlinePlacement(ctx, &rng, targetTS: arg)
        case "values_g5": return noteValuesGrade5(ctx, &rng, target: arg)
        case "interval_simple", "interval_compound": return interval(ctx, &rng, number: arg.flatMap(Int.init))
        case "interval_write": return intervalConstruction(ctx, &rng, number: arg.flatMap(Int.init))
        case "chord", "chord_minor":
            let degree = arg.flatMap { ["I": 1, "II": 2, "IV": 4, "V": 5][$0] }
            let inversion = parts.count > 2 ? ["a": 0, "b": 1, "c": 2][parts[2]] : nil
            return chordInversion(ctx, &rng, mode: parts[0] == "chord" ? .major : .minor, degree: degree, inversion: inversion)
        case "chord_4part":
            let degree = arg.flatMap { ["I": 1, "II": 2, "IV": 4, "V": 5][$0] }
            let inversion = parts.count > 2 ? ["a": 0, "b": 1, "c": 2][parts[2]] : nil
            return grandStaffChordInversion(ctx, &rng, degree: degree, inversion: inversion)
        case "cadence": return cadence(ctx, &rng, target: arg.flatMap(CadenceType.init(rawValue:)))
        case "cadence_choose": return cadenceChoice(ctx, &rng, target: arg.flatMap(CadenceType.init(rawValue:)))
        case "cadence_melody": return melodyCadenceHarmonization(ctx, &rng, patternTag: arg)
        case "term": return termMeaning(ctx, &rng, slug: arg)
        case "term_reverse": return termFromMeaning(ctx, &rng, slug: arg)
        case "ornament": return ornament(ctx, &rng, target: arg)
        case "satb_voice", "voice_type", "instrument_clef_upper", "instrument_sound", "instrument":
            return instrumentsAndVoices(ctx, &rng, atomFamily: parts[0], target: arg)
        case "context", "find_bar":
            let kinds = ["highest_note": 0, "highest": 0, "lowest_note": 1, "lowest": 1, "time_sig": 2, "interval": 3, "key": 4, "longest": 5, "transposition": 6, "dynamic_term": 7, "true_false": 8, "rhythm_compare": 9, "bar_feature": 10, "bar_compare": 11, "count_feature": 12, "shortest_or_tie": 13, "score_marking": 14, "instrument_range": 15]
            var scope = ContextScope()
            if let kind = arg.flatMap({ kinds[$0] }) { scope.kinds = [kind] }
            return musicInContext(ctx, &rng, scope: scope)
        default:
            return generate(section: section, grade: grade, seed: seed, includeFoundationRepair: isFoundationRepair, pedagogicalReason: pedagogicalReason)
        }
    }

    static let atomFamilySections: [String: Grade5Section] = [
        "key_sig": .keysAndScales, "key_sig_layout": .keysAndScales, "key_deduce": .keysAndScales, "scale_visual": .keysAndScales,
        "relative": .keysAndScales, "scale": .keysAndScales, "major_steps": .keysAndScales, "degree": .keysAndScales, "chromatic": .keysAndScales, "scale_degree": .keysAndScales,
        "note_read": .pitchAndTransposition, "note_read_keyed": .pitchAndTransposition,
        "transpose_instrument": .pitchAndTransposition, "transpose_melody": .pitchAndTransposition, "pitch_compare": .pitchAndTransposition,
        "enharmonic": .pitchAndTransposition, "transpose": .pitchAndTransposition,
        "metre": .rhythm, "values": .rhythm, "values_g5": .rhythm, "grouping": .rhythm, "tuplet": .rhythm, "rewrite": .rhythm, "bar_completion": .rhythm, "beaming": .rhythm, "barlines": .rhythm,
        "interval_simple": .intervals, "interval_compound": .intervals, "interval_write": .intervals,
        "chord": .chordsAndCadences, "chord_4part": .chordsAndCadences, "tonic_triad": .chordsAndCadences, "chord_minor": .chordsAndCadences, "cadence": .chordsAndCadences, "cadence_choose": .chordsAndCadences, "cadence_melody": .chordsAndCadences,
        "term": .termsAndSigns, "term_reverse": .termsAndSigns, "ornament": .termsAndSigns,
        "satb_voice": .pitchAndTransposition, "voice_type": .termsAndSigns, "instrument_clef_upper": .termsAndSigns,
        "instrument_sound": .termsAndSigns, "instrument": .termsAndSigns,
        "context": .musicInContext, "find_bar": .musicInContext,
    ]

    static func section(forAtomID atomID: String) -> Grade5Section {
        // Grades 1–4 prefix atoms with "gN:".
        let parts = atomID.split(separator: ":").map(String.init)
        let familyIndex = parts.first.map { $0.count == 2 && $0.hasPrefix("g") } == true ? 1 : 0
        if parts.indices.contains(familyIndex), let section = atomFamilySections[parts[familyIndex]] {
            return section
        }
        return CurriculumStore.shared.lesson(containingAtom: atomID)?.section ?? .keysAndScales
    }

    /// Kept for Grades 1–4 call sites.
    static func shuffleOptions(correct: String, distractors: [String], rng: inout SeededRNG) -> ([String], Int) {
        QuestionFactory.shuffleOptions(correct: correct, distractors: distractors, rng: &rng)
    }
}
