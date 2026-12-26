import AudioKitEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Screen 2: Learn hub — compact Labs, section mastery rings, and real visual micro-lessons.
public struct PracticeView: View {
    @Environment(AppState.self) private var appState
    @State private var drillRequest: DrillRequest?
    @State private var selectedLesson: Grade5Lesson?
    @State private var showClefExplorer = false
    @State private var showTranspositionLab = false
    @State private var showMeterPad = false
    @State private var selectedGuideGrade: ExamGrade?
    @State private var showPaywall = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    Text("Learn")
                        .font(.system(.title, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)

                    DuoAdaptiveSplitView {
                        VStack(spacing: ChromaticlySpacing.sectionGap) {
                            tactileLabsRow
                            sectionDrillsList
                        }
                    } secondary: {
                        studyGuidesSection
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
            }
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationDestination(isPresented: $showClefExplorer) { ClefExplorerView() }
            .navigationDestination(isPresented: $showTranspositionLab) { TranspositionLabView() }
            .navigationDestination(isPresented: $showMeterPad) { IrregularMeterPadView() }
            .sheet(item: $selectedLesson) { lesson in
                MicroLessonView(lesson: lesson)
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
            .fullScreenCover(item: $drillRequest) { req in
                ActiveDrillView(
                    title: req.title,
                    sections: Array(repeating: req.section, count: 6),
                    grade: appState.targetGrade,
                    seedOffset: req.seedOffset
                )
            }
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var tactileLabsRow: some View {
        HStack(spacing: 10) {
            labTile(title: "Clefs", lab: .clefs) { showClefExplorer = true }
            labTile(title: "Transpose", lab: .transpose) { showTranspositionLab = true }
            labTile(title: "Metre", lab: .meter) { showMeterPad = true }
        }
    }

    private func labTile(title: LocalizedStringKey, lab: TactileLabKind, action: @escaping () -> Void) -> some View {
        let unlocked = EntitlementPolicy.canAccessLab(lab, isUnlocked: appState.isGrade5Unlocked)
        return Button {
            if unlocked {
                action()
            } else {
                showPaywall = true
            }
        } label: {
            VStack(spacing: 8) {
                LabIconView(lab: lab, size: 22)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
            }
            .frame(maxWidth: .infinity, minHeight: 84, maxHeight: 84)
            .overlay(alignment: .topTrailing) {
                if !unlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                        .padding(8)
                        .accessibilityLabel("Locked")
                }
            }
            .background(ChromaticlyColor.cardWhite, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(ChromaticlyColor.hairline, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var sectionDrillsList: some View {
        let summary = appState.readiness
        let weakest = summary.sections.contains { $0.state == .building } ? summary.weakestSection : nil
        let canDrill = EntitlementPolicy.canAccessSectionDrill(isUnlocked: appState.isGrade5Unlocked)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Drill by section")
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                if !canDrill {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(.caption2)
                            Text("Grades 1–5 Pass")
                                .font(.caption2.weight(.semibold))
                        }
                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(summary.sections.enumerated()), id: \.element.id) { idx, item in
                        if idx > 0 { Divider() }
                        let counts = appState.sectionTopicCounts(for: item.section)
                        let tint: Color = switch item.state {
                        case .floorMet: ChromaticlyColor.sageMastery
                        case .building: ChromaticlyColor.amberAttention
                        case .notStarted: ChromaticlyColor.sectionAccent(for: item.section)
                        }
                        let progress = Double(counts.done) / Double(max(1, counts.total))

                        Button {
                            if canDrill {
                                drillRequest = DrillRequest(section: item.section, title: item.section.title)
                            } else {
                                showPaywall = true
                            }
                        } label: {
                            HStack(spacing: 12) {
                                MiniProgressRing(progress: progress, tint: tint) {
                                    SectionGlyphBadge(section: item.section, tint: tint)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey(item.section.title))
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    Text(item.state == .notStarted
                                         ? String(format: L("%d marks"), item.maxMarks)
                                         : String(format: L("%d/%d topics · %@"), counts.done, counts.total, item.compactFractionText))
                                        .font(.caption.monospacedDigit())
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                }
                                Spacer()
                                if !canDrill {
                                    Image(systemName: "lock.fill")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.7))
                                } else if weakest == item.section {
                                    Text("Focus")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(ChromaticlyColor.amberAttention)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(ChromaticlyColor.amberAttention.opacity(0.14), in: Capsule())
                                } else if item.state == .floorMet {
                                    Image(systemName: ChromaticlyIcon.masteryCheck)
                                        .foregroundStyle(ChromaticlyColor.sageMastery)
                                } else {
                                    Image(systemName: ChromaticlyIcon.chevronRight)
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.5))
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var studyGuidesSection: some View {
        let availableGrades = CurriculumStore.shared.availableGrades(upTo: appState.targetGrade)
        let activeGrade: ExamGrade = {
            if let selectedGuideGrade, availableGrades.contains(selectedGuideGrade) {
                return selectedGuideGrade
            }
            return appState.targetGrade
        }()
        let allLessons = CurriculumStore.shared.lessons(for: activeGrade)
        let visible = Array(allLessons.prefix(5))

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Guides")
                    .font(.headline)
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                if availableGrades.count > 1 {
                    NavigationLink {
                        StudyGuidesView(initialGrade: activeGrade)
                    } label: {
                        Text(String(format: L("Grades 1–%d"), appState.targetGrade.rawValue))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                    }
                    .buttonStyle(.plain)
                }
            }

            if availableGrades.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(availableGrades) { grade in
                            let active = grade == activeGrade
                            Button {
                                withAnimation(.snappy) { selectedGuideGrade = grade }
                            } label: {
                                Text(grade.title)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(active ? .white : ChromaticlyColor.inkSecondary)
                                    .padding(.horizontal, 12)
                                    .frame(minHeight: 34)
                                    .background(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                                    .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: active ? 0 : 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            AlabasterCard {
                VStack(spacing: 12) {
                    ForEach(Array(visible.enumerated()), id: \.element.id) { idx, lesson in
                        if idx > 0 { Divider() }
                        let prog = appState.lessonProgress(for: lesson)
                        let isDone = prog.done >= prog.total
                        let canOpen = EntitlementPolicy.canAccessGuide(at: idx, isUnlocked: appState.isGrade5Unlocked)
                        Button {
                            if canOpen {
                                selectedLesson = lesson
                            } else {
                                showPaywall = true
                            }
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(appState.terminology.localize(lesson.title))
                                        .font(.subheadline.weight(.medium))
                                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        .multilineTextAlignment(.leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(LocalizedStringKey(lesson.section.title))
                                        .font(.caption)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                }
                                Spacer()
                                if activeGrade != appState.targetGrade {
                                    GradeBadgePill(grade: activeGrade)
                                }
                                if !canOpen {
                                    Image(systemName: "lock.fill")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.7))
                                } else if isDone {
                                    Image(systemName: ChromaticlyIcon.masteryCheck)
                                        .foregroundStyle(ChromaticlyColor.sageMastery)
                                } else if prog.done > 0 {
                                    Text("\(prog.done)/\(prog.total)")
                                        .font(.caption2.monospacedDigit().bold())
                                        .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(ChromaticlyColor.cobaltAccent.opacity(0.10), in: Capsule())
                                } else {
                                    Image(systemName: ChromaticlyIcon.chevronRight)
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkSecondary.opacity(0.5))
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }

                    if allLessons.count > 5 || availableGrades.count > 1 {
                        Divider()
                        NavigationLink {
                            StudyGuidesView(initialGrade: activeGrade)
                        } label: {
                            HStack {
                                Text(availableGrades.count > 1
                                     ? String(format: L("Browse all Grades 1–%d guides"), appState.targetGrade.rawValue)
                                     : String(format: L("All %d guides"), allLessons.count))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                Spacer()
                                Image(systemName: ChromaticlyIcon.chevronRight)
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
}

private struct MiniProgressRing<Content: View>: View {
    let progress: Double
    let tint: Color
    let content: Content

    init(progress: Double, tint: Color, @ViewBuilder content: () -> Content) {
        self.progress = min(1.0, max(0.0, progress))
        self.tint = tint
        self.content = content()
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(ChromaticlyColor.hairline, lineWidth: 2.5)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            content
                .scaleEffect(0.84)
        }
        .frame(width: 38, height: 38)
    }
}

private struct DrillRequest: Identifiable {
    let id = UUID()
    let section: Grade5Section
    let title: String
    let seedOffset: UInt64 = UInt64.random(in: 1...999_999)
}

/// Interactive 11-Line Grand Staff C-Clef Explorer with full 4-clef support and tactile piano.
public struct ClefExplorerView: View {
    @State private var selectedClef: Clef = .tenor
    @State private var lastPitch: Pitch = .middleC
    @State private var baseOctave: Int = 4

    public init() {}

    private var clefExplanation: String {
        switch selectedClef {
        case .treble: "Treble (G) clef fixes G4 on the 2nd line; Middle C (C4) sits on the first ledger line below."
        case .alto: "Alto (C) clef fixes Middle C (C4) on the middle (3rd) line — used mainly by the viola."
        case .tenor: "Tenor (C) clef fixes Middle C (C4) on the 4th line — used for high cello, bassoon, and trombone passages."
        case .bass: "Bass (F) clef fixes F3 on the 4th line; Middle C (C4) sits on the first ledger line above."
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                Picker("Clef", selection: $selectedClef) {
                    ForEach(Clef.allCases) { clef in
                        Text(clef.title).tag(clef)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: selectedClef) { _, newClef in
                    switch newClef {
                    case .bass: baseOctave = 2
                    case .tenor, .alto: baseOctave = 3
                    case .treble: baseOctave = 4
                    }
                }

                DuoAdaptiveSplitView {
                    grandStaffCanvasCard
                } secondary: {
                    VStack(spacing: ChromaticlySpacing.sectionGap) {
                        AlabasterCard {
                            Text(clefExplanation)
                                .font(.subheadline)
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        AlabasterCard {
                            VStack(spacing: 10) {
                                HStack {
                                    Text("Octave")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                    Spacer()
                                    Picker("Octave", selection: $baseOctave) {
                                        Text("C2").tag(2)
                                        Text("C3").tag(3)
                                        Text("C4").tag(4)
                                        Text("C5").tag(5)
                                    }
                                    .pickerStyle(.segmented)
                                    .frame(width: 200)
                                }
                                ChromaticlyPianoKeyboard(highlightedPitch: lastPitch, baseOctave: baseOctave) { pitch in
                                    lastPitch = pitch
                                    AudioTheoryPlayer.shared.playSinglePitch(pitch)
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
        .navigationTitle("Clefs")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    lastPitch = .middleC
                    AudioTheoryPlayer.shared.playSinglePitch(.middleC)
                } label: {
                    Label("Play Middle C", systemImage: ChromaticlyIcon.audioPlay)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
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

                let activeTopIndex: Int = switch selectedClef {
                case .treble: 0
                case .alto: 3
                case .tenor: 4
                case .bass: 6
                }

                for idx in 0..<totalLines {
                    let y = topY + CGFloat(idx) * spacing
                    let isActive = idx >= activeTopIndex && idx <= activeTopIndex + 4
                    var line = Path()
                    line.move(to: CGPoint(x: leftX, y: y))
                    line.addLine(to: CGPoint(x: rightX, y: y))
                    if idx == 5 {
                        context.stroke(line, with: .color(ChromaticlyColor.cobaltAccent.opacity(0.65)), lineWidth: 1.8)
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
                        Text(SMuFLGlyph.gClef).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: leftX + 34, y: topY + 3.0 * spacing), anchor: .center
                    )
                case .alto, .tenor:
                    context.draw(
                        Text(SMuFLGlyph.cClef).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: leftX + 34, y: c4Y), anchor: .center
                    )
                case .bass:
                    context.draw(
                        Text(SMuFLGlyph.fClef).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: leftX + 34, y: topY + 7.0 * spacing), anchor: .center
                    )
                }

                let noteX = size.width * 0.44
                let stepsFromC4 = lastPitch.diatonicStep - Pitch.middleC.diatonicStep
                let clampedSteps = max(-9, min(9, stepsFromC4))
                let noteY = c4Y - CGFloat(clampedSteps) * (spacing / 2.0)

                if lastPitch.accidental != .natural {
                    context.draw(
                        Text(SMuFLGlyph.glyph(for: lastPitch.accidental))
                            .font(BravuraFontLoader.font(size: smuflSize))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent),
                        at: CGPoint(x: noteX - 20, y: noteY), anchor: .center
                    )
                }

                context.draw(
                    Text(SMuFLGlyph.noteheadWhole)
                        .font(BravuraFontLoader.font(size: smuflSize))
                        .foregroundStyle(lastPitch.midiNumber == Pitch.middleC.midiNumber ? ChromaticlyColor.inkPrimary : ChromaticlyColor.cobaltAccent),
                    at: CGPoint(x: noteX, y: noteY), anchor: .center
                )

                let pillText = lastPitch.midiNumber == Pitch.middleC.midiNumber ? "Middle C (C4)" : lastPitch.displayName
                let pillWidth: CGFloat = pillText.count > 6 ? 104 : 58
                let pillX = min(rightX - pillWidth, noteX + 20)
                let labelRect = CGRect(x: pillX, y: noteY - 11, width: pillWidth, height: 22)
                context.fill(Path(roundedRect: labelRect, cornerRadius: 11), with: .color(ChromaticlyColor.cobaltAccent))
                context.draw(
                    Text(pillText).font(.caption2.bold()).foregroundStyle(.white),
                    at: CGPoint(x: labelRect.midX, y: labelRect.midY), anchor: .center
                )
            }
            .frame(height: 220)
        }
    }
}

public struct TranspositionLabView: View {
    @State private var instrument: TheoryCalculator.TransposingInstrument = .clarinetBb
    @State private var concertNote: Pitch = Pitch(letter: .c, octave: 4)

    private let candidates: [Pitch] = [
        Pitch(letter: .c, octave: 4),
        Pitch(letter: .d, octave: 4),
        Pitch(letter: .e, accidental: .flat, octave: 4),
        Pitch(letter: .e, octave: 4),
        Pitch(letter: .f, octave: 4),
        Pitch(letter: .f, accidental: .sharp, octave: 4),
        Pitch(letter: .g, octave: 4),
        Pitch(letter: .a, octave: 4),
        Pitch(letter: .b, accidental: .flat, octave: 4),
        Pitch(letter: .b, octave: 4),
    ]

    public init() {}

    private var intervalDescription: String {
        switch instrument.writtenAboveConcert.semitones {
        case 2: "Written a major 2nd higher than concert"
        case 3: "Written a minor 3rd higher than concert"
        default: "Written a perfect 5th higher than concert"
        }
    }

    public var body: some View {
        let written = instrument.writtenFromConcert(concertNote)
        ScrollView {
            VStack(spacing: ChromaticlySpacing.sectionGap) {
                AlabasterCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Picker("Instrument", selection: $instrument) {
                            ForEach(TheoryCalculator.TransposingInstrument.allCases) { inst in
                                Text(inst.rawValue).tag(inst)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Text("\(intervalDescription) · Concert \(concertNote.displayName) → Written \(written.displayName)")
                            .font(.caption)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                    }
                }

                DuoAdaptiveSplitView {
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Concert pitch · \(concertNote.displayName)").font(.headline)
                                Spacer()
                                Button {
                                    AudioTheoryPlayer.shared.playSinglePitch(concertNote)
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
                            StaveView(score: StaveScore(clef: .treble, notes: [StaveNote(pitches: [concertNote], duration: 4.0)]))
                                .frame(height: 135)
                        }
                    }
                } secondary: {
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Written pitch · \(written.displayName)")
                                    .font(.headline)
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                Spacer()
                                Button {
                                    AudioTheoryPlayer.shared.playSinglePitch(written)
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
                            StaveView(score: StaveScore(clef: .treble, notes: [StaveNote(pitches: [written], duration: 4.0)]))
                                .frame(height: 135)
                        }
                    }
                }

                AlabasterCard {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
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
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Transpose")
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
        selectedTime.numerator == 5 ? [[3, 2], [2, 3]] : [[2, 2, 3], [3, 2, 2], [2, 3, 2]]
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
                                .background(isSelected ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                                .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: isSelected ? 0 : 1))
                        }
                        .buttonStyle(.plain)
                    }
                }

                AlabasterCard {
                    VStack(spacing: 16) {
                        Text("\(selectedTime.display) · \(grouping.map(String.init).joined(separator: " + "))")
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
                            AudioTheoryPlayer.shared.playMetrePulse(grouping: grouping)
                            Task { await animatePulse() }
                        } label: {
                            Label("Feel pulse", systemImage: ChromaticlyIcon.hapticPulse)
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    }
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
        }
        .background(ChromaticlyColor.alabasterCanvas)
        .navigationTitle("Metre")
    }

    @MainActor
    private func animatePulse() async {
        for beat in 0..<selectedTime.numerator {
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
