import Foundation

// MARK: - Rhythm (10 marks)

extension Grade5QuestionGenerator {
    struct Metre {
        let ts: TimeSignature
        let kind: String   // Simple / Compound / Irregular
        let beats: String  // duple / triple / quadruple / quintuple / septuple
        let bar: [Double]  // one full bar in crotchet units

        var label: String { "\(kind) \(beats)" }
    }

    static let metres: [Metre] = [
        Metre(ts: TimeSignature(2, 4), kind: "Simple", beats: "duple", bar: [1, 1]),
        Metre(ts: TimeSignature(3, 4), kind: "Simple", beats: "triple", bar: [1, 1, 1]),
        Metre(ts: TimeSignature(4, 4), kind: "Simple", beats: "quadruple", bar: [1, 1, 1, 1]),
        Metre(ts: TimeSignature(2, 2), kind: "Simple", beats: "duple", bar: [2, 2]),
        Metre(ts: TimeSignature(3, 2), kind: "Simple", beats: "triple", bar: [2, 2, 2]),
        Metre(ts: TimeSignature(4, 2), kind: "Simple", beats: "quadruple", bar: [2, 2, 2, 2]),
        Metre(ts: TimeSignature(3, 8), kind: "Simple", beats: "triple", bar: [0.5, 0.5, 0.5]),
        Metre(ts: TimeSignature(6, 8), kind: "Compound", beats: "duple", bar: [1.5, 1.5]),
        Metre(ts: TimeSignature(9, 8), kind: "Compound", beats: "triple", bar: [1.5, 1.5, 1.5]),
        Metre(ts: TimeSignature(12, 8), kind: "Compound", beats: "quadruple", bar: [1.5, 1.5, 1.5, 1.5]),
        Metre(ts: TimeSignature(6, 4), kind: "Compound", beats: "duple", bar: [3, 3]),
        Metre(ts: TimeSignature(9, 4), kind: "Compound", beats: "triple", bar: [3, 3, 3]),
        Metre(ts: TimeSignature(6, 16), kind: "Compound", beats: "duple", bar: [0.75, 0.75]),
        Metre(ts: TimeSignature(9, 16), kind: "Compound", beats: "triple", bar: [0.75, 0.75, 0.75]),
        Metre(ts: TimeSignature(12, 16), kind: "Compound", beats: "quadruple", bar: [0.75, 0.75, 0.75, 0.75]),
        Metre(ts: TimeSignature(5, 4), kind: "Irregular", beats: "quintuple", bar: [3, 2]),
        Metre(ts: TimeSignature(7, 4), kind: "Irregular", beats: "septuple", bar: [1, 1, 1, 1, 1, 1, 1]),
        Metre(ts: TimeSignature(5, 8), kind: "Irregular", beats: "quintuple", bar: [1.5, 1]),
        Metre(ts: TimeSignature(7, 8), kind: "Irregular", beats: "septuple", bar: [1, 1, 1.5]),
    ]

    static func barNotes(_ durations: [Double], rng: inout SeededRNG) -> [StaveNote] {
        let pitches: [NoteLetter] = [.g, .a, .b, .c, .d]
        return durations.map { d in
            let letter = rng.pick(pitches)
            return StaveNote(pitches: [Pitch(letter: letter, octave: [.c, .d].contains(letter) ? 5 : 4)], duration: d)
        }
    }

