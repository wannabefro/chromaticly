import Foundation

/// Ground-truth structural representation and deterministic analysis of a Music in Context passage.
struct ContextPassage {
    let key: KeySignature
    let clef: Clef
    let metre: Grade5QuestionGenerator.Metre
    let notes: [StaveNote]
    let tempoText: String?
    let dynamicMark: String?
    let attribution: String?
    let systemBreakBar: Int?
    let tempoTerm: DeckTerm?

    var score: StaveScore {
        StaveScore(
            clef: clef,
            keySignature: key,
            timeSignature: metre.ts,
            notes: notes,
            tempoText: tempoText,
            dynamicMark: dynamicMark,
            systemBreakBar: systemBreakBar
        )
    }

    var pitches: [Pitch] { notes.filter { !$0.isRest }.flatMap(\.pitches) }
    var analysis: PassageAnalysis { PassageAnalysis(passage: self) }
}

/// Computes every structural fact directly from the engraved `StaveNote` array so answers never drift.
struct PassageAnalysis {
    let bars: [[StaveNote]]
    let barRanges: [Range<Int>]
    let restBars: Set<Int>
    let tieBars: Set<Int>
    let tonicTriadBars: Set<Int>
    let completeTonicTriadBars: Set<Int>
    let raisedLeadingNoteBars: Set<Int>
    let repeatedRhythmPairs: [(Int, Int)]
    let dynamicsByBar: [(bar: Int, mark: String)]
    let dynamicChangeBars: Set<Int>
    let articulationsByBar: [(bar: Int, articulation: StaveArticulation)]
    let ornamentsByBar: [(bar: Int, ornament: StaveOrnament)]
    let hasFermataEnd: Bool
    let endsOnTonic: Bool
    let longestSoundingDuration: Double
    let shortestSoundingDuration: Double
    let pitchClassCounts: [String: Int]
    let durationCounts: [Double: Int]
    let restCount: Int

