#if DEBUG
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Debug-only visual inspection gallery launched via `--qa-engraving-showcase`
/// to verify every Bravura SMuFL glyph, multi-bar excerpt, grand staff, and visual choice card.
public struct EngravingQAShowcaseView: View {
    public init() {}

    public var body: some View {
        let args = ProcessInfo.processInfo.arguments
        let bottomMode = args.contains("--qa-engraving-bottom")
        let contextMode = args.contains("--qa-music-in-context")
        if args.contains("--qa-polish-timesig-beaming") {
            polishTimeSigAndBeamingPreview
        } else if args.contains("--qa-polish-review-stavepad") {
            polishReviewAndStavePadPreview
        } else if args.contains("--qa-polish-settings") {
            polishSettingsPreview
        } else if args.contains("--qa-inversions-preview") {
            inversionsPreview
        } else {
            galleryBody(bottomMode: bottomMode, contextMode: contextMode)
        }
    }

    private var polishTimeSigAndBeamingPreview: some View {
        let g4 = Pitch(letter: .g, octave: 4)
        let a4 = Pitch(letter: .a, octave: 4)
        let b4 = Pitch(letter: .b, octave: 4)
        let c5 = Pitch(letter: .c, octave: 5)
        let d5 = Pitch(letter: .d, octave: 5)
        return ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Time Signature & Beaming Proof")
                    .font(.system(.title3, design: .serif, weight: .bold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)

                section("TimeSignaturePad (stacked Bravura, no fraction bar)") {
                    TimeSignaturePad(
                        options: ["6/8", "5/8", "9/16", "3/4"],
                        eliminatedIndices: [1],
                        solvedIndex: 0,
                        revealDisabled: true
                    ) { _ in }
                }

                section("4/4 dotted-8th + 16th partial beamlet hook") {
                    let notes = [
                        StaveNote(pitches: [g4], duration: 0.75),
                        StaveNote(pitches: [a4], duration: 0.25),
                        StaveNote(pitches: [b4], duration: 0.5),
                        StaveNote(pitches: [c5], duration: 0.5),
                        StaveNote(pitches: [d5], duration: 0.25),
                        StaveNote(pitches: [c5], duration: 0.75),
                        StaveNote(pitches: [b4], duration: 1.0),
                    ]
                    StaveView(score: StaveScore(clef: .treble, timeSignature: TimeSignature(4, 4), notes: notes), minHeight: 82)
                        .frame(height: 84)
                }

                section("5/8 irregular beaming (3 + 2)") {
                    let notes = [a4, b4, c5, b4, a4].map { StaveNote(pitches: [$0], duration: 0.5) }
                    StaveView(score: StaveScore(clef: .treble, timeSignature: TimeSignature(5, 8), notes: notes), minHeight: 80)
                        .frame(height: 82)
                }

                section("7/8 irregular beaming (3 + 2 + 2)") {
                    let notes = [g4, a4, b4, c5, b4, a4, g4].map { StaveNote(pitches: [$0], duration: 0.5) }
                    StaveView(score: StaveScore(clef: .treble, timeSignature: TimeSignature(7, 8), notes: notes), minHeight: 80)
                        .frame(height: 82)
                }

                section("6/16 compound beaming (3 + 3)") {
                    let notes = [g4, a4, b4, c5, b4, a4].map { StaveNote(pitches: [$0], duration: 0.25) }
                    StaveView(score: StaveScore(clef: .treble, timeSignature: TimeSignature(6, 16), notes: notes), minHeight: 80)
                        .frame(height: 82)
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 8)
        }
        .background(ChromaticlyColor.alabasterCanvas)
    }

    private var polishReviewAndStavePadPreview: some View {
        let q = Grade5QuestionGenerator.generate(forAtomID: "chord:I:c", grade: .grade5, seed: 4)
        let target = StaveNoteTarget(
            targetClef: .treble,
            expectedStaffPosition: 4,
            expectedPitch: Pitch(letter: .b, octave: 4),
            initialStaffPosition: 2
        )
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Review Prose & Stave Pad Proof")
                    .font(.system(.title2, design: .serif, weight: .bold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)

                section("Mock review card (serif Roman numerals + safe 'I')") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Chords and cadences")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                        Text(q.prompt)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        FormattedChordText(
                            text: "Your answer: Ib",
                            baseFont: .caption,
                            chordScale: .caption,
                            accentPositionColor: ChromaticlyColor.coralError
                        )
                        .foregroundStyle(ChromaticlyColor.coralError)
                        FormattedChordText(
                            text: "Correct: Ic",
                            baseFont: .caption.weight(.semibold),
                            chordScale: .caption,
                            accentPositionColor: ChromaticlyColor.sageMastery
                        )
                        .foregroundStyle(ChromaticlyColor.sageMastery)
                        FormattedChordText(
                            text: "When I listen to a V – I cadence, chord I ends on the tonic. \(q.baseExplanation)",
                            baseFont: .caption,
                            chordScale: .caption,
                            accentPositionColor: ChromaticlyColor.cobaltAccent
                        )
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Text("InteractiveStaveNotePad")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                InteractiveStaveNotePad(
                    target: target,
                    isResolved: false,
                    isSuccess: false,
                    triedPositions: [1],
                    audiationLocked: true
                ) { _ in }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 14)
        }
        .background(ChromaticlyColor.alabasterCanvas)
    }

    private var polishSettingsPreview: some View {
        let previewState = AppState()
        previewState.examDate = nil
        return SettingsSheetView()
            .environment(previewState)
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
                explanation: "When I check chord I in the bass, the 5th sits lowest so it's Ic. " + q.baseExplanation,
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
