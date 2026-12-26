import AudioKitEngine
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Note values, rests, dots, and line-placement rules from breve to demisemiquaver.
public struct NoteValuesReferenceView: View {
    @Environment(AppState.self) private var appState

    private let rows: [(ukName: String, noteGlyph: String, restGlyph: String, beats: String, rule: String)] = [
        ("Breve", SMuFLGlyph.noteheadDoubleWhole, SMuFLGlyph.restWhole, "8", "Double whole note; appears in 4/2"),
        ("Semibreve", SMuFLGlyph.noteWhole, SMuFLGlyph.restWhole, "4", "Whole-bar rest hangs below line 4"),
        ("Minim", SMuFLGlyph.noteHalfUp, SMuFLGlyph.restHalf, "2", "Minim rest sits on top of line 3"),
        ("Crotchet", SMuFLGlyph.noteQuarterUp, SMuFLGlyph.restQuarter, "1", "Basic simple-time beat unit"),
        ("Quaver", SMuFLGlyph.note8thUp, SMuFLGlyph.restEighth, "1/2", "1 flag or beam"),
        ("Semiquaver", SMuFLGlyph.note16thUp, SMuFLGlyph.rest16th, "1/4", "2 flags or beams"),
        ("Demisemiquaver", SMuFLGlyph.note32ndUp, SMuFLGlyph.rest32nd, "1/8", "3 flags or beams"),
    ]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Name")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                            Spacer()
                            Text("Note")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .frame(width: 44)
                            Text("Rest")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .frame(width: 44)
                            Text("Beats")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .frame(width: 44, alignment: .trailing)
                        }
                        ForEach(Array(rows.enumerated()), id: \.offset) { idx, row in
                            Divider()
                            HStack(spacing: 8) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(appState.terminology.localize(L(row.ukName)))
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    Text(appState.terminology.localize(L(row.rule)))
                                        .font(.caption2)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer()
                                Text(row.noteGlyph)
                                    .font(BravuraFontLoader.font(size: 26))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .frame(width: 44, height: 38)
                                    .background(ChromaticlyColor.alabasterCanvas, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                Text(row.restGlyph)
                                    .font(BravuraFontLoader.font(size: 26))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .frame(width: 44, height: 38)
                                    .background(ChromaticlyColor.alabasterCanvas, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                Text(row.beats)
                                    .font(.subheadline.monospacedDigit().weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                    .frame(width: 44, alignment: .trailing)
                            }
                        }
                    }
                }

                AlabasterCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Dots & ties")
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Text(appState.terminology.localize("A single dot adds half the note's value (dotted crotchet = 1½ beats). A double dot adds half plus a quarter (1¾ beats)."))
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Divider()
                        Text(appState.terminology.localize("A semibreve rest fills any complete silent bar, regardless of time signature (except 4/2, which uses a breve rest)."))
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Note values & rests")
        .navigationBarTitleDisplayMode(.large)
    }
}

/// Simple, compound, and irregular time signatures with tap-to-hear pulse playback.
public struct TimeSignaturesReferenceView: View {
    @Environment(AppState.self) private var appState