    init(passage: ContextPassage) {
        var splitBars: [[StaveNote]] = []
        var ranges: [Range<Int>] = []
        var start = 0
        for idx in passage.notes.indices {
            if idx > 0 && passage.notes[idx].barlineBefore {
                splitBars.append(Array(passage.notes[start..<idx]))
                ranges.append(start..<idx)
                start = idx
            }
        }
        if !passage.notes.isEmpty {
            splitBars.append(Array(passage.notes[start..<passage.notes.count]))
            ranges.append(start..<passage.notes.count)
        }
        self.bars = splitBars
        self.barRanges = ranges

        var rests: Set<Int> = []
        var ties: Set<Int> = []
        var triads: Set<Int> = []
        var fullTriads: Set<Int> = []
        var raisedLeading: Set<Int> = []
        var dyns: [(bar: Int, mark: String)] = []
        var dynChanges: Set<Int> = []
        var arts: [(bar: Int, articulation: StaveArticulation)] = []
        var orns: [(bar: Int, ornament: StaveOrnament)] = []
        var pitchCounts: [String: Int] = [:]
        var durCounts: [Double: Int] = [:]
        var totalRests = 0
        var longest = 0.0
        var shortest = Double.greatestFiniteMagnitude

        let triadLetters: Set<NoteLetter> = [
            passage.key.pitch(ofDegree: 1, tonicOctave: 4).letter,
            passage.key.pitch(ofDegree: 3, tonicOctave: 4).letter,
            passage.key.pitch(ofDegree: 5, tonicOctave: 4).letter,
        ]
        let triadSet = Set([
            passage.key.pitch(ofDegree: 1, tonicOctave: 4).pitchClassName,
            passage.key.pitch(ofDegree: 3, tonicOctave: 4).pitchClassName,
            passage.key.pitch(ofDegree: 5, tonicOctave: 4).pitchClassName,
        ])
        let raisedSeventh: Pitch? = passage.key.mode == .minor
            ? passage.key.pitch(ofDegree: 7, tonicOctave: 4, raised: true)
            : nil

        for (offset, barNotes) in splitBars.enumerated() {
            let barNo = offset + 1
            if barNotes.contains(where: \.isRest) {
                rests.insert(barNo)
                totalRests += barNotes.filter(\.isRest).count
            }
            let hasIntraBarTie = barNotes.indices.dropLast().contains { i in
                barNotes[i].tiedToNext && !barNotes[i].isRest && !barNotes[i + 1].isRest
            }
            if hasIntraBarTie { ties.insert(barNo) }

            let sounding = barNotes.filter { !$0.isRest && !$0.pitches.isEmpty }
            let barPitches = sounding.flatMap(\.pitches)
            let distinctLetters = Set(barPitches.map(\.letter))
            if sounding.count >= 2 && distinctLetters.count >= 2 && barPitches.allSatisfy({
                triadSet.contains($0.pitchClassName) && triadLetters.contains($0.letter)
            }) {
                triads.insert(barNo)
                if distinctLetters.count == 3 {
                    fullTriads.insert(barNo)
                }
            }

            if let target = raisedSeventh, barPitches.contains(where: { $0.pitchClassName == target.pitchClassName }) {
                raisedLeading.insert(barNo)
            }

            for (noteIdx, note) in barNotes.enumerated() {
                let resolvedDyn = note.dynamicMark ?? ((offset == 0 && noteIdx == 0) ? passage.dynamicMark : nil)
                if let resolvedDyn, !resolvedDyn.isEmpty {
                    dyns.append((bar: barNo, mark: resolvedDyn))
                    if offset > 0 { dynChanges.insert(barNo) }
                }
                if let art = note.articulation { arts.append((bar: barNo, articulation: art)) }
                if let orn = note.ornament { orns.append((bar: barNo, ornament: orn)) }
                if !note.isRest {
                    durCounts[note.duration, default: 0] += 1
                    longest = max(longest, note.duration)
                    shortest = min(shortest, note.duration)
                    for pitch in note.pitches {
                        pitchCounts[pitch.pitchClassName, default: 0] += 1
                    }
                }
            }
        }

        var pairs: [(Int, Int)] = []
        let sigs = splitBars.map { bar in bar.map { "\($0.duration):\($0.isRest ? 1 : 0)" } }
        for i in 0..<sigs.count {
            for j in (i + 1)..<sigs.count where sigs[i] == sigs[j] {
                pairs.append((i + 1, j + 1))
            }
        }

        self.restBars = rests
        self.tieBars = ties
        self.tonicTriadBars = triads
        self.completeTonicTriadBars = fullTriads
        self.raisedLeadingNoteBars = raisedLeading
        self.repeatedRhythmPairs = pairs
        self.dynamicsByBar = dyns
        self.dynamicChangeBars = dynChanges
        self.articulationsByBar = arts
        self.ornamentsByBar = orns
        self.hasFermataEnd = passage.notes.last(where: { !$0.isRest })?.articulation == .fermata
        if let lastNote = passage.notes.last, !lastNote.isRest, let lastPitch = lastNote.pitches.last {
            self.endsOnTonic = lastPitch.pitchClassName == passage.key.tonicName
        } else {
            self.endsOnTonic = false
        }
        self.longestSoundingDuration = longest > 0 ? longest : 1.0
        self.shortestSoundingDuration = shortest < Double.greatestFiniteMagnitude ? shortest : 1.0
        self.pitchClassCounts = pitchCounts
        self.durationCounts = durCounts
        self.restCount = totalRests
    }

    func tiedPairDuration(inBar barNumber: Int) -> Double? {
        guard barNumber >= 1, barNumber <= bars.count else { return nil }
        let barNotes = bars[barNumber - 1]
        for i in barNotes.indices.dropLast() {
            if barNotes[i].tiedToNext && !barNotes[i].isRest && !barNotes[i + 1].isRest {
                return barNotes[i].duration + barNotes[i + 1].duration
            }
        }
        return nil
    }

    /// True if `barA` and `barB` share an identical left-to-right duration/rest pattern.
    func barsShareRhythm(_ barA: Int, _ barB: Int) -> Bool {
        guard barA >= 1, barB >= 1, barA <= bars.count, barB <= bars.count else { return false }
        let sigA = bars[barA - 1].map { "\($0.duration):\($0.isRest ? 1 : 0)" }
        let sigB = bars[barB - 1].map { "\($0.duration):\($0.isRest ? 1 : 0)" }
        return sigA == sigB
    }
}

enum ContextPassageBuilder {
    static let dynamicLadder: [String: Int] = [
        "pp": 1, "p": 2, "mp": 3, "mf": 4, "f": 5, "ff": 6,
    ]

    static func durationName(_ value: Double) -> String {
        switch value {
        case 0.25: "Semiquaver"
        case 0.5: "Quaver"
        case 0.75: "Dotted quaver"
        case 1.0: "Crotchet"
        case 1.5: "Dotted crotchet"
        case 2.0: "Minim"
        case 3.0: "Dotted minim"
        case 4.0: "Semibreve"
        case 6.0: "Dotted semibreve"
        default: "Crotchet"
        }
    }

