import Foundation
import Testing
@testable import MusicTheoryCore

@Suite("World-class Grades 1–5 generator audit")
struct WorldClassGeneratorAuditTests {
    static let sections: [Grade5Section] = [
        .keysAndScales,
        .pitchAndTransposition,
        .rhythm,
        .intervals,
        .chordsAndCadences,
        .termsAndSigns,
    ]
    static let seeds: Range<UInt64> = 0..<200
    static let forbiddenASCII = ["F# ", "Gb ", "D# ", "Eb ", "Cx"]
    static let leakedUK = ["crotchet", "minim", "quaver", "semibreve", "barline", "stave"]

    @Test("Seeds 0..<200 across Grades 1–5 Sections 1–6 pass pedagogy, diagnostics, US localization, and Unicode accidental invariants")
    func globalInvariantsAndUSLocalization() {
        for grade in ExamGrade.allCases {
            for section in Self.sections {
                for seed in Self.seeds {
                    let q = Grade5QuestionGenerator.generate(section: section, grade: grade, seed: seed)
                    let tag = "G\(grade.rawValue) \(section.rawValue) seed \(seed): \(q.atomID)"

                    #expect(q.options.count == 4, "\(tag)")
                    #expect(Set(q.options.map { $0.lowercased() }).count == 4, "\(tag)")
                    #expect(q.options.indices.contains(q.correctIndex), "\(tag)")

                    for idx in q.options.indices where idx != q.correctIndex {
                        guard let diag = q.diagnostic(forSelectedIndex: idx) else {
                            Issue.record("Missing diagnostic \(tag) option \(idx)")
                            continue
                        }
                        #expect(diag.deterministicExplanation.count >= 25, "\(tag) short explanation: \(diag.deterministicExplanation)")
                        #expect(!diag.socraticPrompt.isEmpty, "\(tag)")
                        #expect(!diag.reasoningChips.isEmpty, "\(tag)")
                    }

                    let rawCopy = ([q.prompt, q.baseExplanation] + q.options).joined(separator: " ")
                    for bad in Self.forbiddenASCII {
                        #expect(!rawCopy.contains(bad), "\(tag) ASCII accidental '\(bad)'")
                    }

                    let us = q.applying(terminology: .us)
                    #expect(us.correctIndex == q.correctIndex, "\(tag)")
                    #expect(us.optionStaves == q.optionStaves, "\(tag)")
                    let usCopy = ([us.prompt, us.baseExplanation] + us.options)
                        .joined(separator: " ")
                        .lowercased()
                        .replacingOccurrences(of: "staves", with: "")
                    for uk in Self.leakedUK {
                        #expect(!usCopy.contains(uk), "\(tag) leaked UK '\(uk)' in US copy: \(usCopy)")
                    }
                    #expect(!usCopy.contains(" a eighth"), "\(tag) bad article in US copy")
                }
            }
        }
    }