    private let entries: [(label: String, glyph: String?, num: Int, den: Int, kind: String, detail: String, grouping: [Int])] = [
        ("Common time (C)", SMuFLGlyph.timeSigCommon, 4, 4, "Simple quadruple", "4 crotchet beats per bar", [1, 1, 1, 1]),
        ("Cut common time (¢)", SMuFLGlyph.timeSigCutCommon, 2, 2, "Simple duple", "2 minim beats per bar (alla breve)", [1, 1]),
        ("2/4", nil, 2, 4, "Simple duple", "2 crotchet beats per bar", [1, 1]),
        ("3/4", nil, 3, 4, "Simple triple", "3 crotchet beats per bar", [1, 1, 1]),
        ("3/8", nil, 3, 8, "Simple triple", "3 quaver beats per bar", [1, 1, 1]),
        ("6/8", nil, 6, 8, "Compound duple", "2 dotted-crotchet beats (3 + 3)", [3, 3]),
        ("9/8", nil, 9, 8, "Compound triple", "3 dotted-crotchet beats (3 + 3 + 3)", [3, 3, 3]),
        ("12/8", nil, 12, 8, "Compound quadruple", "4 dotted-crotchet beats (3 + 3 + 3 + 3)", [3, 3, 3, 3]),
        ("5/4", nil, 5, 4, "Irregular", "Grouped 3 + 2 or 2 + 3 crotchets", [3, 2]),
        ("7/4", nil, 7, 4, "Irregular", "Grouped 3 + 2 + 2 or 2 + 2 + 3 crotchets", [3, 2, 2]),
        ("5/8", nil, 5, 8, "Irregular", "Grouped 3 + 2 or 2 + 3 quavers", [3, 2]),
        ("7/8", nil, 7, 8, "Irregular", "Grouped 3 + 2 + 2 or 2 + 2 + 3 quavers", [3, 2, 2]),
    ]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    VStack(spacing: 12) {
                        ForEach(Array(entries.enumerated()), id: \.offset) { idx, entry in
                            if idx > 0 { Divider() }
                            HStack(spacing: 12) {
                                ZStack {
                                    if let glyph = entry.glyph {
                                        Text(glyph)
                                            .font(BravuraFontLoader.font(size: 30))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    } else {
                                        VStack(spacing: -14) {
                                            Text(SMuFLGlyph.timeSignatureGlyphs(for: entry.num))
                                            Text(SMuFLGlyph.timeSignatureGlyphs(for: entry.den))
                                        }
                                        .font(BravuraFontLoader.font(size: 20))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    }
                                }
                                .frame(width: 42, height: 42)
                                .background(ChromaticlyColor.alabasterCanvas, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(LocalizedStringKey(entry.label))
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        Text(LocalizedStringKey(entry.kind))
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
                                    }
                                    Text(appState.terminology.localize(L(entry.detail)))
                                        .font(.caption)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer()
                                Button {
                                    AudioTheoryPlayer.shared.playMetrePulse(grouping: entry.grouping)
                                } label: {
                                    Image(systemName: ChromaticlyIcon.audioPlay)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                        .frame(width: 36, height: 36)
                                        .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Circle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Hear \(entry.label) pulse")
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Time signatures")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear { AudioTheoryPlayer.shared.stop() }
    }
}

/// Scales, technical scale degree names, and simple/compound intervals with full engraved staves & audio.
public struct ScalesIntervalsReferenceView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let scaleCards: [(title: String, pattern: String, score: StaveScore)] = {
        let cMajor = KeySignature(tonic: .c, mode: .major, accidentalsCount: 0)
        let aMinor = KeySignature(tonic: .a, mode: .minor, accidentalsCount: 0)
        return [
            ("Major", "T – T – S – T – T – T – S", StudyGuideExamples.scaleScore(key: cMajor, form: .major)),
            ("Harmonic minor", "Raised 7th both ascending and descending", StudyGuideExamples.scaleScore(key: aMinor, form: .harmonicMinor)),
            ("Melodic minor (asc.)", "Raised 6th & 7th going up; natural going down", StudyGuideExamples.scaleScore(key: aMinor, form: .melodicMinorAscending)),
            ("Melodic minor (desc.)", "Follows the key signature coming down", StudyGuideExamples.scaleScore(key: aMinor, form: .melodicMinorDescending)),
            ("Chromatic scale", "Every step 1 semitone (max 2 notes per letter)", StudyGuideExamples.chromaticScaleScore(startingOn: Pitch(letter: .c, octave: 4))),
        ]
    }()

    private let exampleIntervals: [(title: String, detail: String, score: StaveScore)] = [
        ("Perfect 5th", "C4 → G4 · 7 semitones", StaveScore(clef: .treble, notes: [StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .g, octave: 4)], duration: 2.0)], tempoBPM: 88)),
        ("Augmented 4th", "F4 → B4 · 6 semitones", StaveScore(clef: .treble, notes: [StaveNote(pitches: [Pitch(letter: .f, octave: 4)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .b, octave: 4)], duration: 2.0)], tempoBPM: 88)),
        ("Diminished 5th", "B3 → F4 · 6 semitones", StaveScore(clef: .treble, notes: [StaveNote(pitches: [Pitch(letter: .b, octave: 3)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .f, octave: 4)], duration: 2.0)], tempoBPM: 88)),
        ("Major 10th", "C4 → E5 · compound Major 3rd", StaveScore(clef: .treble, notes: [StaveNote(pitches: [Pitch(letter: .c, octave: 4)], duration: 2.0), StaveNote(pitches: [Pitch(letter: .e, octave: 5)], duration: 2.0)], tempoBPM: 88)),
    ]

    private let degrees: [(num: String, name: String)] = [
        ("1st", "Tonic"),
        ("2nd", "Supertonic"),
        ("3rd", "Mediant"),
        ("4th", "Subdominant"),
        ("5th", "Dominant"),
        ("6th", "Submediant"),
        ("7th", "Leading note"),
    ]

    private let intervals: [(name: String, family: String, semitones: String)] = [
        ("Unison / 4th / 5th / 8ve", "Perfect", "0 / 5 / 7 / 12"),
        ("2nd / 3rd / 6th / 7th", "Major (or minor −1 st)", "2 / 4 / 9 / 11"),
        ("Augmented", "+1 semitone above P or M", "e.g. Aug 4th = 6"),
        ("Diminished", "−1 semitone below P or m", "e.g. Dim 5th = 6"),
        ("Compound (9th–15th)", "Simple interval + 7", "e.g. M10th = comp. M3rd"),
    ]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Scale patterns")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    ForEach(Array(scaleCards.enumerated()), id: \.offset) { _, item in
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 10) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(LocalizedStringKey(item.title))
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        Text(LocalizedStringKey(item.pattern))
                                            .font(.caption)
                                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer()
                                    Button {
                                        AudioTheoryPlayer.shared.play(score: item.score)
                                    } label: {
                                        Label("Hear", systemImage: ChromaticlyIcon.audioPlay)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                            .padding(.horizontal, 12)
                                            .frame(minHeight: 36)
                                            .chromaticlyGlassPill()
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Play \(item.title) scale")
                                }
                                let scaleHeight = StaveView.recommendedHeight(for: item.score, compactWidth: horizontalSizeClass != .regular)
                                StaveView(score: item.score, showDiagnosticHighlight: true, minHeight: 112, showFinalBarline: true)
                                    .frame(height: scaleHeight)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Technical degree names")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    AlabasterCard {
                        VStack(spacing: 8) {
                            ForEach(Array(degrees.enumerated()), id: \.offset) { idx, deg in
                                if idx > 0 { Divider() }
                                HStack {
                                    Text(deg.num)
                                        .font(.caption.monospacedDigit().weight(.bold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                        .frame(width: 40, alignment: .leading)
                                    Text(LocalizedStringKey(deg.name))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    Spacer()
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Intervals in notation")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    ForEach(Array(exampleIntervals.enumerated()), id: \.offset) { _, ex in
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(ex.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        Text(ex.detail)
                                            .font(.caption)
                                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                                    }
                                    Spacer()
                                    Button {
                                        AudioTheoryPlayer.shared.play(score: ex.score)
                                    } label: {
                                        Image(systemName: ChromaticlyIcon.audioPlay)
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                            .frame(width: 36, height: 36)
                                            .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Circle())
                                    }
                                    .buttonStyle(.plain)
                                }
                                StaveView(score: ex.score, minHeight: 96, showFinalBarline: true)
                                    .frame(height: 104)
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Interval qualities")
                        .font(.headline)
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    AlabasterCard {
                        VStack(spacing: 10) {
                            ForEach(Array(intervals.enumerated()), id: \.offset) { idx, row in
                                if idx > 0 { Divider() }
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(LocalizedStringKey(row.name))
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        Text(LocalizedStringKey(row.family))
                                            .font(.caption)
                                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                                    }
                                    Spacer()
                                    Text(row.semitones)
                                        .font(.caption.monospacedDigit().weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Scales & intervals")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear { AudioTheoryPlayer.shared.stop() }
    }
}

/// Primary triads, inversions (a/b/c), and engraved grand-staff cadences with piano playback.
public struct ChordsCadencesReferenceView: View {
    private let cadences: [(name: String, label: String, description: String, score: StaveScore)] = [
        (
            "Perfect cadence",
            "V – I",
            "Sounds finished — a musical full stop.",
            StaveScore(
                clef: .treble,
                notes: [
                    StaveNote(pitches: [Pitch(letter: .b, octave: 4), Pitch(letter: .d, octave: 5), Pitch(letter: .g, octave: 5)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5), Pitch(letter: .e, octave: 5), Pitch(letter: .g, octave: 5)], duration: 2.0)
                ],
                tempoBPM: 76,
                secondaryClef: .bass,
                secondaryNotes: [
                    StaveNote(pitches: [Pitch(letter: .g, octave: 2)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 3)], duration: 2.0)
                ],
                grandStaffBrace: true
            )
        ),
        (
            "Plagal cadence",
            "IV – I",
            "The gentle 'Amen' ending.",
            StaveScore(
                clef: .treble,
                notes: [
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5), Pitch(letter: .f, octave: 5), Pitch(letter: .a, octave: 5)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5), Pitch(letter: .e, octave: 5), Pitch(letter: .g, octave: 5)], duration: 2.0)
                ],
                tempoBPM: 76,
                secondaryClef: .bass,
                secondaryNotes: [
                    StaveNote(pitches: [Pitch(letter: .f, octave: 2)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 3)], duration: 2.0)
                ],
                grandStaffBrace: true
            )
        ),
        (
            "Imperfect cadence",
            "II – V (or I–V, IV–V)",
            "Ends on V — a musical comma that wants to continue.",
            StaveScore(
                clef: .treble,
                notes: [
                    StaveNote(pitches: [Pitch(letter: .d, octave: 5), Pitch(letter: .f, octave: 5), Pitch(letter: .a, octave: 5)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .b, octave: 4), Pitch(letter: .d, octave: 5), Pitch(letter: .g, octave: 5)], duration: 2.0)
                ],
                tempoBPM: 76,
                secondaryClef: .bass,
                secondaryNotes: [
                    StaveNote(pitches: [Pitch(letter: .d, octave: 3)], duration: 2.0),
                    StaveNote(pitches: [Pitch(letter: .g, octave: 2)], duration: 2.0)
                ],
                grandStaffBrace: true
            )
        ),
        (
            "Cadential 6/4",
            "Ic – V – I",
            "Second-inversion tonic steps cleanly down to V, then resolves to I.",
            StaveScore(
                clef: .treble,
                notes: [
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5), Pitch(letter: .e, octave: 5), Pitch(letter: .g, octave: 5)], duration: 1.5),
                    StaveNote(pitches: [Pitch(letter: .b, octave: 4), Pitch(letter: .d, octave: 5), Pitch(letter: .g, octave: 5)], duration: 1.5),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 5), Pitch(letter: .e, octave: 5), Pitch(letter: .g, octave: 5)], duration: 2.0)
                ],
                tempoBPM: 76,
                secondaryClef: .bass,
                secondaryNotes: [
                    StaveNote(pitches: [Pitch(letter: .g, octave: 2)], duration: 1.5),
                    StaveNote(pitches: [Pitch(letter: .g, octave: 2)], duration: 1.5),
                    StaveNote(pitches: [Pitch(letter: .c, octave: 3)], duration: 2.0)
                ],
                grandStaffBrace: true
            )
        ),
    ]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Inversions (bass note rules)")
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                        FormattedChordText(
                            text: "• Ia = root in the bass (root position)\n• Ib = 3rd in the bass (1st inversion)\n• Ic = 5th in the bass (2nd inversion)",
                            baseFont: .subheadline,
                            chordScale: .subheadline,
                            accentPositionColor: ChromaticlyColor.cobaltAccent
                        )
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                        Divider()
                        Text("ABRSM uses uppercase numerals (I, II, IV, V) in both major and minor keys. In minor, I and IV are minor, V is major (raised 7th), and II is diminished.")
                            .font(.caption)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                ForEach(Array(cadences.enumerated()), id: \.offset) { _, cadence in
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey(cadence.name))
                                        .font(.headline)
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    FormattedChordText(
                                        text: cadence.label,
                                        baseFont: .caption.weight(.semibold),
                                        chordScale: .caption,
                                        accentPositionColor: ChromaticlyColor.cobaltAccent
                                    )
                                }
                                Spacer()
                                Button {
                                    AudioTheoryPlayer.shared.play(score: cadence.score)
                                } label: {
                                    Label("Hear", systemImage: ChromaticlyIcon.audioPlay)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                        .padding(.horizontal, 12)
                                        .frame(minHeight: 36)
                                        .chromaticlyGlassPill()
                                }
                                .buttonStyle(.plain)
                            }
                            Text(LocalizedStringKey(cadence.description))
                                .font(.caption)
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                            StaveView(score: cadence.score, minHeight: 150, showFinalBarline: true)
                                .frame(height: 156)
                        }
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Chords & cadences")
        .navigationBarTitleDisplayMode(.large)
        .onDisappear { AudioTheoryPlayer.shared.stop() }
    }
}
