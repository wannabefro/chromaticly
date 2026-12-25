import AudioKitEngine
import MusicTheoryCore
import NotationKit
import SwiftUI

/// Screen 3: Interactive Grand Staff C-Clef Slider + Practice Hub (Labs + 7 Sections + Foundation Repair)
public struct PracticeView: View {
    @Environment(AppState.self) private var appState
    @State private var drillRequest: DrillRequest?
    @State private var showClefExplorer = false
    @State private var showTranspositionLab = false
    @State private var showMeterPad = false
    @State private var showAllLessons = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text("Practice")
                        .font(.system(.title, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    DuoAdaptiveSplitView {
                        VStack(spacing: ChromaticlySpacing.sectionGap) {
                            tactileLabsSection
                            grade5LessonsSection
                        }
                    } secondary: {
                        sectionDrillsList
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationDestination(isPresented: $showClefExplorer) {
                ClefExplorerView()
            }
            .navigationDestination(isPresented: $showTranspositionLab) {
                TranspositionLabView()
            }
            .navigationDestination(isPresented: $showMeterPad) {
                IrregularMeterPadView()
            }
            .fullScreenCover(item: $drillRequest) { req in
                ActiveDrillView(
                    title: "\(appState.targetGrade.title) · \(req.title)",
                    sections: Array(repeating: req.section, count: 6),
                    grade: appState.targetGrade,
                    seedOffset: UInt64(req.section.hashValue & 0xFFFF)
                )
            }
        }
    }

    private var tactileLabsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Interactive labs")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            AlabasterCard {
                VStack(spacing: 12) {
                    labRow(
                        title: "Clef Explorer",
                        subtitle: "Slide the C-clef across the 11-line Grand Staff",
                        icon: "slider.vertical.3"
                    ) {
                        showClefExplorer = true
                    }
                    Divider()
                    labRow(
                        title: "Transposition Lab",
                        subtitle: "Written vs Concert pitch for B♭, A, and F instruments",
                        icon: "arrow.left.arrow.right"
                    ) {
                        showTranspositionLab = true
                    }
                    Divider()
                    labRow(
                        title: "Irregular Meter Pulse Pad",
                        subtitle: "Feel 5/4, 7/4, 5/8, and 7/8 beat groupings",
                        icon: "metronome"
                    ) {
                        showMeterPad = true
                    }
                }
            }
        }
    }

    private var grade5LessonsSection: some View {
        let allLessons = CurriculumStore.shared.grade5Lessons
        let visibleLessons = showAllLessons ? allLessons : Array(allLessons.prefix(4))
        return VStack(alignment: .leading, spacing: 10) {
            Text(appState.targetGrade == .grade5
                 ? "Grade 5 study guides (\(allLessons.count) lessons)"
                 : "Study guides (\(allLessons.count) Grade 5 reference lessons)")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(visibleLessons.enumerated()), id: \.element.id) { idx, lesson in
                        if idx > 0 { Divider() }
                        let prereqs = CurriculumStore.shared.prerequisites(forLessonID: lesson.id)
                        Button {
                            drillRequest = DrillRequest(section: lesson.section, title: lesson.title)
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(lesson.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text("\(lesson.section.title) · \(lesson.atoms.count) topics")
                                        .font(.caption)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                    if let firstPrereq = prereqs.first {
                                        Text("Builds on Grade \(firstPrereq.requiresGrade): \(firstPrereq.why)")
                                            .font(.caption2.weight(.medium))
                                            .foregroundStyle(ChromaticlyColor.amberAttention)
                                            .multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }

                    if allLessons.count > 4 {
                        Divider()
                        Button {
                            withAnimation(.snappy) {
                                showAllLessons.toggle()
                            }
                        } label: {
                            HStack {
                                Text(showAllLessons ? "Show fewer lessons" : "Show all \(allLessons.count) lessons")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                Spacer()
                                Image(systemName: showAllLessons ? "chevron.up" : "chevron.down")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var sectionDrillsList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Drill by exam section")
                .font(.headline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(Grade5Section.dashboardOrder.enumerated()), id: \.element.id) { idx, section in
                        if idx > 0 { Divider() }
                        Button {
                            drillRequest = DrillRequest(section: section, title: section.title)
                        } label: {
                            HStack(spacing: 12) {
                                SectionGlyphBadge(section: section)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(section.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    Text("\(section.maxMarks) marks on \(appState.targetGrade.title) paper")
                                        .font(.caption)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                }
                                Spacer()
                                Image(systemName: "play.circle.fill")
                                    .font(.title3)
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func labRow(title: String, subtitle: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    .frame(width: 34, height: 34)
                    .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct DrillRequest: Identifiable {
    let id = UUID()
    let section: Grade5Section
    let title: String
}

/// Screen 3: Interactive 11-Line Grand Staff C-Clef Slider + Tactile One-Octave Keyboard
public struct ClefExplorerView: View {
    @State private var selectedClef: Clef = .tenor

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                Picker("Clef", selection: $selectedClef) {
                    ForEach(Clef.allCases) { clef in
                        Text(clef.title).tag(clef)
                    }
                }
                .pickerStyle(.segmented)

                DuoAdaptiveSplitView {
                    grandStaffCanvasCard
                } secondary: {
                    VStack(spacing: ChromaticlySpacing.sectionGap) {
                        AlabasterCard {
                            Text("Slide or tap a clef — Middle C (C4) always stays locked to the centre of the C-clef.")
                                .font(.subheadline)
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        keyboardStrip
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Clef Explorer")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    AudioTheoryPlayer.shared.playSinglePitch(.middleC)
                } label: {
                    Label("Play C4", systemImage: "speaker.wave.2.fill")
                }
            }
        }
    }

    private var grandStaffCanvasCard: some View {
        AlabasterCard {
            Canvas { context, size in
                let spacing: CGFloat = 14
                let totalLines = 11
                let totalHeight = spacing * CGFloat(totalLines - 1)
                let topY = (size.height - totalHeight) / 2.0
                let leftX: CGFloat = 24
                let rightX: CGFloat = size.width - 24

                // 11-line Grand Staff (index 0 = top F5 down to index 10 = bottom G2)
                // Middle C (C4) is line index 5!
                let activeTopIndex: Int
                switch selectedClef {
                case .treble: activeTopIndex = 0  // lines 0..4 (F5..E4)
                case .alto: activeTopIndex = 3    // lines 3..7 (G4..F3), C4 on 5
                case .tenor: activeTopIndex = 4   // lines 4..8 (E4..D3), C4 on 5
                case .bass: activeTopIndex = 6    // lines 6..10 (A3..G2)
                }

                for idx in 0..<totalLines {
                    let y = topY + CGFloat(idx) * spacing
                    let isActive = idx >= activeTopIndex && idx <= activeTopIndex + 4
                    var line = Path()
                    line.move(to: CGPoint(x: leftX, y: y))
                    line.addLine(to: CGPoint(x: rightX, y: y))

                    if idx == 5 {
                        context.stroke(line, with: .color(ChromaticlyColor.cobaltAccent), lineWidth: 2.0)
                    } else {
                        context.stroke(
                            line,
                            with: .color(isActive ? ChromaticlyColor.inkPrimary : ChromaticlyColor.hairline),
                            lineWidth: isActive ? 1.4 : 0.9
                        )
                    }
                }

                let c4Y = topY + 5.0 * spacing
                let smuflSize = spacing * 4.0
                switch selectedClef {
                case .treble:
                    context.draw(
                        Text(SMuFLGlyph.gClef)
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: leftX + 34, y: topY + 3.0 * spacing),
                        anchor: .center
                    )
                case .alto, .tenor:
                    context.draw(
                        Text(SMuFLGlyph.cClef)
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: leftX + 34, y: c4Y),
                        anchor: .center
                    )
                case .bass:
                    context.draw(
                        Text(SMuFLGlyph.fClef)
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: leftX + 34, y: topY + 7.0 * spacing),
                        anchor: .center
                    )
                }

                let noteX = size.width * 0.44
                context.draw(
                    Text(SMuFLGlyph.noteheadWhole)
                        .font(BravuraFontLoader.font(size: smuflSize))
                        .foregroundStyle(ChromaticlyColor.inkPrimary),
                    at: CGPoint(x: noteX, y: c4Y),
                    anchor: .center
                )

                let pillWidth: CGFloat = 104
                let pillX = min(rightX - pillWidth, noteX + 20)
                let labelRect = CGRect(x: pillX, y: c4Y - 11, width: pillWidth, height: 22)
                context.fill(
                    Path(roundedRect: labelRect, cornerRadius: 11),
                    with: .color(ChromaticlyColor.cobaltAccent)
                )
                context.draw(
                    Text("Middle C (C4)")
                        .font(.caption2.bold())
                        .foregroundStyle(.white),
                    at: CGPoint(x: labelRect.midX, y: labelRect.midY),
                    anchor: .center
                )
            }
            .frame(height: 220)
        }
    }

    private var keyboardStrip: some View {
        let whiteNotes: [(String, Pitch, Bool)] = [
            ("C4", Pitch(letter: .c, octave: 4), true),
            ("D4", Pitch(letter: .d, octave: 4), false),
            ("E4", Pitch(letter: .e, octave: 4), false),
            ("F4", Pitch(letter: .f, octave: 4), false),
            ("G4", Pitch(letter: .g, octave: 4), false),
            ("A4", Pitch(letter: .a, octave: 4), false),
            ("B4", Pitch(letter: .b, octave: 4), false),
            ("C5", Pitch(letter: .c, octave: 5), false),
        ]
        let blackNotes: [(Int, Pitch)] = [
            (0, Pitch(letter: .c, accidental: .sharp, octave: 4)),
            (1, Pitch(letter: .d, accidental: .sharp, octave: 4)),
            (3, Pitch(letter: .f, accidental: .sharp, octave: 4)),
            (4, Pitch(letter: .g, accidental: .sharp, octave: 4)),
            (5, Pitch(letter: .a, accidental: .sharp, octave: 4)),
        ]
        return AlabasterCard {
            GeometryReader { geo in
                let gap: CGFloat = 3
                let whiteCount = CGFloat(whiteNotes.count)
                let whiteWidth = (geo.size.width - gap * (whiteCount - 1)) / whiteCount
                let blackWidth = whiteWidth * 0.62

                ZStack(alignment: .topLeading) {
                    HStack(spacing: gap) {
                        ForEach(whiteNotes, id: \.0) { label, pitch, isMiddleC in
                            Button {
                                AudioTheoryPlayer.shared.playSinglePitch(pitch)
                            } label: {
                                VStack {
                                    Spacer()
                                    Text(label)
                                        .font(.caption2.bold())
                                        .foregroundStyle(isMiddleC ? .white : ChromaticlyColor.inkPrimary)
                                        .padding(.bottom, 10)
                                }
                                .frame(width: whiteWidth, height: 128)
                                .background(
                                    isMiddleC ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterCanvas,
                                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .strokeBorder(ChromaticlyColor.hairline, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    ForEach(blackNotes, id: \.0) { seamIdx, pitch in
                        let seamX = CGFloat(seamIdx + 1) * (whiteWidth + gap) - gap / 2.0
                        Button {
                            AudioTheoryPlayer.shared.playSinglePitch(pitch)
                        } label: {
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(Color(red: 0.12, green: 0.13, blue: 0.16))
                                .frame(width: blackWidth, height: 78)
                                .shadow(color: Color.black.opacity(0.22), radius: 3, x: 0, y: 2)
                        }
                        .buttonStyle(.plain)
                        .offset(x: seamX - blackWidth / 2.0)
                    }
                }
            }
            .frame(height: 128)
        }
    }
}

public struct TranspositionLabView: View {
    @State private var instrument: TheoryCalculator.TransposingInstrument = .clarinetBb
    @State private var concertNote: Pitch = Pitch(letter: .c, octave: 4)

    private let candidates: [Pitch] = [
        Pitch(letter: .c, octave: 4),
        Pitch(letter: .d, octave: 4),
        Pitch(letter: .e, octave: 4),
        Pitch(letter: .f, octave: 4),
        Pitch(letter: .g, octave: 4),
        Pitch(letter: .a, octave: 4),
        Pitch(letter: .b, accidental: .flat, octave: 4),
    ]

    public init() {}

    public var body: some View {
        let written = instrument.writtenFromConcert(concertNote)
        ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    Picker("Instrument", selection: $instrument) {
                        ForEach(TheoryCalculator.TransposingInstrument.allCases) { inst in
                            Text(inst.rawValue).tag(inst)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                DuoAdaptiveSplitView {
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Concert pitch: \(concertNote.displayName)")
                                .font(.headline)
                            StaveView(score: StaveScore(clef: .treble, notes: [StaveNote(pitches: [concertNote], duration: 4.0)]))
                                .frame(height: 135)
                        }
                    }
                } secondary: {
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Written pitch: \(written.displayName)")
                                .font(.headline)
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            StaveView(score: StaveScore(clef: .treble, notes: [StaveNote(pitches: [written], duration: 4.0)]))
                                .frame(height: 135)
                        }
                    }
                }

                AlabasterCard {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Pick concert pitch")
                            .font(.subheadline.weight(.semibold))
                        HStack(spacing: 8) {
                            ForEach(candidates, id: \.self) { pitch in
                                Button {
                                    concertNote = pitch
                                    AudioTheoryPlayer.shared.playSinglePitch(pitch)
                                } label: {
                                    Text(pitch.pitchClassName)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(concertNote == pitch ? .white : ChromaticlyColor.inkPrimary)
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                        .background(
                                            concertNote == pitch ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.alabasterCanvas,
                                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Transposition Lab")
    }
}

public struct IrregularMeterPadView: View {
    @State private var selectedTime = TimeSignature(5, 4)
    @State private var grouping: [Int] = [3, 2]
    @State private var activeBeat: Int?

    private let metres: [TimeSignature] = [
        TimeSignature(5, 4),
        TimeSignature(7, 4),
        TimeSignature(5, 8),
        TimeSignature(7, 8),
    ]

    public init() {}

    private var groupingOptions: [[Int]] {
        if selectedTime.numerator == 5 {
            return [[3, 2], [2, 3]]
        }
        return [[2, 2, 3], [3, 2, 2], [2, 3, 2]]
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                Picker("Metre", selection: $selectedTime) {
                    ForEach(metres, id: \.display) { m in
                        Text(m.display).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedTime) { _, newValue in
                    grouping = newValue.defaultGrouping
                    activeBeat = nil
                }

                HStack(spacing: 8) {
                    ForEach(groupingOptions, id: \.self) { opt in
                        let label = opt.map(String.init).joined(separator: " + ")
                        let isSelected = grouping == opt
                        Button {
                            grouping = opt
                            activeBeat = nil
                        } label: {
                            Text(label)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(isSelected ? .white : ChromaticlyColor.inkPrimary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(
                                    isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite,
                                    in: Capsule()
                                )
                                .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: isSelected ? 0 : 1))
                        }
                        .buttonStyle(.plain)
                    }
                }

                AlabasterCard {
                    VStack(spacing: 16) {
                        Text("\(selectedTime.display) · Grouping \(grouping.map(String.init).joined(separator: " + "))")
                            .font(.headline)
                            .foregroundStyle(ChromaticlyColor.inkPrimary)

                        HStack(spacing: 10) {
                            ForEach(0..<selectedTime.numerator, id: \.self) { beat in
                                let isAccent = isBeatAccented(beat, grouping: grouping)
                                let isActive = activeBeat == beat
                                Circle()
                                    .fill(isActive
                                          ? ChromaticlyColor.amberAttention
                                          : (isAccent ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cobaltAccent.opacity(0.25)))
                                    .frame(width: isAccent ? 40 : 30, height: isAccent ? 40 : 30)
                                    .scaleEffect(isActive ? 1.18 : 1.0)
                                    .animation(.spring(response: 0.2, dampingFraction: 0.65), value: isActive)
                                    .overlay(
                                        Text("\(beat + 1)")
                                            .font(.caption.bold())
                                            .foregroundStyle(isAccent || isActive ? .white : ChromaticlyColor.inkPrimary)
                                    )
                            }
                        }

                        Button {
                            AudioTheoryPlayer.shared.playIrregularPulse(grouping: grouping)
                            Task { await animatePulse() }
                        } label: {
                            Label("Feel the beat pulse", systemImage: "iphone.radiowaves.left.and.right")
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Irregular Meter")
    }

    @MainActor
    private func animatePulse() async {
        let totalBeats = selectedTime.numerator
        for beat in 0..<totalBeats {
            activeBeat = beat
            try? await Task.sleep(for: .milliseconds(360))
        }
        activeBeat = nil
    }

    private func isBeatAccented(_ beat: Int, grouping: [Int]) -> Bool {
        var cursor = 0
        for g in grouping {
            if beat == cursor { return true }
            cursor += g
        }
        return false
    }
}