    static func pluralDurationName(_ value: Double) -> String {
        switch value {
        case 0.25: "semiquavers"
        case 0.5: "quavers"
        case 0.75: "dotted quavers"
        case 1.0: "crotchets"
        case 1.5: "dotted crotchets"
        case 2.0: "minims"
        case 3.0: "dotted minims"
        case 4.0: "semibreves"
        case 6.0: "dotted semibreves"
        default: "notes"
        }
    }

    static func dynamicDescription(_ mark: String) -> String {
        switch mark {
        case "pp": "very quiet"
        case "p": "quiet"
        case "mp": "moderately quiet"
        case "mf": "moderately loud"
        case "f": "loud"
        case "ff": "very loud"
        default: mark
        }
    }

    static func ornamentLabel(_ ornament: StaveOrnament) -> String {
        switch ornament {
        case .trill: "trill"
        case .turn: "turn"
        case .upperMordent: "upper mordent"
        case .lowerMordent: "lower mordent"
        case .acciaccatura: "acciaccatura"
        case .appoggiatura: "appoggiatura"
        }
    }

    /// Generates a 4-bar or 8-bar passage with randomized bar feature placement, mid-score dynamics,
    /// articulations, optional Grade 5 ornaments, and pitches kept within 2 ledger lines for the clef.
    static func build(
        rng: inout SeededRNG,
        clef requestedClef: Clef? = nil,
        scope: Grade5QuestionGenerator.ContextScope,
        barCount: Int = 4,
        allowRepertoire: Bool = true,
        requiredKind: Int? = nil
    ) -> ContextPassage {
        if barCount == 4 && allowRepertoire && requestedClef == nil && rng.chance(0.65) {
            if let repertoire = pickRepertoire(rng: &rng, scope: scope, requiredKind: requiredKind) {
                return repertoire
            }
        }
        return procedural(rng: &rng, clef: requestedClef, scope: scope, barCount: barCount)
    }

    private static func pickRepertoire(
        rng: inout SeededRNG,
        scope: Grade5QuestionGenerator.ContextScope,
        requiredKind: Int?
    ) -> ContextPassage? {
        let keyIDs = Set(scope.keys.map(\.id))
        let clefSet = Set(scope.clefs + scope.rareClefs)
        let metreSet = Set(scope.metres.map(\.ts.display))
        let candidates = ClassicalRepertoire.allExcerpts.filter { ex in
            guard keyIDs.contains(ex.key.id),
                  clefSet.contains(ex.clef),
                  metreSet.contains(ex.timeSignature.display) else { return false }
            let hasOrnament = ex.notes.contains { $0.ornament != nil }
            if scope.maxGrade < 5 && hasOrnament { return false }
            let temp = ContextPassage(
                key: ex.key,
                clef: ex.clef,
                metre: Grade5QuestionGenerator.metres.first { $0.ts == ex.timeSignature }
                    ?? Grade5QuestionGenerator.Metre(ts: ex.timeSignature, kind: ex.metreKind, beats: ex.metreBeats, bar: [1]),
                notes: ex.notes,
                tempoText: ex.tempoText,
                dynamicMark: ex.dynamicMark,
                attribution: ex.attribution,
                systemBreakBar: nil,
                tempoTerm: nil
            )
            let a = temp.analysis
            switch requiredKind {
            case 3:
                let ps = temp.pitches
                return ps.indices.dropLast().contains { ps[$0].diatonicStep != ps[$0 + 1].diatonicStep }
            case 4:
                return a.endsOnTonic
            case 8:
                return !a.tonicTriadBars.isEmpty || !a.tieBars.isEmpty || !a.restBars.isEmpty || a.hasFermataEnd || !a.ornamentsByBar.isEmpty
            case 9:
                return !a.repeatedRhythmPairs.isEmpty
            case 10:
                return !a.tieBars.isEmpty || !a.restBars.isEmpty || !a.completeTonicTriadBars.isEmpty || !a.ornamentsByBar.isEmpty
            case 13:
                return !a.tieBars.isEmpty || a.shortestSoundingDuration < a.longestSoundingDuration
            case 14:
                return !a.ornamentsByBar.isEmpty || !a.articulationsByBar.isEmpty || Set(a.dynamicsByBar.map(\.mark)).count >= 2
            default:
                return true
            }
        }
        guard let ex = candidates.isEmpty ? nil : rng.pick(candidates) else { return nil }
        let metre = Grade5QuestionGenerator.metres.first { $0.ts == ex.timeSignature }
            ?? Grade5QuestionGenerator.Metre(ts: ex.timeSignature, kind: ex.metreKind, beats: ex.metreBeats, bar: [1])
        return ContextPassage(
            key: ex.key,
            clef: ex.clef,
            metre: metre,
            notes: ex.notes,
            tempoText: "\(ex.tempoText) — \(ex.composer)",
            dynamicMark: ex.dynamicMark,
            attribution: ex.attribution,
            systemBreakBar: nil,
            tempoTerm: nil
        )
    }

