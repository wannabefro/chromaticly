import AudioKitEngine
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Screen 4: Pure Conservatory Reference (zero Settings clutter).
public struct LibraryView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    @State private var selectedLanguage: String = "All"
    @State private var selectedKeyIndex: Int = 9 // E♭ major / C minor
    @State private var useGbEnharmonic = false
    @State private var previewClef: Clef = .treble
    @State private var showPaywall = false

    private let languages = ["All", "Italian", "French", "German", "Signs"]

    private let circleKeys: [(label: String, letter: NoteLetter, acc: Accidental, major: String, minor: String, accidentals: Int, desc: String)] = [
        ("C", .c, .natural, "C major", "A minor", 0, "No sharps or flats"),
        ("G", .g, .natural, "G major", "E minor", 1, "1 sharp (F♯)"),
        ("D", .d, .natural, "D major", "B minor", 2, "2 sharps (F♯, C♯)"),
        ("A", .a, .natural, "A major", "F♯ minor", 3, "3 sharps (F♯, C♯, G♯)"),
        ("E", .e, .natural, "E major", "C♯ minor", 4, "4 sharps (F♯–D♯)"),
        ("B", .b, .natural, "B major", "G♯ minor", 5, "5 sharps (F♯–A♯)"),
        ("F♯/G♭", .f, .sharp, "F♯ major", "D♯ minor", 6, "6 sharps (F♯–E♯)"),
        ("D♭", .d, .flat, "D♭ major", "B♭ minor", -5, "5 flats (B♭–G♭)"),
        ("A♭", .a, .flat, "A♭ major", "F minor", -4, "4 flats (B♭–D♭)"),
        ("E♭", .e, .flat, "E♭ major", "C minor", -3, "3 flats (B♭, E♭, A♭)"),
        ("B♭", .b, .flat, "B♭ major", "G minor", -2, "2 flats (B♭, E♭)"),
        ("F", .f, .natural, "F major", "D minor", -1, "1 flat (B♭)"),
    ]

    public init() {}

    private var matchingKeys: [(major: String, minor: String, desc: String, letter: NoteLetter, acc: Accidental, accidentals: Int)] {
        let q = searchText.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return [] }
        let gbEntry = (major: "G♭ major", minor: "E♭ minor", desc: "6 flats (B♭–C♭)", letter: NoteLetter.g, acc: Accidental.flat, accidentals: -6)
        let base = circleKeys.map { item -> (major: String, minor: String, desc: String, letter: NoteLetter, acc: Accidental, accidentals: Int) in
            if item.accidentals == 6 {
                return (major: "F♯ major", minor: "D♯ minor", desc: item.desc, letter: item.letter, acc: item.acc, accidentals: 6)
            }
            return (major: item.major, minor: item.minor, desc: item.desc, letter: item.letter, acc: item.acc, accidentals: item.accidentals)
        } + [gbEntry]
        return base.filter {
            $0.major.lowercased().contains(q)
                || $0.minor.lowercased().contains(q)
                || $0.desc.lowercased().contains(q)
                || ($0.major.replacingOccurrences(of: "♯", with: "#").replacingOccurrences(of: "♭", with: "b").lowercased().contains(q))
                || ($0.minor.replacingOccurrences(of: "♯", with: "#").replacingOccurrences(of: "♭", with: "b").lowercased().contains(q))
        }
    }

    private var showClefQuickMatch: Bool {
        let q = searchText.lowercased()
        return ["clef", "treble", "bass", "alto", "tenor"].contains { q.contains($0) }
    }

    private var showTransposeQuickMatch: Bool {
        let q = searchText.lowercased()
        return ["transpose", "clarinet", "horn", "trumpet"].contains { q.contains($0) }
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text("Reference")
                        .font(.system(.title, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                        TextField("Search terms, keys, clefs", text: $searchText)
                            .font(.subheadline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.subheadline)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .padding(.leading, 14)
                    .padding(.trailing, searchText.isEmpty ? 14 : 2)
                    .frame(minHeight: 44)
                    .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
                    )

                    if searchText.isEmpty {
                        circleOfFifthsCard
                        quickRefRow
                    } else {
                        if showClefQuickMatch || showTransposeQuickMatch {
                            quickRefRow
                        }
                        if !matchingKeys.isEmpty {
                            AlabasterCard {
                                VStack(spacing: 12) {
                                    Text("Matching keys")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    ForEach(Array(matchingKeys.enumerated()), id: \.offset) { idx, key in
                                        if idx > 0 { Divider() }
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Text("\(key.major) / \(key.minor)")
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                                Spacer()
                                                Text(key.desc)
                                                    .font(.caption)
                                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                                            }
                                            let previewTonic = Pitch(
                                                letter: key.letter,
                                                accidental: key.acc,
                                                octave: previewOctave(for: previewClef, letter: key.letter)
                                            )
                                            StaveView(
                                                score: StaveScore(
                                                    clef: previewClef,
                                                    keySignature: KeySignature(tonic: key.letter, tonicAccidental: key.acc, mode: .major, accidentalsCount: key.accidentals),
                                                    notes: [StaveNote(pitches: [previewTonic], duration: 4.0)]
                                                ),
                                                minHeight: 70,
                                                showFinalBarline: true
                                            )
                                            .frame(height: 74)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    termsCard

                    Text("Aligned to ABRSM Music Theory Grades 1–5. Independent study tool, not affiliated with or endorsed by ABRSM.")
                        .font(.caption2)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var circleOfFifthsCard: some View {
        let raw = circleKeys[selectedKeyIndex]
        let isSixAccidental = raw.accidentals == 6
        let isGbActive = isSixAccidental && useGbEnharmonic
        let displayMajor = isGbActive ? "G♭ major" : raw.major
        let displayMinor = isGbActive ? "E♭ minor" : raw.minor
        let displayDesc = isGbActive ? "6 flats (B♭–C♭)" : raw.desc
        let tonicLetter: NoteLetter = isGbActive ? .g : raw.letter
        let tonicAcc: Accidental = isGbActive ? .flat : raw.acc
        let keySig = KeySignature(
            tonic: tonicLetter,
            tonicAccidental: tonicAcc,
            mode: .major,
            accidentalsCount: isGbActive ? -6 : raw.accidentals
        )
        let tonicPitch = Pitch(
            letter: tonicLetter,
            accidental: tonicAcc,
            octave: previewOctave(for: previewClef, letter: tonicLetter)
        )
        let relativeMinors = ["a", "e", "b", "f♯", "c♯", "g♯", isGbActive ? "e♭" : "d♯", "b♭", "f", "c", "g", "d"]

        return AlabasterCard {
            VStack(spacing: 12) {
                Text("Circle of fifths")
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                GeometryReader { geo in
                    let size = min(geo.size.width, 232)
                    let center = CGPoint(x: geo.size.width / 2, y: size / 2)
                    let radius = size * 0.40
                    let innerRadius = size * 0.255

                    ZStack {
                        Text("← ♭")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .position(x: center.x - size * 0.44, y: 12)

                        Text("♯ →")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                            .position(x: center.x + size * 0.44, y: 12)

                        Circle()
                            .stroke(ChromaticlyColor.hairline, lineWidth: 1.5)
                            .frame(width: radius * 2, height: radius * 2)
                            .position(center)

                        Circle()
                            .stroke(ChromaticlyColor.hairline.opacity(0.65), lineWidth: 1)
                            .frame(width: innerRadius * 2, height: innerRadius * 2)
                            .position(center)

                        VStack(spacing: 1) {
                            Text(displayMajor)
                                .font(.caption.bold())
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            Text(displayMinor)
                                .font(.caption2)
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                        .position(center)

                        ForEach(0..<relativeMinors.count, id: \.self) { idx in
                            let angle = Angle.degrees(Double(idx) * 30.0 - 90.0)
                            let ix = center.x + cos(angle.radians) * innerRadius
                            let iy = center.y + sin(angle.radians) * innerRadius
                            let isSelected = idx == selectedKeyIndex
                            Text(relativeMinors[idx])
                                .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                                .foregroundStyle(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.inkSecondary.opacity(0.85))
                                .position(x: ix, y: iy)
                        }

                        ForEach(0..<circleKeys.count, id: \.self) { idx in
                            let angle = Angle.degrees(Double(idx) * 30.0 - 90.0)
                            let x = center.x + cos(angle.radians) * radius
                            let y = center.y + sin(angle.radians) * radius
                            let isSelected = idx == selectedKeyIndex

                            Button {
                                ChromaticlyHaptics.tap()
                                selectedKeyIndex = idx
                                let picked = circleKeys[idx]
                                let gb = picked.accidentals == 6 && useGbEnharmonic
                                let pLetter: NoteLetter = gb ? .g : picked.letter
                                let pAcc: Accidental = gb ? .flat : picked.acc
                                let pCount = gb ? -6 : picked.accidentals
                                let kSig = KeySignature(tonic: pLetter, tonicAccidental: pAcc, mode: .major, accidentalsCount: pCount)
                                let root = Pitch(letter: pLetter, accidental: pAcc, octave: 4)
                                let thirdLetter = NoteLetter.from(diatonicIndex: pLetter.diatonicIndex + 2)
                                let fifthLetter = NoteLetter.from(diatonicIndex: pLetter.diatonicIndex + 4)
                                let thirdOct = thirdLetter.diatonicIndex < pLetter.diatonicIndex ? 5 : 4
                                let fifthOct = fifthLetter.diatonicIndex < pLetter.diatonicIndex ? 5 : 4
                                let third = Pitch(letter: thirdLetter, accidental: kSig.accidental(for: thirdLetter), octave: thirdOct)
                                let fifth = Pitch(letter: fifthLetter, accidental: kSig.accidental(for: fifthLetter), octave: fifthOct)
                                AudioTheoryPlayer.shared.play(
                                    score: StaveScore(
                                        clef: .treble,
                                        notes: [StaveNote(pitches: [root, third, fifth], duration: 2.0)],
                                        tempoBPM: 72
                                    )
                                )
                            } label: {
                                Text(circleKeys[idx].accidentals == 6 ? (useGbEnharmonic ? "G♭" : "F♯") : circleKeys[idx].label)
                                    .font(.caption2.bold())
                                    .foregroundStyle(isSelected ? .white : ChromaticlyColor.inkPrimary)
                                    .frame(width: 34, height: 34)
                                    .background(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Circle())
                                    .overlay(Circle().strokeBorder(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.hairline, lineWidth: 1))
                                    .frame(width: 44, height: 44)
                                    .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(circleKeys[idx].accidentals == 6 ? "F sharp or G flat major" : circleKeys[idx].major)
                            .position(x: x, y: y)
                        }
                    }
                }
                .frame(height: 232)

                if isSixAccidental {
                    Picker("Enharmonic spelling", selection: $useGbEnharmonic) {
                        Text("F♯ major (6♯)").tag(false)
                        Text("G♭ major (6♭)").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                Text(displayDesc)
                    .font(.caption)
                    .foregroundStyle(ChromaticlyColor.inkSecondary)

                Picker("Preview clef", selection: $previewClef) {
                    ForEach(Clef.allCases) { clef in
                        Text(clef.title).tag(clef)
                    }
                }
                .pickerStyle(.segmented)

                StaveView(
                    score: StaveScore(
                        clef: previewClef,
                        keySignature: keySig,
                        notes: [StaveNote(pitches: [tonicPitch], duration: 4.0)]
                    ),
                    minHeight: 74,
                    showFinalBarline: true
                )
                .frame(height: 78)
            }
        }
    }

    private func previewOctave(for clef: Clef, letter: NoteLetter) -> Int {
        switch clef {
        case .treble:
            letter.diatonicIndex <= NoteLetter.d.diatonicIndex ? 5 : 4
        case .alto:
            letter.diatonicIndex <= NoteLetter.b.diatonicIndex ? 4 : 3
        case .tenor:
            3
        case .bass:
            letter.diatonicIndex <= NoteLetter.e.diatonicIndex ? 3 : 2
        }
    }

    private var quickRefRow: some View {
        let canTranspose = EntitlementPolicy.canAccessLab(.transpose, isUnlocked: appState.isGrade5Unlocked)
        return HStack(spacing: 12) {
            NavigationLink {
                ClefExplorerView()
            } label: {
                quickCard(title: "4 Clefs", subtitle: "Treble · Alto · Tenor · Bass", lab: .clefs, isLocked: false)
            }
            .buttonStyle(.plain)

            if canTranspose {
                NavigationLink {
                    TranspositionLabView()
                } label: {
                    quickCard(title: "Transpose", subtitle: "B♭ · A · F", lab: .transpose, isLocked: false)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    showPaywall = true
                } label: {
                    quickCard(title: "Transpose", subtitle: "B♭ · A · F", lab: .transpose, isLocked: true)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func quickCard(title: String, subtitle: String, lab: TactileLabKind, isLocked: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            LabIconView(lab: lab, size: 20)
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(ChromaticlyColor.inkPrimary)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(ChromaticlyColor.inkSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .topTrailing) {
            if isLocked {
                Image(systemName: "lock.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                    .padding(12)
                    .accessibilityLabel("Locked")
            }
        }
        .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
    }

    private var termsCard: some View {
        let terms = filteredTerms
        return VStack(alignment: .leading, spacing: 10) {
            Text("Terms & signs")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(languages, id: \.self) { lang in
                        let active = selectedLanguage == lang
                        Button {
                            selectedLanguage = lang
                        } label: {
                            Text(lang)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(active ? .white : ChromaticlyColor.inkSecondary)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 36)
                                .background(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                                .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: active ? 0 : 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(terms.enumerated()), id: \.element.id) { idx, item in
                        if idx > 0 { Divider() }
                        HStack(alignment: .center, spacing: 10) {
                            if let glyph = ornamentGlyph(for: item.term) {
                                Text(glyph)
                                    .font(BravuraFontLoader.font(size: 26))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .frame(width: 34, height: 34)
                                    .background(ChromaticlyColor.alabasterCanvas, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    .accessibilityHidden(true)
                            }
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
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            if let notes = ornamentRealization(for: item.term) {
                                Button {
                                    AudioTheoryPlayer.shared.play(score: StaveScore(clef: .treble, notes: notes, tempoBPM: 132))
                                } label: {
                                    Image(systemName: ChromaticlyIcon.audioPlay)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                        .frame(width: 34, height: 34)
                                        .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Circle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Play \(item.term)")
                            }
                            GradeBadgePill(grade: ExamGrade(rawValue: item.grade) ?? .grade1)
                        }
                    }
                }
            }
        }
    }

    private func ornamentGlyph(for term: String) -> String? {
        switch term.lowercased() {
        case "tr": SMuFLGlyph.ornamentTrill
        case "turn": SMuFLGlyph.ornamentTurn
        case "upper mordent": SMuFLGlyph.ornamentShortTrill
        case "lower mordent": SMuFLGlyph.ornamentMordent
        case "acciaccatura", "appoggiatura": SMuFLGlyph.noteheadBlack
        default: nil
        }
    }

    private func ornamentRealization(for term: String) -> [StaveNote]? {
        let g4 = Pitch(letter: .g, octave: 4)
        let a4 = Pitch(letter: .a, octave: 4)
        let f4 = Pitch(letter: .f, octave: 4)
        switch term.lowercased() {
        case "tr": return [g4, a4, g4, a4, g4, a4, g4].map { StaveNote(pitches: [$0], duration: 0.25) }
        case "turn": return [a4, g4, f4, g4].map { StaveNote(pitches: [$0], duration: 0.4) }
        case "upper mordent": return [StaveNote(pitches: [g4], duration: 0.25), StaveNote(pitches: [a4], duration: 0.25), StaveNote(pitches: [g4], duration: 1.0)]
        case "lower mordent": return [StaveNote(pitches: [g4], duration: 0.25), StaveNote(pitches: [f4], duration: 0.25), StaveNote(pitches: [g4], duration: 1.0)]
        case "acciaccatura": return [StaveNote(pitches: [a4], duration: 0.2), StaveNote(pitches: [g4], duration: 1.0)]
        case "appoggiatura": return [StaveNote(pitches: [a4], duration: 0.6), StaveNote(pitches: [g4], duration: 0.6)]
        default: return nil
        }
    }

    private var filteredTerms: [DeckTerm] {
        var list = CurriculumStore.shared.allTerms
        if selectedLanguage == "Signs" {
            list = list.filter { $0.category == "signs" }
        } else if selectedLanguage != "All" {
            list = list.filter { $0.language == selectedLanguage && $0.category != "signs" }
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
