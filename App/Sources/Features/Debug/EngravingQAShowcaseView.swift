#if DEBUG
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Debug-only visual inspection gallery launched via `--qa-engraving-showcase`
/// to verify every Bravura SMuFL glyph, multi-bar excerpt, grand staff, and visual choice card.
public struct EngravingQAShowcaseView: View {
    public init() {}

    public var body: some View {
        let bottomMode = ProcessInfo.processInfo.arguments.contains("--qa-engraving-bottom")
        let contextMode = ProcessInfo.processInfo.arguments.contains("--qa-music-in-context")
        let inversionsMode = ProcessInfo.processInfo.arguments.contains("--qa-inversions-preview")
        if inversionsMode {
            inversionsPreview
        } else {
            galleryBody(bottomMode: bottomMode, contextMode: contextMode)
        }
    }

    private var inversionsPreview: some View {
        let q = Grade5QuestionGenerator.generate(forAtomID: "chord:I:c", grade: .grade5, seed: 4)
        return ScrollView {
            VStack(spacing: 14) {
                AlabasterCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Chords and cadences")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                        Text(q.prompt)
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        if let stave = q.stave {
                            StaveView(score: stave, showDiagnosticHighlight: true, highlightNoteIndex: 0)
                                .frame(height: 156)
                        }
                    }
                }

                SocraticRetryBanner(
                    prompt: "Rearrange the notes into 3rds to find the root, then check which chord note is in the bass.",
                    canReveal: true,
                    canRephrase: true,
                    isRephrasing: false,
                    onRephrase: {}
                ) {}

                ChordInversionPad(
                    options: ["Ia", "Ib", "Ic", "IIb"],
                    eliminatedIndices: [1],
                    solvedIndex: 2,
                    revealDisabled: true
                ) { _ in }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 14)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .safeAreaInset(edge: .bottom) {
            DockedPayoffDrawer(
                isSuccess: true,
                answerText: "Ic",
                explanation: q.baseExplanation,
                stave: q.stave,
                buttonTitle: "Continue",
                onContinue: {}
            )
        }
    }

    private func galleryBody(bottomMode: Bool, contextMode: Bool) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(contextMode ? "Music in Context QA" : (bottomMode ? "Engraving QA (2/2)" : "Engraving QA (1/2)"))
                    .font(.system(.title, design: .serif, weight: .bold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)

                if contextMode {
                    let paper = MockExamPaper.build(grade: .grade5, seed: 3)
                    let ctxQuestions = paper.questions.filter { $0.section == .musicInContext }
                    section("4-bar classical excerpt (2×2 systems)") {
                        let ex = ClassicalRepertoire.excerpts[0]
                        let score = StaveScore(
                            clef: ex.clef,
                            keySignature: ex.key,
                            timeSignature: ex.timeSignature,
                            notes: ex.notes,
                            tempoText: "\(ex.tempoText) — \(ex.composer)",
                            dynamicMark: ex.dynamicMark
                        )
                        StaveView(score: score, minHeight: StaveView.recommendedHeight(for: score, compactWidth: true))
                            .frame(height: StaveView.recommendedHeight(for: score, compactWidth: true))
                            .padding(.horizontal, -6)
                    }
                    if let first = ctxQuestions.first, let stave = first.stave {
                        section("Shared 8-bar score (4×2 systems)") {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Shared 8-bar score · Bars 1–8")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 3)
                                    .background(ChromaticlyColor.cobaltAccent.opacity(0.09), in: Capsule())
                                let h = StaveView.recommendedHeight(for: stave, compactWidth: true)
                                StaveView(score: stave, minHeight: h)
                                    .frame(height: h)
                                    .padding(.horizontal, -6)
                            }
                        }
                    }
                    section("ChordInversionPad (serif Roman numerals)") {
                        ChordInversionPad(
                            options: ["Ia", "Ib", "Ic", "IIb"],
                            eliminatedIndices: [1],
                            solvedIndex: 2,
                            revealDisabled: false
                        ) { _ in }
                    }
                } else if !bottomMode {
                    section("1. Bach — Minuet in G (4-bar excerpt)") {
                        let ex = ClassicalRepertoire.excerpts[0]
                        StaveView(
                            score: StaveScore(
                                clef: ex.clef,
                                keySignature: ex.key,
                                timeSignature: ex.timeSignature,
                                notes: ex.notes,
                                tempoText: "\(ex.tempoText) — \(ex.composer)",
                                dynamicMark: ex.dynamicMark
                            ),
                            minHeight: 170
                        )
                        .frame(height: 176)
                    }

                    section("2. Grand-staff 4-part chord (chord_4part:I:b)") {
                        let q = Grade5QuestionGenerator.generate(forAtomID: "chord_4part:I:b", seed: 11)
                        if let stave = q.stave {
                            StaveView(score: stave, showDiagnosticHighlight: true, minHeight: 220, highlightNoteIndex: 1)
                                .frame(height: 225)
                        }
                    }

                    section("3. Dual-stave A/B comparison (tenor vs bass)") {
                        let q = Grade5QuestionGenerator.generate(forAtomID: "pitch_compare:tenor_bass", seed: 11)
                        if let stave = q.stave {
                            StaveView(score: stave, minHeight: 215)
                                .frame(height: 220)
                        }
                    }
                } else {
                    section("4. All 6 SMuFL ornaments") {
                        let g4 = Pitch(letter: .g, octave: 4)
                        let ornaments: [StaveOrnament] = [.trill, .turn, .upperMordent, .lowerMordent, .acciaccatura, .appoggiatura]
                        let notes = ornaments.map { StaveNote(pitches: [g4], duration: 1.0, ornament: $0) }
                        StaveView(score: StaveScore(clef: .treble, notes: notes), minHeight: 150)
                            .frame(height: 156)
                    }

                    section("5. Breve, double-dot, 16th beam, 32nd, tuplet") {
                        let g4 = Pitch(letter: .g, octave: 4)
                        let a4 = Pitch(letter: .a, octave: 4)
                        let b4 = Pitch(letter: .b, octave: 4)
                        let notes: [StaveNote] = [
                            StaveNote(pitches: [g4], duration: 8.0),
                            StaveNote(pitches: [a4], duration: 3.5),
                            StaveNote(pitches: [b4], duration: 0.25),
                            StaveNote(pitches: [a4], duration: 0.25),
                            StaveNote(pitches: [g4], duration: 0.125, beamBreakBefore: true),
                            StaveNote(pitches: [a4], duration: 0.5, tupletNumber: 3),
                            StaveNote(pitches: [b4], duration: 0.5, tupletNumber: 3),
                            StaveNote(pitches: [g4], duration: 0.5, tupletNumber: 3),
                        ]
                        StaveView(score: StaveScore(clef: .treble, notes: notes), minHeight: 155)
                            .frame(height: 162)
                    }

                    section("6. VisualStaveChoicePad (Tenor clef key layout)") {
                        let q = Grade5QuestionGenerator.generate(forAtomID: "key_sig_layout:tenor", seed: 11)
                        if let optionStaves = q.optionStaves {
                            VisualStaveChoicePad(
                                optionStaves: optionStaves,
                                optionLabels: q.options,
                                selectedIndex: q.correctIndex
                            ) { _ in }
                        }
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 16)
        }
        .background(ChromaticlyColor.alabasterCanvas)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(ChromaticlyColor.inkSecondary)
            AlabasterCard {
                content()
            }
        }
    }
}
#endif