    private static func procedural(
        rng: inout SeededRNG,
        clef requestedClef: Clef?,
        scope: Grade5QuestionGenerator.ContextScope,
        barCount: Int
    ) -> ContextPassage {
        let key = rng.pick(scope.keys)
        let clef = requestedClef ?? (rng.chance(0.75) || scope.rareClefs.isEmpty ? rng.pick(scope.clefs) : rng.pick(scope.rareClefs))
        let metre = rng.pick(scope.metres.filter { $0.ts.denominator != 16 && $0.ts.denominator != 2 }.nilIfEmpty ?? scope.metres)
        let bottom = clef.bottomLineDiatonicStep
        let low = bottom - 3
        let high = bottom + 11
        let tonicBase = bottom + 1 + ((key.tonic.diatonicIndex - (bottom + 1)) % 7 + 7) % 7
        let tonicStep = tonicBase - bottom > 5 ? tonicBase - 7 : tonicBase

        func noteAt(step: Int, dur: Double, bar: Bool = false, tied: Bool = false, art: StaveArticulation? = nil, orn: StaveOrnament? = nil, dyn: String? = nil) -> StaveNote {
            let clamped = min(high, max(low, step))
            let degree = (((clamped - tonicStep) % 7) + 7) % 7 + 1
            let raise = key.mode == .minor && degree == 7
            let p = Pitch.fromDiatonicStep(clamped, accidental: key.accidental(ofDegree: degree, raised: raise))
            return StaveNote(pitches: [p], duration: dur, printedAccidental: raise ? p.accidental : nil, barlineBefore: bar, ornament: orn, articulation: art, tiedToNext: tied, dynamicMark: dyn)
        }

        let barDuration = metre.bar.reduce(0, +)
        let (d0, d1, d2): (Double, Double, Double) = barBeatTemplate(total: barDuration)

        var interior = Array(1...(max(2, barCount - 1)))
        interior.shuffle(using: &rng)
        let triadBar = interior[0]
        let restBar = interior.count > 1 ? interior[1] : 1
        let tieBar = interior.count > 2 ? interior[2] : max(1, barCount - 1)
        let echoTargetBar = interior.count > 3 ? interior[3] : (barCount >= 6 ? 5 : (triadBar == 1 ? 3 : 1))

        let dynamicPool = ["pp", "p", "mp", "mf", "f", "ff"].shuffled(using: &rng)
        let openingDyn = dynamicPool[0]
        let midDyn = dynamicPool[1]
        let lateDyn = dynamicPool[2]
        let midDynBar = barCount >= 6 ? rng.int(in: 3...5) : rng.int(in: 2...max(2, barCount - 1))
        let lateDynBar = barCount >= 6 ? rng.int(in: 6...barCount) : nil
        let artBar = rng.int(in: 1...max(1, barCount - 1))
        let chosenArt: StaveArticulation = rng.pick([.staccato, .accent, .tenuto])
        let ornBar: Int? = scope.maxGrade >= 5 && (barCount >= 6 || rng.chance(0.55)) ? rng.int(in: 1...max(1, barCount - 1)) : nil
        let chosenOrn: StaveOrnament = rng.pick([.trill, .upperMordent, .lowerMordent, .turn, .acciaccatura, .appoggiatura])
        let useFermataEnd = rng.chance(0.65)

        let tempoPool = CurriculumStore.shared.allTerms.filter { $0.category == "tempo" && $0.grade <= scope.maxGrade }
        let preferredTempo = tempoPool.filter { $0.grade == scope.maxGrade }.nilIfEmpty ?? tempoPool
        let tempoTerm = preferredTempo.isEmpty ? nil : rng.pick(preferredTempo)

        var allNotes: [StaveNote] = []
        for bar in 1...barCount {
            let isFirst = bar == 1
            let isLast = bar == barCount
            let dyn: String? = isFirst ? openingDyn : (bar == midDynBar ? midDyn : (bar == lateDynBar ? lateDyn : nil))
            let barArt: StaveArticulation? = (bar == artBar) ? chosenArt : nil
            let barOrn: StaveOrnament? = (bar == ornBar) ? chosenOrn : nil

            let barNotes: [StaveNote]
            if isLast {
                let canResolveUp = key.mode == .minor && tonicStep + 7 <= high
                let leadingStep = key.mode == .minor ? (canResolveUp ? tonicStep + 6 : tonicStep - 1) : tonicStep + 1
                let finalTonicStep = canResolveUp ? tonicStep + 7 : tonicStep
                barNotes = [
                    noteAt(step: leadingStep, dur: d0, bar: true, dyn: dyn),
                    noteAt(step: finalTonicStep, dur: d1 + d2, art: useFermataEnd ? .fermata : nil),
                ]
            } else if bar == triadBar {
                let degrees = rng.chance(0.5) ? [0, 2, 4] : [0, 4, 2]
                barNotes = [
                    noteAt(step: tonicStep + degrees[0], dur: d0, bar: !isFirst, art: barArt, orn: barOrn, dyn: dyn),
                    noteAt(step: tonicStep + degrees[1], dur: d1),
                    noteAt(step: tonicStep + degrees[2], dur: d2),
                ]
            } else if bar == restBar {
                let sA = rng.pick([1, 2, 3, 4])
                let sB = rng.pick([0, 1, 2, 3])
                barNotes = [
                    noteAt(step: tonicStep + sA, dur: d0, bar: !isFirst, art: barArt, orn: barOrn, dyn: dyn),
                    noteAt(step: tonicStep + sB, dur: d1),
                    StaveNote(pitches: [], duration: d2, isRest: true),
                ]
            } else if bar == tieBar {
                let hold = rng.pick([0, 2, 4])
                let lead = rng.pick([1, 3, 5])
                barNotes = [
                    noteAt(step: tonicStep + lead, dur: d0, bar: !isFirst, art: barArt, orn: barOrn, dyn: dyn),
                    noteAt(step: tonicStep + hold, dur: d1, tied: true),
                    noteAt(step: tonicStep + hold, dur: d2),
                ]
            } else if bar == echoTargetBar {
                let shift = rng.pick([1, 2, 3])
                barNotes = [
                    noteAt(step: tonicStep + shift, dur: d0, bar: !isFirst, art: barArt, orn: barOrn, dyn: dyn),
                    noteAt(step: tonicStep + shift + 1, dur: d1),
                    noteAt(step: tonicStep + shift + 2, dur: d2),
                ]
            } else {
                let contour = rng.int(in: 0...2)
                let (s0, s1, s2): (Int, Int, Int) = switch contour {
                case 0: (1, 2, 3)
                case 1: (4, 3, 2)
                default: (2, 4, 3)
                }
                if rng.chance(0.45) && bar != echoTargetBar {
                    barNotes = [
                        noteAt(step: tonicStep + s0, dur: d0, bar: !isFirst, art: barArt, orn: barOrn, dyn: dyn),
                        noteAt(step: tonicStep + s1, dur: d1 + d2),
                    ]
                } else {
                    barNotes = [
                        noteAt(step: tonicStep + s0, dur: d0, bar: !isFirst, art: barArt, orn: barOrn, dyn: dyn),
                        noteAt(step: tonicStep + s1, dur: d1),
                        noteAt(step: tonicStep + s2, dur: d2),
                    ]
                }
            }
            allNotes.append(contentsOf: barNotes)
        }

        let tempoText = tempoTerm?.term ?? rng.pick(["Allegro", "Andante", "Moderato", "Adagio"])
        return ContextPassage(
            key: key,
            clef: clef,
            metre: metre,
            notes: allNotes,
            tempoText: tempoText,
            dynamicMark: openingDyn,
            attribution: nil,
            systemBreakBar: barCount > 4 ? 5 : nil,
            tempoTerm: tempoTerm
        )
    }

    private static func barBeatTemplate(total: Double) -> (Double, Double, Double) {
        if abs(total - 2.0) < 0.01 { return (1.0, 0.5, 0.5) }
        if abs(total - 1.5) < 0.01 { return (0.5, 0.5, 0.5) }
        if abs(total - 3.0) < 0.01 { return (1.0, 1.0, 1.0) }
        if abs(total - 4.0) < 0.01 { return (2.0, 1.0, 1.0) }
        if abs(total - 4.5) < 0.01 { return (1.5, 1.5, 1.5) }
        if abs(total - 5.0) < 0.01 { return (2.0, 2.0, 1.0) }
        if abs(total - 6.0) < 0.01 { return (3.0, 1.5, 1.5) }
        if abs(total - 7.0) < 0.01 { return (3.0, 2.0, 2.0) }
        let half = max(0.5, total / 2.0)
        return (half, half / 2.0, half / 2.0)
    }
}