    @Test("Grade 2 stays strictly harmonic minor while covering triplets, /2 /8 metres, and ledger lines")
    func grade2SyllabusMilestones() {
        var sawTriplet = false
        var sawHalfOrEighthMetre = false
        var sawLedger = false
        var sawHarmonicMinor = false

        for seed in Self.seeds {
            let kq = Grade5QuestionGenerator.generate(section: .keysAndScales, grade: .grade2, seed: seed)
            #expect(!kq.prompt.localizedCaseInsensitiveContains("melodic minor"), "G2 leaked melodic minor: \(kq.prompt)")
            if kq.prompt.localizedCaseInsensitiveContains("harmonic minor") { sawHarmonicMinor = true }

            let pq = Grade5QuestionGenerator.generate(section: .pitchAndTransposition, grade: .grade2, seed: seed)
            if pq.prompt.contains("ledger-line") { sawLedger = true }
            if let clef = pq.stave?.clef { #expect(clef == .treble || clef == .bass) }

            let rq = Grade5QuestionGenerator.generate(section: .rhythm, grade: .grade2, seed: seed)
            if rq.atomID.contains("tuplet:3") { sawTriplet = true }
            if ["2/2", "3/2", "4/2", "3/8"].contains(where: { rq.atomID.contains($0) }) { sawHalfOrEighthMetre = true }
        }
        #expect(sawHarmonicMinor && sawLedger && sawTriplet && sawHalfOrEighthMetre)
    }

    @Test("Grade 3 covers compound 6/8 9/8 12/8, melodic minor asc/desc, octave transposition, anacrusis, and M/m/P melodic intervals")
    func grade3SyllabusMilestones() {
        var compoundSeen = Set<String>()
        var sawMelodicUp = false
        var sawMelodicDown = false
        var sawOctaveTrans = false
        var sawAnacrusis = false
        var sawMelodicInterval = false

        for seed in Self.seeds {
            let kq = Grade5QuestionGenerator.generate(section: .keysAndScales, grade: .grade3, seed: seed)
            if kq.prompt.contains("melodic minor ascending") { sawMelodicUp = true }
            if kq.prompt.contains("melodic minor descending") { sawMelodicDown = true }

            let pq = Grade5QuestionGenerator.generate(section: .pitchAndTransposition, grade: .grade3, seed: seed)
            if pq.atomID.contains("transpose:octave") { sawOctaveTrans = true }

            let rq = Grade5QuestionGenerator.generate(section: .rhythm, grade: .grade3, seed: seed)
            for sig in ["6/8", "9/8", "12/8"] where rq.atomID.contains(sig) { compoundSeen.insert(sig) }
            if rq.prompt.contains("anacrusis") { sawAnacrusis = true }

            let iq = Grade5QuestionGenerator.generate(section: .intervals, grade: .grade3, seed: seed)
            if iq.prompt.contains("melodic interval") { sawMelodicInterval = true }
            #expect(iq.options.allSatisfy { !$0.contains("Augmented") && !$0.contains("Diminished") })
        }
        #expect(compoundSeen == Set(["6/8", "9/8", "12/8"]))
        #expect(sawMelodicUp && sawMelodicDown && sawOctaveTrans && sawAnacrusis && sawMelodicInterval)
    }

    @Test("Grade 4 covers 6/4 9/4 /16 metres, breves, double-dots, duplets, alto clef, enharmonics, chromatic, aug/dim, primary triads, and instruments")
    func grade4SyllabusMilestones() {
        var compoundSeen = Set<String>()
        var sawBreveOrDoubleDot = false
        var sawDuplet = false
        var sawAlto = false
        var sawEnharmonic = false
        var sawChromatic = false
        var sawTechDegree = false
        var sawAugOrDim = false
        var sawPrimary = false
        var sawInstrument = false
        var sawOrnament = false

        for seed in Self.seeds {
            let kq = Grade5QuestionGenerator.generate(section: .keysAndScales, grade: .grade4, seed: seed)
            if kq.atomID.contains("chromatic") { sawChromatic = true }
            if kq.atomID.contains("degree:") || kq.atomID.contains("major_steps:") { sawTechDegree = true }

            let pq = Grade5QuestionGenerator.generate(section: .pitchAndTransposition, grade: .grade4, seed: seed)
            if pq.stave?.clef == .alto { sawAlto = true }
            #expect(pq.stave?.clef != .tenor)
            if pq.atomID.contains("enharmonic") { sawEnharmonic = true }

            let rq = Grade5QuestionGenerator.generate(section: .rhythm, grade: .grade4, seed: seed)
            for sig in ["6/4", "9/4", "6/16", "9/16", "12/16"] where rq.atomID.contains(sig) { compoundSeen.insert(sig) }
            if rq.atomID.contains("breve") || rq.atomID.contains("double-dotted") { sawBreveOrDoubleDot = true }
            if rq.atomID.contains("tuplet:2") { sawDuplet = true }

            let iq = Grade5QuestionGenerator.generate(section: .intervals, grade: .grade4, seed: seed)
            if iq.options.contains(where: { $0.contains("Augmented") || $0.contains("Diminished") }) { sawAugOrDim = true }

            let cq = Grade5QuestionGenerator.generate(section: .chordsAndCadences, grade: .grade4, seed: seed)
            if cq.atomID.contains(":chord:") { sawPrimary = true }

            let tq = Grade5QuestionGenerator.generate(section: .termsAndSigns, grade: .grade4, seed: seed)
            if tq.atomID.contains(":instrument") { sawInstrument = true }
            if tq.atomID.contains(":ornament:") { sawOrnament = true }
        }
        #expect(compoundSeen.count >= 4)
        #expect(sawBreveOrDoubleDot && sawDuplet && sawAlto && sawEnharmonic && sawChromatic && sawTechDegree)
        #expect(sawAugOrDim && sawPrimary && sawInstrument && sawOrnament)
    }

    @Test("Grade 5 covers E♭ transposing instruments with exact pitch math and round-trips cleanly")
    func grade5EbTransposingInstruments() {
        var sawEbInSection = false
        for seed in Self.seeds {
            let q = Grade5QuestionGenerator.generate(section: .pitchAndTransposition, grade: .grade5, seed: seed)
            if q.atomID == "transpose_instrument:eb" {
                sawEbInSection = true
                #expect(q.interactionMode == .pitchProduction)
                #expect(q.expectedPitchName != nil)
            }
        }
        #expect(sawEbInSection)

        var sawAltoSax = false
        var sawEbClarinet = false
        for seed: UInt64 in 1...60 {
            let q = Grade5QuestionGenerator.generate(forAtomID: "transpose_instrument:eb", grade: .grade5, seed: seed)
            #expect(q.section == .pitchAndTransposition)
            #expect(q.atomID == "transpose_instrument:eb")
            guard let given = q.stave?.notes.first?.pitches.first,
                  let expected = ExerciseQuestion.parsePitchClass(q.correctAnswer) else {
                Issue.record("Missing pitch on seed \(seed)")
                continue
            }
            let expectedPitch = Pitch(letter: expected.letter, accidental: expected.accidental, octave: 4)
            let semitoneDelta = ((expectedPitch.midiNumber - given.midiNumber) % 12 + 12) % 12
            let toWritten = q.prompt.contains("Which note should be written")
            if q.prompt.contains("Alto saxophone") || q.prompt.contains("Tenor horn") {
                sawAltoSax = true
                #expect(semitoneDelta == (toWritten ? 9 : 3), "\(q.prompt) \(given.pitchClassName) -> \(q.correctAnswer)")
            } else if q.prompt.contains("Clarinet in E♭") {
                sawEbClarinet = true
                #expect(semitoneDelta == (toWritten ? 9 : 3), "\(q.prompt) \(given.pitchClassName) -> \(q.correctAnswer)")
            }
        }
        #expect(sawAltoSax && sawEbClarinet)
    }

    @Test("Grade 5 covers minor IIb & raised-7th V on both single and grand-staff chords with ordered bass < tenor")
    func grade5MinorChordsAndGrandStaff() {
        var sawMinorIIb = false
        var sawMinorV = false
        var sawGrandStaffMinor = false
        var sawGrandStaffMinorV = false

        for seed in Self.seeds {
            let q = Grade5QuestionGenerator.generate(section: .chordsAndCadences, grade: .grade5, seed: seed)
            if q.atomID == "chord_minor:II:b" { sawMinorIIb = true }
            if q.atomID.hasPrefix("chord_minor:V:") { sawMinorV = true }
            if q.atomID.hasPrefix("chord_4part:") {
                if let key = q.stave?.keySignature, key.mode == .minor {
                    sawGrandStaffMinor = true
                    if q.atomID.hasPrefix("chord_4part:V:") { sawGrandStaffMinorV = true }
                }
                if let lower = q.stave?.secondaryNotes {
                    for chord in lower {
                        #expect(chord.pitches.count == 2)
                        #expect(chord.pitches[0] < chord.pitches[1], "Bass must sit below tenor: \(chord.pitches)")
                    }
                }
            }
        }
        #expect(sawMinorIIb && sawMinorV && sawGrandStaffMinor && sawGrandStaffMinorV)
    }

    @Test("Grade 5 covers sextuplets, quintuplets, 6/4–12/16 rhythms, compound 15ths, 6♯/6♭ layouts, and varied-clef ornaments")
    func grade5AdvancedCoverage() {
        var sawQuintuplet = false
        var sawSextuplet = false
        var ornamentClefs = Set<Clef>()
        var ornamentPitches = Set<NoteLetter>()
        var sawSixAccidentals = false
        var sawCompound15th = false
        var barlineMetres = Set<String>()
        var rewritePrompts = Set<String>()

        for seed in Self.seeds {
            let rq = Grade5QuestionGenerator.generate(section: .rhythm, grade: .grade5, seed: seed)
            if rq.atomID == "tuplet:5" { sawQuintuplet = true }
            if rq.atomID == "tuplet:6" { sawSextuplet = true }
            if rq.atomID.hasPrefix("barlines:") { barlineMetres.insert(String(rq.atomID.dropFirst(9))) }
            if rq.atomID == "rewrite:simple_compound" && rq.optionStaves != nil { rewritePrompts.insert(rq.prompt) }

            let tq = Grade5QuestionGenerator.generate(section: .termsAndSigns, grade: .grade5, seed: seed)
            if tq.atomID.hasPrefix("ornament:"), let stave = tq.stave, let p = stave.notes.first?.pitches.first {
                ornamentClefs.insert(stave.clef)
                ornamentPitches.insert(p.letter)
            }

            let kq = Grade5QuestionGenerator.generate(section: .keysAndScales, grade: .grade5, seed: seed)
            if kq.atomID.hasPrefix("key_sig_layout:"), let count = kq.stave?.keySignature?.accidentalsCount ?? kq.optionStaves?.first?.keySignature?.accidentalsCount, abs(count) == 6 {
                sawSixAccidentals = true
            }

            let iq = Grade5QuestionGenerator.generate(section: .intervals, grade: .grade5, seed: seed)
            if iq.atomID == "interval_compound:15" || iq.atomID == "interval_write:15" { sawCompound15th = true }
        }
        #expect(sawQuintuplet && sawSextuplet)
        #expect(barlineMetres.count >= 5)
        #expect(rewritePrompts.count >= 3)
        #expect(ornamentClefs.count >= 3)
        #expect(ornamentPitches.count >= 3)
        #expect(sawSixAccidentals)
        #expect(sawCompound15th)
    }

    @Test("Boundary seeds and unknown/empty atoms fail gracefully into valid questions")
    func boundariesAndFallbacks() {
        for seed: UInt64 in [0, 1, 199, 200, UInt64.max] {
            let q = Grade5QuestionGenerator.generate(section: .rhythm, grade: .grade5, seed: seed)
            #expect(q.options.count == 4)
            #expect(q.options.indices.contains(q.correctIndex))
        }
        for atom in ["", "unknown_family:foo", "g4:unknown:bar"] {
            let grade: ExamGrade = atom.hasPrefix("g4:") ? .grade4 : .grade5
            let q = Grade5QuestionGenerator.generate(forAtomID: atom, grade: grade, seed: 7)
            #expect(q.options.count == 4)
            #expect(q.options.indices.contains(q.correctIndex))
        }
    }
}
