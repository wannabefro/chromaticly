import AudioKitEngine
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Screen 4: Pure Conservatory Reference (zero Settings clutter).
public struct LibraryView: View {
    @State private var searchText = ""
    @State private var selectedLanguage: String = "All"
    @State private var selectedKeyIndex: Int = 9 // E♭ major / C minor

    private let languages = ["All", "Italian", "French", "German"]

    private let circleKeys: [(label: String, letter: NoteLetter, acc: Accidental, major: String, minor: String, accidentals: Int, desc: String)] = [
        ("C", .c, .natural, "C major", "A minor", 0, "No sharps or flats"),
        ("G", .g, .natural, "G major", "E minor", 1, "1 sharp (F♯)"),
        ("D", .d, .natural, "D major", "B minor", 2, "2 sharps (F♯, C♯)"),
        ("A", .a, .natural, "A major", "F♯ minor", 3, "3 sharps (F♯, C♯, G♯)"),
        ("E", .e, .natural, "E major", "C♯ minor", 4, "4 sharps (F♯–D♯)"),
        ("B", .b, .natural, "B major", "G♯ minor", 5, "5 sharps (F♯–A♯)"),
        ("F♯", .f, .sharp, "F♯ major", "D♯ minor", 6, "6 sharps (F♯–E♯)"),
        ("D♭", .d, .flat, "D♭ major", "B♭ minor", -5, "5 flats (B♭–G♭)"),
        ("A♭", .a, .flat, "A♭ major", "F minor", -4, "4 flats (B♭–D♭)"),
        ("E♭", .e, .flat, "E♭ major", "C minor", -3, "3 flats (B♭, E♭, A♭)"),
        ("B♭", .b, .flat, "B♭ major", "G minor", -2, "2 flats (B♭, E♭)"),
        ("F", .f, .natural, "F major", "D minor", -1, "1 flat (B♭)"),
    ]

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text("Reference")
                        .font(.system(.title, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    if searchText.isEmpty {
                        circleOfFifthsCard
                        quickRefRow
                    }

                    termsCard
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .searchable(text: $searchText, prompt: "Search terms, keys, clefs")
        }
    }

    private var circleOfFifthsCard: some View {
        let item = circleKeys[selectedKeyIndex]
        let keySig = KeySignature(tonic: item.letter, tonicAccidental: item.acc, mode: .major, accidentalsCount: item.accidentals)

        return AlabasterCard {
            VStack(spacing: 12) {
                GeometryReader { geo in
                    let size = min(geo.size.width, 210)
                    let center = CGPoint(x: geo.size.width / 2, y: size / 2)
                    let radius = size * 0.39

                    ZStack {
                        Circle()
                            .stroke(ChromaticlyColor.hairline, lineWidth: 1.5)
                            .frame(width: radius * 2, height: radius * 2)
                            .position(center)

                        VStack(spacing: 1) {
                            Text(item.major)
                                .font(.caption.bold())
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            Text(item.minor)
                                .font(.caption2)
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                        .position(center)

                        ForEach(0..<circleKeys.count, id: \.self) { idx in
                            let angle = Angle.degrees(Double(idx) * 30.0 - 90.0)
                            let x = center.x + cos(angle.radians) * radius
                            let y = center.y + sin(angle.radians) * radius
                            let isSelected = idx == selectedKeyIndex

                            Button {
                                ChromaticlyHaptics.tap()
                                selectedKeyIndex = idx
                                let picked = circleKeys[idx]
                                let keySig = KeySignature(tonic: picked.letter, tonicAccidental: picked.acc, mode: .major, accidentalsCount: picked.accidentals)
                                let root = Pitch(letter: picked.letter, accidental: picked.acc, octave: 4)
                                let thirdLetter = NoteLetter.from(diatonicIndex: picked.letter.diatonicIndex + 2)
                                let fifthLetter = NoteLetter.from(diatonicIndex: picked.letter.diatonicIndex + 4)
                                let thirdOct = thirdLetter.diatonicIndex < picked.letter.diatonicIndex ? 5 : 4
                                let fifthOct = fifthLetter.diatonicIndex < picked.letter.diatonicIndex ? 5 : 4
                                let third = Pitch(letter: thirdLetter, accidental: keySig.accidental(for: thirdLetter), octave: thirdOct)
                                let fifth = Pitch(letter: fifthLetter, accidental: keySig.accidental(for: fifthLetter), octave: fifthOct)
                                AudioTheoryPlayer.shared.play(
                                    score: StaveScore(
                                        clef: .treble,
                                        notes: [StaveNote(pitches: [root, third, fifth], duration: 2.0)],
                                        tempoBPM: 72
                                    )
                                )
                            } label: {
                                Text(circleKeys[idx].label)
                                    .font(.caption2.bold())
                                    .foregroundStyle(isSelected ? .white : ChromaticlyColor.inkPrimary)
                                    .frame(width: 30, height: 30)
                                    .background(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Circle())
                                    .overlay(Circle().strokeBorder(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                            .position(x: x, y: y)
                        }
                    }
                }
                .frame(height: 210)

                Text(item.desc)
                    .font(.caption)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)

                StaveView(score: StaveScore(clef: .treble, keySignature: keySig, notes: []), minHeight: 74)
                    .frame(height: 78)
            }
        }
    }

    private var quickRefRow: some View {
        HStack(spacing: 12) {
            NavigationLink {
                ClefExplorerView()
            } label: {
                quickCard(title: "4 Clefs", subtitle: "Treble · Bass · C", icon: "slider.vertical.3")
            }
            .buttonStyle(.plain)

            NavigationLink {
                TranspositionLabView()
            } label: {
                quickCard(title: "Transpose", subtitle: "B♭ · A · F", icon: "arrow.left.arrow.right")
            }
            .buttonStyle(.plain)
        }
    }

    private func quickCard(title: String, subtitle: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.cobaltAccent)
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(ChromaticlyColor.inkPrimary)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
    }

    private var termsCard: some View {
        let terms = filteredTerms
        return VStack(alignment: .leading, spacing: 10) {
            Text("Terms & signs")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            HStack(spacing: 6) {
                ForEach(languages, id: \.self) { lang in
                    let active = selectedLanguage == lang
                    Button(lang) { selectedLanguage = lang }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(active ? .white : ChromaticlyColor.inkSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                        .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: active ? 0 : 1))
                }
            }

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(terms.enumerated()), id: \.element.id) { idx, item in
                        if idx > 0 { Divider() }
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(item.term)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    if let abbr = item.abbr, !abbr.isEmpty {
                                        Text(abbr)
                                            .font(.caption.italic())
                                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                                    }
                                }
                                Text(item.meaning)
                                    .font(.caption)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                            Spacer()
                            Text("G\(item.grade)")
                                .font(.caption2.monospacedDigit().weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                        }
                    }
                }
            }
        }
    }

    private var filteredTerms: [DeckTerm] {
        var list = CurriculumStore.shared.allTerms
        if selectedLanguage != "All" {
            list = list.filter { $0.language == selectedLanguage }
        }
        guard !searchText.isEmpty else { return list }
        let q = searchText.lowercased()
        return list.filter {
            $0.term.lowercased().contains(q)
                || $0.meaning.lowercased().contains(q)
                || $0.language.lowercased().contains(q)
        }
    }
}