    static func metreClassification(_ ctx: GenContext, _ rng: inout SeededRNG, target: String? = nil, pool: [Metre]? = nil) -> ExerciseQuestion {
        let scope = pool ?? metres
        let irregular = scope.filter { $0.kind == "Irregular" }
        let regular = scope.filter { $0.kind != "Irregular" }
        let metre = metres.first { $0.ts.display == target }
            ?? ((rng.chance(0.4) && !irregular.isEmpty) || regular.isEmpty ? rng.pick(irregular) : rng.pick(regular))
        let beatsCount = metre.bar.count
        let explanation: String = switch metre.kind {
        case "Simple": "\(metre.ts.display) has \(beatsCount) beats in a bar, and each beat divides into two, so it is simple \(metre.beats) time."
        case "Compound": "\(metre.ts.display) has \(beatsCount) dotted beats in a bar, and each beat divides into three, so it is compound \(metre.beats) time."
        default: "\(metre.ts.display) has \(metre.ts.numerator) beats that can't be split into equal groups of 2 or 3, so it is irregular \(metre.beats) time."
        }
        // ABRSM Q1.1 authentic mode: deduce the missing time signature from an unlabelled bar.
        if target == nil && rng.chance(0.55) {
            let distractorPool = scope.count >= 4 ? scope : metres.filter { !irregular.isEmpty || $0.kind != "Irregular" }
            let distractors = distractorPool.filter { $0.ts.display != metre.ts.display }
                .shuffled(using: &rng)
                .map(\.ts.display)
            return QuestionFactory.make(
                id: "g5_rhythm_\(ctx.seed)",
                section: .rhythm,
                atomID: "metre:\(metre.ts.display)",
                prompt: "Which time signature matches this unlabelled bar?",
                stave: StaveScore(clef: .treble, timeSignature: nil, notes: barNotes(metre.bar, rng: &rng)),
                correct: metre.ts.display,
                distractors: distractors,
                rng: &rng,
                feedback: .init(
                    category: .irregularBeaming,
                    explanation: explanation,
                    socratic: "Add up the total duration of the notes in quavers (or crotchets) and check how they group into beats.",
                    chips: ["Add the note values", "Check dotted beats", "Walk me through it"]
                ),
                confusableGroupID: "simple_compound_irregular",
                reason: ctx.reason
            )
        }
        let counts = ["duple", "triple", "quadruple"]
        var distractors: [String]
        if metre.kind == "Irregular" {
            let other = metre.beats == "quintuple" ? "septuple" : "quintuple"
            distractors = ["Irregular \(other)", metre.beats == "quintuple" ? "Compound duple" : "Compound triple", rng.pick(["Simple duple", "Simple triple", "Simple quadruple"])]
        } else {
            let swapped = metre.kind == "Simple" ? "Compound" : "Simple"
            let otherCount = rng.pick(counts.filter { $0 != metre.beats })
            let irregularOption = irregular.isEmpty ? nil : "Irregular \(rng.pick(["quintuple", "septuple"]))"
            distractors = ["\(swapped) \(metre.beats)", "\(metre.kind) \(otherCount)", irregularOption, "\(swapped) \(otherCount)", "\(metre.kind) \(counts.first { $0 != metre.beats && $0 != otherCount } ?? "duple")"].compactMap { $0 }
        }
        return QuestionFactory.make(
            id: "g5_rhythm_\(ctx.seed)",
            section: .rhythm,
            atomID: "metre:\(metre.ts.display)",
            prompt: "How would you describe the time signature \(metre.ts.display)?",
            stave: StaveScore(clef: .treble, timeSignature: metre.ts, notes: barNotes(metre.bar, rng: &rng)),
            correct: metre.label,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: explanation,
                socratic: "Is the top number 2, 3 or 4 (simple), 6, 9 or 12 (compound), or 5 or 7 (irregular)?",
                chips: ["Divide the top number by 3?", "Count the beats", "Walk me through it"]
            ),
            confusableGroupID: "simple_compound_irregular",
            reason: ctx.reason
        )
    }

    static func irregularGrouping(_ ctx: GenContext, _ rng: inout SeededRNG, target: String? = nil) -> ExerciseQuestion {
        let options: [(TimeSignature, [String], [String])] = [
            (TimeSignature(5, 8), ["3+2", "2+3"], ["2+2+2", "4+1", "3+3", "1+4"]),
            (TimeSignature(7, 8), ["2+2+3", "3+2+2", "2+3+2"], ["4+3", "3+3", "3+4", "2+2+2"]),
            (TimeSignature(5, 4), ["3+2", "2+3"], ["4+1", "2+2+2", "3+3"]),
            (TimeSignature(7, 4), ["2+2+3", "3+2+2", "2+3+2"], ["4+3", "3+4", "3+3+2"]),
        ]
        let chosen = options.first { $0.0.display == target } ?? rng.pick(options)
        let unit = chosen.0.denominator == 8 ? "quaver" : "crotchet"
        let correct = rng.pick(chosen.1)
        let total = chosen.0.numerator
        return QuestionFactory.make(
            id: "g5_grouping_\(ctx.seed)",
            section: .rhythm,
            atomID: "grouping:\(chosen.0.display)",
            prompt: "Which is a correct way to group the \(unit) beats in a bar of \(chosen.0.display)?",
            stave: StaveScore(clef: .treble, timeSignature: chosen.0, notes: []),
            correct: correct,
            distractors: chosen.2.shuffled(using: &rng),
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: "Irregular bars are grouped in 2s and 3s that add up to \(total), for example \(chosen.1.joined(separator: " or ")).",
                socratic: "Do the groups add up to \(total), and does every group contain only 2 or 3 \(unit)s?",
                chips: ["Add up the groups", "Only 2s and 3s", "Walk me through it"],
                perOption: { opt in
                    let parts = opt.split(separator: "+").compactMap { Int($0) }
                    if parts.reduce(0, +) != total { return "\(opt) adds up to \(parts.reduce(0, +)), but \(chosen.0.display) has \(total) \(unit)s." }
                    return "\(opt) adds up correctly, but contains a group of \(parts.first { $0 != 2 && $0 != 3 } ?? 1). Irregular bars are grouped in 2s and 3s only."
                }
            ),
            confusableGroupID: "irregular_grouping",
            reason: ctx.reason
        )
    }

    static func tuplet(_ ctx: GenContext, _ rng: inout SeededRNG, target: Int? = nil) -> ExerciseQuestion {
        // (count, normal, name, time signature context, note name)
        let cases: [(Int, Int, String, String, String)] = [
            (5, 4, "quintuplet", "2/4", "semiquaver"),
            (5, 4, "quintuplet", "3/4", "semiquaver"),
            (5, 4, "quintuplet", "4/4", "quaver"),
            (5, 4, "quintuplet", "2/2", "quaver"),
            (6, 4, "sextuplet", "2/4", "semiquaver"),
            (6, 4, "sextuplet", "3/4", "semiquaver"),
            (6, 4, "sextuplet", "4/4", "quaver"),
            (6, 4, "sextuplet", "2/2", "quaver"),
            (7, 4, "septuplet", "4/4", "semiquaver"),
            (7, 4, "septuplet", "2/2", "quaver"),
            (3, 2, "triplet", "2/4", "quaver"),
            (3, 2, "triplet", "3/4", "quaver"),
            (3, 2, "triplet", "4/4", "semiquaver"),
            (3, 2, "triplet", "2/2", "crotchet"),
            (2, 3, "duplet", "6/8", "quaver"),
            (2, 3, "duplet", "9/8", "quaver"),
            (2, 3, "duplet", "6/4", "crotchet"),
            (2, 3, "duplet", "6/16", "semiquaver"),
            (4, 3, "quadruplet", "9/8", "quaver"),
            (4, 3, "quadruplet", "12/8", "quaver"),
        ]
        let pool = target.map { t in cases.filter { $0.0 == t } } ?? cases
        let c = pool.isEmpty ? rng.pick(cases) : rng.pick(pool)
        let (count, normal, name, ts, note) = c
        let explanation = "A \(name) fits \(count) notes into the time normally taken by \(normal) of the same value."
        var feedback = QuestionFactory.Feedback(
            category: .irregularBeaming,
            explanation: explanation,
            socratic: "How many \(note)s normally fill that space in \(ts)? The tuplet squeezes \(count) into it.",
            chips: ["Count normal subdivisions", "Tuplet = squeeze", "Walk me through it"]
        )
        let tupletDuration: Double = switch note {
        case "semiquaver": 0.25
        case "crotchet": 1.0
        default: 0.5
        }
        let tupletNotes: [StaveNote] = (0..<count).map { i in
            let letter: NoteLetter = [.g, .a, .b, .c, .d][i % 5]
            return StaveNote(pitches: [Pitch(letter: letter, octave: [.c, .d].contains(letter) ? 5 : 4)], duration: tupletDuration, tupletNumber: count)
        }
        let tsParts = ts.split(separator: "/").compactMap { Int($0) }
        let tupletStave = StaveScore(
            clef: .treble,
            timeSignature: tsParts.count == 2 ? TimeSignature(tsParts[0], tsParts[1]) : nil,
            notes: tupletNotes
        )
        if rng.chance(0.5) {
            let numbers = [count, normal - 1, normal + 1, normal * 2, 2, 3, 6].filter { $0 != normal && $0 > 0 }
            return QuestionFactory.make(
                id: "g5_tuplet_\(ctx.seed)",
                section: .rhythm,
                atomID: "tuplet:\(count)",
                prompt: "In \(ts) time, a \(name) of \(note)s lasts as long as how many ordinary \(note)s?",
                stave: tupletStave,
                correct: "\(normal) \(note)s",
                distractors: numbers.map { "\($0) \(note)\($0 == 1 ? "" : "s")" },
                rng: &rng,
                feedback: feedback,
                confusableGroupID: "duplet_triplet_quintuplet",
                reason: ctx.reason
            )
        }
        feedback.socratic = "Tuplet names count the notes in the group: duplet = 2, triplet = 3, quadruplet = 4, quintuplet = 5, sextuplet = 6, septuplet = 7."
        let names = ["duplet", "triplet", "quadruplet", "quintuplet", "sextuplet", "septuplet"]
        let near = names.filter { $0 != name }.sorted {
            abs((names.firstIndex(of: $0) ?? 0) - (names.firstIndex(of: name) ?? 0)) < abs((names.firstIndex(of: $1) ?? 0) - (names.firstIndex(of: name) ?? 0))
        }
        return QuestionFactory.make(
            id: "g5_tuplet_name_\(ctx.seed)",
            section: .rhythm,
            atomID: "tuplet:\(count)",
            prompt: "Which tuplet fits \(count) notes into the time of \(normal)?",
            stave: tupletStave,
            correct: name.capitalized,
            distractors: near.map(\.capitalized),
            rng: &rng,
            feedback: feedback,
            confusableGroupID: "duplet_triplet_quintuplet",
            reason: ctx.reason
        )
    }

    static func simpleCompoundRewrite(_ ctx: GenContext, _ rng: inout SeededRNG) -> ExerciseQuestion {
        if rng.chance(0.5) {
            return visualSimpleCompoundRewrite(ctx, &rng)
        }
        // (simple, compound, simple beat, compound beat)
        let pairs: [(String, String, String, String)] = [
            ("2/4", "6/8", "crotchet", "dotted crotchet"),
            ("3/4", "9/8", "crotchet", "dotted crotchet"),
            ("4/4", "12/8", "crotchet", "dotted crotchet"),
            ("2/2", "6/4", "minim", "dotted minim"),
            ("3/2", "9/4", "minim", "dotted minim"),
            ("3/8", "9/16", "quaver", "dotted quaver"),
        ]
        let (simple, compound, simpleBeat, compoundBeat) = rng.pick(pairs)
        let allSigs = ["2/4", "3/4", "4/4", "2/2", "3/2", "3/8", "6/8", "9/8", "12/8", "6/4", "9/4", "9/16", "6/16", "3/16"]
        let form = rng.int(in: 0...3)
        let prompt: String, correct: String, distractors: [String], explanation: String
        switch form {
        case 0:
            prompt = "A melody in \(simple) is rewritten in compound time, keeping the same number of beats in each bar. Which time signature should it use?"
            correct = compound
            let num = Int(compound.split(separator: "/")[0]) ?? 6
            let den = Int(compound.split(separator: "/")[1]) ?? 8
            distractors = ["\(num)/\(den * 2)", "\(num)/\(den / 2)", allSigs.filter { $0.hasSuffix("/\(den)") && $0 != compound }.first ?? "3/8", simple.replacingOccurrences(of: "/4", with: "/8")]
            explanation = "Each \(simpleBeat) beat in \(simple) becomes a \(compoundBeat) beat, giving \(compound) with the same number of beats."
        case 1:
            prompt = "A melody in \(compound) is rewritten in simple time, keeping the same number of beats in each bar. Which time signature should it use?"
            correct = simple
            let num = Int(simple.split(separator: "/")[0]) ?? 2
            let den = Int(simple.split(separator: "/")[1]) ?? 4
            distractors = ["\(num)/\(den * 2)", den >= 4 ? "\(num)/\(den / 2)" : "\(num * 2)/4", "\(Int(compound.split(separator: "/")[0]) ?? 6)/\(den)", allSigs.filter { $0.hasSuffix("/\(den)") && $0 != simple }.first ?? "2/4"]
            explanation = "Each \(compoundBeat) beat in \(compound) becomes a \(simpleBeat) beat, giving \(simple) with the same number of beats."
        case 2:
            prompt = "When a passage in \(simple) is rewritten in \(compound), what does each \(simpleBeat) beat become?"
            correct = "A \(compoundBeat)"
            distractors = ["A \(simpleBeat)", "A dotted quaver", "A minim", "A dotted minim", "A dotted crotchet", "A quaver"].filter { $0 != correct }
            explanation = "The beat stays the same, but compound beats are dotted, so a \(simpleBeat) beat becomes a \(compoundBeat)."
        default:
            let toCompound = rng.chance(0.5)
            if toCompound {
                prompt = "When rewriting \(simple) in \(compound), how should two equal notes that share one beat be written?"
                correct = "As a duplet"
                distractors = ["As a triplet", "As a quintuplet", "Unchanged, with no tuplet sign"]
                explanation = "A compound beat naturally divides into three, so two equal notes in one beat need a duplet sign."
            } else {
                prompt = "When rewriting \(compound) in \(simple), how should three equal notes that share one beat be written?"
                correct = "As a triplet"
                distractors = ["As a duplet", "As a quadruplet", "Unchanged, with no tuplet sign"]
                explanation = "A simple beat naturally divides into two, so three equal notes in one beat need a triplet sign."
            }
        }
        return QuestionFactory.make(
            id: "g5_rewrite_\(ctx.seed)",
            section: .rhythm,
            atomID: "rewrite:simple_compound",
            prompt: prompt,
            stave: nil,
            correct: correct,
            distractors: distractors,
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: explanation,
                socratic: "Keep the number of beats the same. Only how each beat divides (in 2 or in 3) changes.",
                chips: ["Same number of beats", "Simple ÷2, compound ÷3", "Walk me through it"]
            ),
            confusableGroupID: "simple_compound_rewrite",
            reason: ctx.reason
        )
    }

    static func barCompletion(_ ctx: GenContext, _ rng: inout SeededRNG, allowed: (TimeSignature) -> Bool = { _ in true }) -> ExerciseQuestion {
        let rests: [(String, Double)] = [
            ("Semibreve rest", 4), ("Dotted minim rest", 3), ("Minim rest", 2),
            ("Dotted crotchet rest", 1.5), ("Crotchet rest", 1), ("Dotted quaver rest", 0.75),
            ("Quaver rest", 0.5), ("Dotted semiquaver rest", 0.375), ("Semiquaver rest", 0.25),
        ]
        // Only cases where one rest is the conventional answer (no dotted rests in simple time).
        let cases: [(TimeSignature, [Double], String)] = [
            (TimeSignature(4, 4), [2], "Minim rest"),
            (TimeSignature(4, 4), [1, 1, 1], "Crotchet rest"),
            (TimeSignature(3, 4), [1, 1], "Crotchet rest"),
            (TimeSignature(2, 4), [1], "Crotchet rest"),
            (TimeSignature(2, 2), [2], "Minim rest"),
            (TimeSignature(3, 2), [4], "Minim rest"),
            (TimeSignature(4, 2), [2, 2, 2], "Minim rest"),
            (TimeSignature(3, 8), [1], "Quaver rest"),
            (TimeSignature(6, 8), [1.5], "Dotted crotchet rest"),
            (TimeSignature(6, 8), [1.5, 1], "Quaver rest"),
            (TimeSignature(9, 8), [3], "Dotted crotchet rest"),
            (TimeSignature(12, 8), [3], "Dotted minim rest"),
            (TimeSignature(6, 4), [3], "Dotted minim rest"),
            (TimeSignature(9, 4), [3, 3], "Dotted minim rest"),
            (TimeSignature(6, 16), [0.75], "Dotted quaver rest"),
            (TimeSignature(9, 16), [0.75, 0.75], "Dotted quaver rest"),
            (TimeSignature(9, 16), [0.75, 0.75, 0.5], "Semiquaver rest"),
            (TimeSignature(12, 16), [0.75, 0.75, 0.75], "Dotted quaver rest"),
            (TimeSignature(5, 8), [1.5], "Crotchet rest"),
            (TimeSignature(7, 8), [1, 1], "Dotted crotchet rest"),
            (TimeSignature(5, 4), [3], "Minim rest"),
            (TimeSignature(7, 4), [2, 2, 1], "Minim rest"),
        ]
        let (ts, filled, answer) = rng.pick(cases.filter { allowed($0.0) }.nilIfEmpty ?? cases)
        let answerValue = rests.first { $0.0 == answer }?.1 ?? 1
        let distractorPairs = rests.filter { $0.0 != answer }
            .sorted { abs($0.1 - answerValue) < abs($1.1 - answerValue) }
        let restStave: (Double) -> StaveScore = { dur in
            StaveScore(clef: .treble, notes: [StaveNote(pitches: [], duration: dur, isRest: true)])
        }
        let isCompound = ts.numerator % 3 == 0 && ts.numerator > 3
        let barLength = Double(ts.numerator) * 4.0 / Double(ts.denominator)
        let unitLabel = ts.denominator == 16 ? "semiquavers" : "quavers"
        let unitFactor = ts.denominator == 16 ? 4.0 : 2.0
        let countUnits = { (v: Double) in Int((v * unitFactor).rounded()) }
        let explanation = "1. A bar of \(ts.display) lasts \(countUnits(barLength)) \(unitLabel). 2. The notes fill \(countUnits(filled.reduce(0, +))), leaving \(countUnits(answerValue)): a \(answer.lowercased())."
            + (isCompound ? " Compound time uses dotted rests for whole beats." : "")
        return QuestionFactory.make(
            id: "g5_bar_complete_\(ctx.seed)",
            section: .rhythm,
            atomID: "bar_completion:\(ts.display)",
            prompt: "Which single rest correctly completes this bar of \(ts.display)?",
            stave: StaveScore(clef: .treble, timeSignature: ts, notes: barNotes(filled, rng: &rng)),
            correct: answer,
            distractors: distractorPairs.map(\.0),
            rng: &rng,
            feedback: .init(
                category: .irregularBeaming,
                explanation: explanation,
                socratic: "Count everything in quavers: how many does the bar hold, and how many are already used?",
                chips: ["Count in quavers", "Subtract what's there", "Walk me through it"]
            ),
            confusableGroupID: "rest_completion",
            reason: ctx.reason,
            correctStave: restStave(answerValue),
            distractorStaves: distractorPairs.map { restStave($0.1) }
        )
    }
}
