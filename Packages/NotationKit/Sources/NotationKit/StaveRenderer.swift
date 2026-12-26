import MusicTheoryCore
import SwiftUI

/// Pure Canvas drawing routines for single staves, multi-bar excerpts, ornaments, tuplets, ties, and grand staves.
enum StaveRenderer {
    struct Style {
        let inkColor: Color
        let accentColor: Color
        let highlightColor: Color
        let showDiagnosticHighlight: Bool
        let highlightNoteIndex: Int?
        let previewPitch: Pitch?
        let showFinalBarline: Bool
    }

    static func draw(score: StaveScore, style: Style, in context: inout GraphicsContext, size: CGSize) {
        let isDual = score.secondaryNotes != nil && score.secondaryClef != nil
        if isDual, let lowerClef = score.secondaryClef, let lowerNotes = score.secondaryNotes {
            drawDualStaff(
                score: score,
                lowerClef: lowerClef,
                lowerNotes: lowerNotes,
                style: style,
                in: &context,
                size: size
            )
            return
        }

        if score.isMultiSystem, drawTwoSystemStaff(score: score, style: style, in: &context, size: size) {
            return
        }

        let isMultiBar = score.notes.contains(where: \.barlineBefore)
        let hasTopText = score.tempoText != nil || isMultiBar || score.notes.contains { $0.annotation != nil }
        let densityCap: CGFloat = (isMultiBar && score.notes.count >= 10) ? 10.6 : 13.5
        let staffSpacing: CGFloat = min(densityCap, max(7.8, min(size.height / (hasTopText ? 12.6 : 11.5), size.width / (isMultiBar ? 33.0 : 26.0))))
        let staffHeight = staffSpacing * 4.0
        let topLineY = (size.height - staffHeight) / 2.0 + (hasTopText ? staffSpacing * 0.65 : 0)
        let leftMargin: CGFloat = 16
        let rightMargin: CGFloat = size.width - 16

        if let tempo = score.tempoText, !tempo.isEmpty {
            context.draw(
                Text(tempo).font(.system(size: max(10, staffSpacing * 0.95), weight: .semibold, design: .serif)).italic().foregroundStyle(style.inkColor),
                at: CGPoint(x: leftMargin + 2, y: max(11, topLineY - staffSpacing * 2.1)),
                anchor: .leading
            )
        }

        let headerEndX = drawHeader(
            clef: score.clef,
            keySignature: score.keySignature,
            customKeyPositions: score.customKeySignaturePositions,
            highlightKeySigIndex: score.highlightKeySigIndex,
            timeSignature: score.timeSignature,
            leftMargin: leftMargin,
            topLineY: topLineY,
            rightMargin: rightMargin,
            staffSpacing: staffSpacing,
            style: style,
            in: &context
        )

        drawNotes(
            notes: score.notes,
            clef: score.clef,
            keySignature: score.keySignature,
            timeSignature: score.timeSignature,
            noteAreaStart: headerEndX + staffSpacing * 0.65,
            rightMargin: rightMargin,
            topLineY: topLineY,
            staffSpacing: staffSpacing,
            dynamicMark: score.dynamicMark,
            drawBarNumbers: true,
            style: style,
            in: &context
        )
    }

    private static func drawTwoSystemStaff(
        score: StaveScore,
        style: Style,
        in context: inout GraphicsContext,
        size: CGSize
    ) -> Bool {
        let breakBar = score.systemBreakBar ?? ((score.barCount + 1) / 2 + 1)
        var bar = 1
        var splitIdx: Int?
        for idx in score.notes.indices where idx > 0 && score.notes[idx].barlineBefore {
            bar += 1
            if bar == breakBar {
                splitIdx = idx
                break
            }
        }
        guard let splitIdx, splitIdx > 0, splitIdx < score.notes.count else { return false }

        let system1Notes = Array(score.notes[0..<splitIdx])
        let firstSys2 = score.notes[splitIdx]
        let strippedFirstSys2 = StaveNote(
            pitches: firstSys2.pitches,
            duration: firstSys2.duration,
            isRest: firstSys2.isRest,
            printedAccidental: firstSys2.printedAccidental,
            isHighlighted: firstSys2.isHighlighted,
            barlineBefore: false,
            ornament: firstSys2.ornament,
            articulation: firstSys2.articulation,
            annotation: firstSys2.annotation,
            tupletNumber: firstSys2.tupletNumber,
            tiedToNext: firstSys2.tiedToNext,
            beamBreakBefore: firstSys2.beamBreakBefore,
            dynamicMark: firstSys2.dynamicMark
        )
        let system2Notes = [strippedFirstSys2] + Array(score.notes[(splitIdx + 1)...])

        let staffSpacing: CGFloat = min(9.4, max(6.8, min(size.height / 21.8, size.width / 37.0)))
        let staffHeight = staffSpacing * 4.0
        let gap = staffSpacing * 6.0
        let totalHeight = staffHeight * 2 + gap
        let upperTopY = (size.height - totalHeight) / 2.0 + (score.tempoText != nil ? staffSpacing * 0.65 : 0)
        let lowerTopY = upperTopY + staffHeight + gap
        let leftMargin: CGFloat = 10
        let rightMargin: CGFloat = size.width - 10

        if let tempo = score.tempoText, !tempo.isEmpty {
            context.draw(
                Text(tempo).font(.system(size: max(9.5, staffSpacing * 0.96), weight: .semibold, design: .serif)).italic().foregroundStyle(style.inkColor),
                at: CGPoint(x: leftMargin + 2, y: max(10, upperTopY - staffSpacing * 2.15)),
                anchor: .leading
            )
        }

        let header1End = drawHeader(
            clef: score.clef,
            keySignature: score.keySignature,
            customKeyPositions: score.customKeySignaturePositions,
            highlightKeySigIndex: score.highlightKeySigIndex,
            timeSignature: score.timeSignature,
            leftMargin: leftMargin,
            topLineY: upperTopY,
            rightMargin: rightMargin,
            staffSpacing: staffSpacing,
            style: style,
            in: &context
        )
        let style1 = Style(
            inkColor: style.inkColor,
            accentColor: style.accentColor,
            highlightColor: style.highlightColor,
            showDiagnosticHighlight: style.showDiagnosticHighlight,
            highlightNoteIndex: style.highlightNoteIndex.flatMap { $0 < splitIdx ? $0 : nil },
            previewPitch: nil,
            showFinalBarline: false
        )
        drawNotes(
            notes: system1Notes,
            clef: score.clef,
            keySignature: score.keySignature,
            timeSignature: score.timeSignature,
            noteAreaStart: header1End + staffSpacing * 0.55,
            rightMargin: rightMargin,
            topLineY: upperTopY,
            staffSpacing: staffSpacing,
            dynamicMark: score.dynamicMark,
            drawBarNumbers: true,
            startingBarNumber: 1,
            style: style1,
            in: &context
        )

        let header2End = drawHeader(
            clef: score.clef,
            keySignature: score.keySignature,
            customKeyPositions: nil,
            highlightKeySigIndex: nil,
            timeSignature: nil,
            leftMargin: leftMargin,
            topLineY: lowerTopY,
            rightMargin: rightMargin,
            staffSpacing: staffSpacing,
            style: style,
            in: &context
        )
        let style2 = Style(
            inkColor: style.inkColor,
            accentColor: style.accentColor,
            highlightColor: style.highlightColor,
            showDiagnosticHighlight: style.showDiagnosticHighlight,
            highlightNoteIndex: style.highlightNoteIndex.flatMap { $0 >= splitIdx ? $0 - splitIdx : nil },
            previewPitch: nil,
            showFinalBarline: style.showFinalBarline
        )
        drawNotes(
            notes: system2Notes,
            clef: score.clef,
            keySignature: score.keySignature,
            timeSignature: score.timeSignature,
            noteAreaStart: header2End + staffSpacing * 0.55,
            rightMargin: rightMargin,
            topLineY: lowerTopY,
            staffSpacing: staffSpacing,
            dynamicMark: nil,
            drawBarNumbers: true,
            startingBarNumber: breakBar,
            style: style2,
            in: &context
        )
        return true
    }

    private static func drawDualStaff(
        score: StaveScore,
        lowerClef: Clef,
        lowerNotes: [StaveNote],
        style: Style,
        in context: inout GraphicsContext,
        size: CGSize
    ) {
        let staffSpacing: CGFloat = min(11.0, max(7.2, size.height / 19.0))
        let staffHeight = staffSpacing * 4.0
        let gap = staffSpacing * 4.6
        let totalHeight = staffHeight * 2 + gap
        let upperTopY = (size.height - totalHeight) / 2.0 + (score.tempoText != nil ? staffSpacing * 0.5 : 0)
        let lowerTopY = upperTopY + staffHeight + gap
        let labelOffset: CGFloat = score.grandStaffBrace ? 18 : 26
        let leftMargin: CGFloat = 14 + labelOffset
        let rightMargin: CGFloat = size.width - 16

        if let tempo = score.tempoText, !tempo.isEmpty {
            context.draw(
                Text(tempo).font(.system(size: max(10, staffSpacing * 1.0), weight: .semibold, design: .serif)).italic().foregroundStyle(style.inkColor),
                at: CGPoint(x: leftMargin, y: max(10, upperTopY - staffSpacing * 1.9)),
                anchor: .leading
            )
        }

        if score.grandStaffBrace {
            var joinLine = Path()
            joinLine.move(to: CGPoint(x: leftMargin, y: upperTopY))
            joinLine.addLine(to: CGPoint(x: leftMargin, y: lowerTopY + staffHeight))
            context.stroke(joinLine, with: .color(style.inkColor.opacity(0.9)), lineWidth: 1.4)
            drawBrace(x: leftMargin - 5, topY: upperTopY, bottomY: lowerTopY + staffHeight, color: style.inkColor, in: &context)
        } else {
            let labelFont = Font.system(size: max(11, staffSpacing * 1.2), weight: .bold, design: .serif)
            context.draw(Text("A").font(labelFont).foregroundStyle(style.accentColor), at: CGPoint(x: 16, y: upperTopY + staffHeight / 2.0), anchor: .center)
            context.draw(Text("B").font(labelFont).foregroundStyle(style.accentColor), at: CGPoint(x: 16, y: lowerTopY + staffHeight / 2.0), anchor: .center)
        }

        let upperHeaderEnd = drawHeader(
            clef: score.clef,
            keySignature: score.keySignature,
            customKeyPositions: score.customKeySignaturePositions,
            highlightKeySigIndex: score.highlightKeySigIndex,
            timeSignature: score.timeSignature,
            leftMargin: leftMargin,
            topLineY: upperTopY,
            rightMargin: rightMargin,
            staffSpacing: staffSpacing,
            style: style,
            in: &context
        )
        let lowerHeaderEnd = drawHeader(
            clef: lowerClef,
            keySignature: score.keySignature,
            customKeyPositions: nil,
            highlightKeySigIndex: nil,
            timeSignature: score.timeSignature,
            leftMargin: leftMargin,
            topLineY: lowerTopY,
            rightMargin: rightMargin,
            staffSpacing: staffSpacing,
            style: style,
            in: &context
        )
        let sharedStart = max(upperHeaderEnd, lowerHeaderEnd) + staffSpacing * 0.65

        drawNotes(
            notes: score.notes,
            clef: score.clef,
            keySignature: score.keySignature,
            timeSignature: score.timeSignature,
            noteAreaStart: sharedStart,
            rightMargin: rightMargin,
            topLineY: upperTopY,
            staffSpacing: staffSpacing,
            dynamicMark: score.dynamicMark,
            drawBarNumbers: score.grandStaffBrace,
            style: style,
            in: &context
        )

        var lowerStyle = style
        lowerStyle = Style(
            inkColor: style.inkColor,
            accentColor: style.accentColor,
            highlightColor: style.highlightColor,
            showDiagnosticHighlight: style.showDiagnosticHighlight,
            highlightNoteIndex: style.highlightNoteIndex,
            previewPitch: nil,
            showFinalBarline: style.showFinalBarline
        )
        drawNotes(
            notes: lowerNotes,
            clef: lowerClef,
            keySignature: score.keySignature,
            timeSignature: score.timeSignature,
            noteAreaStart: sharedStart,
            rightMargin: rightMargin,
            topLineY: lowerTopY,
            staffSpacing: staffSpacing,
            dynamicMark: nil,
            drawBarNumbers: false,
            style: lowerStyle,
            in: &context
        )

        if score.grandStaffBrace {
            var endConnector = Path()
            endConnector.move(to: CGPoint(x: rightMargin, y: upperTopY))
            endConnector.addLine(to: CGPoint(x: rightMargin, y: lowerTopY + staffHeight))
            context.stroke(endConnector, with: .color(style.inkColor.opacity(0.9)), lineWidth: 1.4)
        }
    }

    private static func drawBrace(x: CGFloat, topY: CGFloat, bottomY: CGFloat, color: Color, in context: inout GraphicsContext) {
        let midY = (topY + bottomY) / 2.0
        let h = bottomY - topY
        var brace = Path()
        brace.move(to: CGPoint(x: x + 2, y: topY))
        brace.addCurve(to: CGPoint(x: x - 6, y: midY), control1: CGPoint(x: x - 8, y: topY + h * 0.14), control2: CGPoint(x: x + 2, y: midY - h * 0.10))
        brace.addCurve(to: CGPoint(x: x + 2, y: bottomY), control1: CGPoint(x: x + 2, y: midY + h * 0.10), control2: CGPoint(x: x - 8, y: bottomY - h * 0.14))
        context.stroke(brace, with: .color(color.opacity(0.9)), lineWidth: 1.75)
    }

    private static func drawHeader(
        clef: Clef,
        keySignature: KeySignature?,
        customKeyPositions: [Int]?,
        highlightKeySigIndex: Int?,
        timeSignature: TimeSignature?,
        leftMargin: CGFloat,
        topLineY: CGFloat,
        rightMargin: CGFloat,
        staffSpacing: CGFloat,
        style: Style,
        in context: inout GraphicsContext
    ) -> CGFloat {
        let halfStep = staffSpacing / 2.0
        let staffHeight = staffSpacing * 4.0
        let bottomLineY = topLineY + staffHeight
        let smuflSize = staffSpacing * 4.0

        for line in 0..<5 {
            let y = bottomLineY - CGFloat(line) * staffSpacing
            var path = Path()
            path.move(to: CGPoint(x: leftMargin, y: y))
            path.addLine(to: CGPoint(x: rightMargin, y: y))
            context.stroke(path, with: .color(style.inkColor.opacity(0.85)), lineWidth: 1.1)
        }

        var cursorX = leftMargin + staffSpacing * 1.65
        let (clefGlyph, clefLineOffset): (String, CGFloat) = switch clef {
        case .treble: (SMuFLGlyph.gClef, 1)
        case .alto: (SMuFLGlyph.cClef, 2)
        case .tenor: (SMuFLGlyph.cClef, 3)
        case .bass: (SMuFLGlyph.fClef, 3)
        }
        context.draw(
            Text(clefGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.inkColor),
            at: CGPoint(x: cursorX, y: bottomLineY - clefLineOffset * staffSpacing),
            anchor: .center
        )

        let keyPositions = customKeyPositions ?? (keySignature.map { StaveLayout.keySignatureStaffPositions(for: $0, clef: clef) } ?? [])
        cursorX += staffSpacing * (keyPositions.count >= 5 ? 2.65 : 2.35)

        if let keySig = keySignature, !keyPositions.isEmpty {
            let accGlyph = keySig.accidentalsCount > 0 ? SMuFLGlyph.accidentalSharp : SMuFLGlyph.accidentalFlat
            let accStepX = staffSpacing * (keyPositions.count >= 5 ? 0.88 : 1.05)
            for (idx, pos) in keyPositions.enumerated() {
                let y = bottomLineY - CGFloat(pos) * halfStep
                if style.showDiagnosticHighlight, highlightKeySigIndex == idx {
                    let ring = Path(ellipseIn: CGRect(x: cursorX - 12, y: y - 12, width: 24, height: 24))
                    context.fill(ring, with: .color(style.highlightColor.opacity(0.16)))
                    context.stroke(ring, with: .color(style.highlightColor), lineWidth: 1.9)
                }
                context.draw(
                    Text(accGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.inkColor),
                    at: CGPoint(x: cursorX, y: y),
                    anchor: .center
                )
                cursorX += accStepX
            }
            cursorX += staffSpacing * 0.35
        }

        if let ts = timeSignature {
            let numGlyphs = SMuFLGlyph.timeSignatureGlyphs(for: ts.numerator)
            let denGlyphs = SMuFLGlyph.timeSignatureGlyphs(for: ts.denominator)
            let tsCenterX = cursorX + staffSpacing * 0.55
            let tsFont = BravuraFontLoader.font(size: smuflSize * 0.92)
            context.draw(Text(numGlyphs).font(tsFont).foregroundStyle(style.inkColor), at: CGPoint(x: tsCenterX, y: topLineY + staffSpacing), anchor: .center)
            context.draw(Text(denGlyphs).font(tsFont).foregroundStyle(style.inkColor), at: CGPoint(x: tsCenterX, y: topLineY + staffSpacing * 3), anchor: .center)
            cursorX += staffSpacing * 1.75
        }

        return cursorX
    }

    private static func drawNotes(
        notes: [StaveNote],
        clef: Clef,
        keySignature: KeySignature?,
        timeSignature: TimeSignature?,
        noteAreaStart: CGFloat,
        rightMargin: CGFloat,
        topLineY: CGFloat,
        staffSpacing: CGFloat,
        dynamicMark: String?,
        drawBarNumbers: Bool,
        startingBarNumber: Int = 1,
        style: Style,
        in context: inout GraphicsContext
    ) {
        let halfStep = staffSpacing / 2.0
        let staffHeight = staffSpacing * 4.0
        let bottomLineY = topLineY + staffHeight
        let smuflSize = staffSpacing * 4.0

        guard !notes.isEmpty else {
            if style.showFinalBarline {
                drawFinalDoubleBarline(rightMargin: rightMargin, topLineY: topLineY, bottomLineY: bottomLineY, inkColor: style.inkColor, in: &context)
            }
            return
        }

        let resolvedAccidentals = StaveLayout.resolvedAccidentals(notes: notes, keySignature: keySignature)
        let accBarIndices = Set(notes.indices.filter { idx in
            idx > 0 && notes[idx].barlineBefore && idx < resolvedAccidentals.count && resolvedAccidentals[idx].contains { $0 != nil }
        })
        let hasClosingBarline = timeSignature != nil || notes.contains(where: \.barlineBefore)
        let internalBarCount = notes.dropFirst().filter(\.barlineBefore).count
        let brevePadCount = notes.dropLast().filter { $0.duration >= 7.5 }.count
        let barExtraGap = staffSpacing * (notes.count >= 10 ? 0.85 : 0.65)
        let accBarExtraGap = staffSpacing * 0.8
        let totalBarExtra = CGFloat(internalBarCount) * barExtraGap + CGFloat(accBarIndices.count) * accBarExtraGap + CGFloat(brevePadCount) * staffSpacing * 0.8
        let availableWidth = max(40, rightMargin - noteAreaStart - staffSpacing * ((hasClosingBarline || style.showFinalBarline) ? 1.5 : 1.0) - totalBarExtra)
        let stepX = availableWidth / CGFloat(max(1, notes.count))
        let noteheadWidth = staffSpacing * 1.18
        let beamGroups = StaveLayout.beamGroups(notes: notes, timeSignature: timeSignature)
        let barNumMap = drawBarNumbers ? StaveLayout.barNumbers(notes: notes, startingAt: startingBarNumber) : [:]
        var noteToBeamGroup: [Int: Range<Int>] = [:]
        for group in beamGroups {
            for noteIdx in group { noteToBeamGroup[noteIdx] = group }
        }
        var stemTipsByGroup: [Range<Int>: [(x: CGFloat, y: CGFloat, stemDown: Bool, noteIdx: Int)]] = [:]
        let stemLength = staffSpacing * (internalBarCount >= 2 ? 2.85 : 3.15)
        let stemOffsetX = noteheadWidth * 0.46

        var groupStemDown: [Range<Int>: Bool] = [:]
        for group in beamGroups {
            let positions = group.compactMap { notes[$0].pitches.first.map { clef.staffPosition(for: $0) } }
            let farthest = positions.max { abs($0 - 4) < abs($1 - 4) } ?? 4
            groupStemDown[group] = farthest >= 4
        }

        var cumulativeExtra: CGFloat = 0
        let noteXs: [CGFloat] = notes.indices.map { idx in
            if idx > 0 && notes[idx].barlineBefore {
                cumulativeExtra += barExtraGap
            }
            if accBarIndices.contains(idx) {
                cumulativeExtra += accBarExtraGap
            }
            if idx > 0 && notes[idx - 1].duration >= 7.5 {
                cumulativeExtra += staffSpacing * 0.8
            }
            let baseX = noteAreaStart + stepX * (CGFloat(idx) + 0.45) + cumulativeExtra
            let hasAcc = idx < resolvedAccidentals.count && resolvedAccidentals[idx].contains { $0 != nil }
            return baseX + (hasAcc && idx > 0 ? staffSpacing * 0.16 : 0)
        }

        for (idx, note) in notes.enumerated() {
            let noteX = noteXs[idx]
            let resolvedDynamic = note.dynamicMark ?? (idx == 0 ? dynamicMark : nil)
            if let dyn = resolvedDynamic, !dyn.isEmpty {
                context.draw(
                    Text(dyn).font(.system(size: max(10.5, staffSpacing * 1.16), weight: .bold, design: .serif)).italic().foregroundStyle(style.inkColor),
                    at: CGPoint(x: noteX, y: bottomLineY + staffSpacing * 1.75),
                    anchor: .center
                )
            }

            if note.barlineBefore && idx > 0 {
                let barExtraOffset = accBarIndices.contains(idx) ? accBarExtraGap : 0
                let barX = (noteXs[idx - 1] + (noteX - barExtraOffset)) / 2.0
                var bar = Path()
                bar.move(to: CGPoint(x: barX, y: topLineY))
                bar.addLine(to: CGPoint(x: barX, y: bottomLineY))
                context.stroke(bar, with: .color(style.inkColor.opacity(0.85)), lineWidth: 1.25)
                if let barNo = barNumMap[idx] {
                    context.draw(
                        Text("\(barNo)").font(.system(size: max(8.5, staffSpacing * 0.78), weight: .medium, design: .serif)).italic().foregroundStyle(style.inkColor.opacity(0.62)),
                        at: CGPoint(x: barX + 3, y: topLineY - staffSpacing * 1.25),
                        anchor: .leading
                    )
                }
            } else if let barNo = barNumMap[idx], idx == 0 {
                context.draw(
                    Text("\(barNo)").font(.system(size: max(8.5, staffSpacing * 0.78), weight: .medium, design: .serif)).italic().foregroundStyle(style.inkColor.opacity(0.62)),
                    at: CGPoint(x: noteAreaStart - staffSpacing * 0.2, y: topLineY - staffSpacing * 1.25),
                    anchor: .leading
                )
            }

            if let label = note.annotation, !label.isEmpty {
                context.draw(
                    Text(label).font(.system(size: max(9.5, staffSpacing * 0.9), weight: .bold, design: .rounded)).foregroundStyle(style.accentColor),
                    at: CGPoint(x: noteX, y: topLineY - staffSpacing * 1.65),
                    anchor: .center
                )
            }

            if note.isRest {
                let restGlyph: String = if note.duration >= 3.5 {
                    SMuFLGlyph.restWhole
                } else if note.duration >= 1.75 {
                    SMuFLGlyph.restHalf
                } else if note.duration >= 0.9 {
                    SMuFLGlyph.restQuarter
                } else if note.duration > 0.35 {
                    SMuFLGlyph.restEighth
                } else if note.duration > 0.175 {
                    SMuFLGlyph.rest16th
                } else {
                    SMuFLGlyph.rest32nd
                }
                let restY = note.duration >= 3.5 ? topLineY + staffSpacing : topLineY + staffSpacing * 2
                context.draw(
                    Text(restGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.inkColor),
                    at: CGPoint(x: noteX, y: restY),
                    anchor: .center
                )
                drawAugmentationDots(duration: note.duration, x: noteX + noteheadWidth * 0.78, y: topLineY + staffSpacing * 1.5, smuflSize: smuflSize, spacing: staffSpacing, color: style.inkColor, in: &context)
                continue
            }

            let positions = note.pitches.map { clef.staffPosition(for: $0) }
            guard let minPos = positions.min(), let maxPos = positions.max() else { continue }

            let isBreve = note.duration >= 7.5
            let isWhole = !isBreve && note.duration >= 3.5
            let isHalf = !isBreve && note.duration >= 1.75 && note.duration < 3.5
            let beamGroup = noteToBeamGroup[idx]

            let noteheadGlyph: String = if isBreve {
                SMuFLGlyph.noteheadDoubleWhole
            } else if isWhole {
                SMuFLGlyph.noteheadWhole
            } else if isHalf {
                SMuFLGlyph.noteheadHalf
            } else {
                SMuFLGlyph.noteheadBlack
            }

            let stemDown = beamGroup.flatMap { groupStemDown[$0] } ?? (maxPos >= 4)
            let headOffsets = StaveLayout.noteheadHorizontalOffsets(positions: positions, stemDown: stemDown)
            let noteAccs = idx < resolvedAccidentals.count ? resolvedAccidentals[idx] : []
            let accColumns = StaveLayout.accidentalColumns(positions: positions, accidentals: noteAccs)

            drawLedgerLines(minPos: minPos, maxPos: maxPos, x: noteX, halfWidth: noteheadWidth * 0.85, bottomLineY: bottomLineY, halfStep: halfStep, color: style.inkColor, in: &context)

            if style.showDiagnosticHighlight && (note.isHighlighted || style.highlightNoteIndex == idx) {
                let topY = bottomLineY - CGFloat(maxPos) * halfStep
                let botY = bottomLineY - CGFloat(minPos) * halfStep
                let centerY = (topY + botY) / 2.0
                let ringH = max(staffSpacing * 2.4, (botY - topY) + staffSpacing * 1.9)
                let ringW = max(staffSpacing * 2.4, noteheadWidth * 2.2)
                let outer = Path(ellipseIn: CGRect(x: noteX - (ringW + 7) / 2, y: centerY - (ringH + 7) / 2, width: ringW + 7, height: ringH + 7))
                context.fill(outer, with: .color(style.highlightColor.opacity(0.11)))
                let ring = Path(ellipseIn: CGRect(x: noteX - ringW / 2, y: centerY - ringH / 2, width: ringW, height: ringH))
                context.fill(ring, with: .color(style.highlightColor.opacity(0.14)))
                context.stroke(ring, with: .color(style.highlightColor.opacity(0.88)), lineWidth: 1.7)
            }

            // Grace-note ornaments (acciaccatura / appoggiatura)
            if let orn = note.ornament, orn == .acciaccatura || orn == .appoggiatura {
                let gracePos = minPos + 1
                let graceX = noteX - noteheadWidth * 1.15
                let graceY = bottomLineY - CGFloat(gracePos) * halfStep
                let graceSize = smuflSize * 0.62
                context.draw(Text(SMuFLGlyph.noteheadBlack).font(BravuraFontLoader.font(size: graceSize)).foregroundStyle(style.inkColor), at: CGPoint(x: graceX, y: graceY), anchor: .center)
                let gStemX = graceX + noteheadWidth * 0.28
                let gStemEndY = graceY - staffSpacing * 1.9
                var gStem = Path()
                gStem.move(to: CGPoint(x: gStemX, y: graceY))
                gStem.addLine(to: CGPoint(x: gStemX, y: gStemEndY))
                context.stroke(gStem, with: .color(style.inkColor), lineWidth: 1.0)
                context.draw(Text(SMuFLGlyph.flag8thUp).font(BravuraFontLoader.font(size: graceSize)).foregroundStyle(style.inkColor), at: CGPoint(x: gStemX, y: gStemEndY), anchor: .leading)
                if orn == .acciaccatura {
                    var slash = Path()
                    slash.move(to: CGPoint(x: gStemX - staffSpacing * 0.42, y: gStemEndY + staffSpacing * 0.9))
                    slash.addLine(to: CGPoint(x: gStemX + staffSpacing * 0.62, y: gStemEndY + staffSpacing * 0.25))
                    context.stroke(slash, with: .color(style.inkColor), lineWidth: 1.15)
                }
            }

            let hasLeftShiftedHead = headOffsets.contains { $0 < 0 }
            let accidentalBaseX = noteX - noteheadWidth * (hasLeftShiftedHead ? 2.15 : 1.30)

            for pIdx in positions.indices {
                let pos = positions[pIdx]
                let y = bottomLineY - CGFloat(pos) * halfStep
                let headX = noteX + headOffsets[pIdx] * noteheadWidth

                if pIdx < noteAccs.count, let acc = noteAccs[pIdx] {
                    let col = pIdx < accColumns.count ? accColumns[pIdx] : 0
                    let accX = accidentalBaseX - CGFloat(col) * (staffSpacing * 1.02)
                    context.draw(
                        Text(SMuFLGlyph.glyph(for: acc)).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.inkColor),
                        at: CGPoint(x: accX, y: y),
                        anchor: .center
                    )
                }

                context.draw(
                    Text(noteheadGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.inkColor),
                    at: CGPoint(x: headX, y: y),
                    anchor: .center
                )

                let dotPos = (pos % 2 == 0) ? pos + 1 : pos
                let dotY = bottomLineY - CGFloat(dotPos) * halfStep
                drawAugmentationDots(duration: note.duration, x: headX + noteheadWidth * 0.9, y: dotY, smuflSize: smuflSize, spacing: staffSpacing, color: style.inkColor, in: &context)
            }

            // Ornaments above notehead (trill, turn, mordents)
            if let orn = note.ornament, let glyph = SMuFLGlyph.glyph(for: orn) {
                let ornY = min(topLineY - staffSpacing * 1.05, bottomLineY - CGFloat(maxPos) * halfStep - staffSpacing * 1.6)
                context.draw(
                    Text(glyph).font(BravuraFontLoader.font(size: smuflSize * 0.92)).foregroundStyle(style.inkColor),
                    at: CGPoint(x: noteX, y: ornY),
                    anchor: .center
                )
            }

            // Articulations above/below notehead
            if let art = note.articulation {
                let artY = art == .fermata
                    ? min(topLineY - staffSpacing * 1.15, bottomLineY - CGFloat(maxPos) * halfStep - staffSpacing * 1.4)
                    : (stemDown ? bottomLineY - CGFloat(maxPos) * halfStep - staffSpacing * 0.95 : bottomLineY - CGFloat(minPos) * halfStep + staffSpacing * 0.95)
                context.draw(
                    Text(SMuFLGlyph.glyph(for: art)).font(BravuraFontLoader.font(size: smuflSize * 0.88)).foregroundStyle(style.inkColor),
                    at: CGPoint(x: noteX, y: artY),
                    anchor: .center
                )
            }

            // Ties to next note
            if note.tiedToNext, idx + 1 < notes.count, !notes[idx + 1].isRest, let nextPos = notes[idx + 1].pitches.first.map({ clef.staffPosition(for: $0) }) {
                let y1 = bottomLineY - CGFloat(minPos) * halfStep + (stemDown ? -staffSpacing * 0.55 : staffSpacing * 0.55)
                let y2 = bottomLineY - CGFloat(nextPos) * halfStep + (stemDown ? -staffSpacing * 0.55 : staffSpacing * 0.55)
                let ctrlY = (y1 + y2) / 2.0 + (stemDown ? -staffSpacing * 1.05 : staffSpacing * 1.05)
                var tie = Path()
                tie.move(to: CGPoint(x: noteX + noteheadWidth * 0.35, y: y1))
                tie.addQuadCurve(to: CGPoint(x: noteXs[idx + 1] - noteheadWidth * 0.35, y: y2), control: CGPoint(x: (noteX + noteXs[idx + 1]) / 2.0, y: ctrlY))
                context.stroke(tie, with: .color(style.inkColor), lineWidth: 1.25)
            }

            // Stems and flags
            if !isWhole && !isBreve {
                let topY = bottomLineY - CGFloat(maxPos) * halfStep
                let bottomY = bottomLineY - CGFloat(minPos) * halfStep
                if let beamGroup {
                    let stemX = stemDown ? noteX - stemOffsetX : noteX + stemOffsetX
                    let baseY = stemDown ? bottomY + stemLength : topY - stemLength
                    stemTipsByGroup[beamGroup, default: []].append((x: stemX, y: baseY, stemDown: stemDown, noteIdx: idx))
                } else {
                    let stemX = stemDown ? noteX - stemOffsetX : noteX + stemOffsetX
                    let endY = stemDown ? bottomY + stemLength : topY - stemLength
                    var stem = Path()
                    stem.move(to: CGPoint(x: stemX, y: stemDown ? topY : bottomY))
                    stem.addLine(to: CGPoint(x: stemX, y: endY))
                    context.stroke(stem, with: .color(style.inkColor), lineWidth: 1.25)
                    let beams = StaveLayout.beamCount(forDuration: note.duration)
                    if beams > 0 {
                        let flagGlyph: String = switch (beams, stemDown) {
                        case (3, true): SMuFLGlyph.flag32ndDown
                        case (3, false): SMuFLGlyph.flag32ndUp
                        case (2, true): SMuFLGlyph.flag16thDown
                        case (2, false): SMuFLGlyph.flag16thUp
                        case (_, true): SMuFLGlyph.flag8thDown
                        default: SMuFLGlyph.flag8thUp
                        }
                        context.draw(
                            Text(flagGlyph).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.inkColor),
                            at: CGPoint(x: stemX, y: endY),
                            anchor: .leading
                        )
                    }
                }
            }
        }

        // Primary + secondary beams
        for group in beamGroups {
            guard let tips = stemTipsByGroup[group], tips.count >= 2 else { continue }
            let stemDown = groupStemDown[group] ?? false
            let beamThickness = max(3.2, staffSpacing * 0.36)
            let beamGap = beamThickness + max(2.0, staffSpacing * 0.18)
            let beamY: CGFloat = stemDown
                ? (tips.map(\.y).max() ?? bottomLineY)
                : (tips.map(\.y).min() ?? topLineY)
            let dir: CGFloat = stemDown ? -1 : 1

            for tip in tips {
                let pos = clef.staffPosition(for: notes[tip.noteIdx].pitches[0])
                var stem = Path()
                stem.move(to: CGPoint(x: tip.x, y: bottomLineY - CGFloat(pos) * halfStep))
                stem.addLine(to: CGPoint(x: tip.x, y: beamY))
                context.stroke(stem, with: .color(style.inkColor), lineWidth: 1.25)
            }

            guard let first = tips.first, let last = tips.last else { continue }
            var primary = Path()
            primary.move(to: CGPoint(x: first.x - 0.6, y: beamY + dir * beamThickness / 2.0))
            primary.addLine(to: CGPoint(x: last.x + 0.6, y: beamY + dir * beamThickness / 2.0))
            context.stroke(primary, with: .color(style.inkColor), lineWidth: beamThickness)

            // Secondary (16th) & tertiary (32nd) beam segments
            for level in 2...3 {
                let y = beamY + dir * (beamThickness / 2.0 + CGFloat(level - 1) * beamGap)
                for k in 0..<(tips.count - 1) {
                    let b1 = StaveLayout.beamCount(forDuration: notes[tips[k].noteIdx].duration)
                    let b2 = StaveLayout.beamCount(forDuration: notes[tips[k + 1].noteIdx].duration)
                    if b1 >= level && b2 >= level {
                        var seg = Path()
                        seg.move(to: CGPoint(x: tips[k].x - 0.5, y: y))
                        seg.addLine(to: CGPoint(x: tips[k + 1].x + 0.5, y: y))
                        context.stroke(seg, with: .color(style.inkColor), lineWidth: beamThickness * 0.85)
                    }
                }
            }
        }

        // Tuplet brackets & numerals
        for (range, number) in StaveLayout.tupletRuns(notes: notes) {
            guard range.lowerBound < noteXs.count, range.upperBound - 1 < noteXs.count else { continue }
            let startX = noteXs[range.lowerBound] - noteheadWidth * 0.35
            let endX = noteXs[range.upperBound - 1] + noteheadWidth * 0.35
            let positions = range.compactMap { notes[$0].pitches.first.map { clef.staffPosition(for: $0) } }
            let highestY = bottomLineY - CGFloat(positions.max() ?? 8) * halfStep
            let bracketY = min(topLineY - staffSpacing * 1.6, highestY - staffSpacing * 3.1)
            let midX = (startX + endX) / 2.0
            let gapHalf: CGFloat = staffSpacing * 0.72

            var leftBracket = Path()
            leftBracket.move(to: CGPoint(x: startX, y: bracketY + staffSpacing * 0.55))
            leftBracket.addLine(to: CGPoint(x: startX, y: bracketY))
            leftBracket.addLine(to: CGPoint(x: midX - gapHalf, y: bracketY))
            context.stroke(leftBracket, with: .color(style.inkColor.opacity(0.88)), lineWidth: 1.0)

            var rightBracket = Path()
            rightBracket.move(to: CGPoint(x: midX + gapHalf, y: bracketY))
            rightBracket.addLine(to: CGPoint(x: endX, y: bracketY))
            rightBracket.addLine(to: CGPoint(x: endX, y: bracketY + staffSpacing * 0.55))
            context.stroke(rightBracket, with: .color(style.inkColor.opacity(0.88)), lineWidth: 1.0)

            context.draw(
                Text("\(number)").font(.system(size: max(10, staffSpacing * 0.95), weight: .bold, design: .serif)).italic().foregroundStyle(style.inkColor),
                at: CGPoint(x: midX, y: bracketY),
                anchor: .center
            )
        }

        if style.showFinalBarline {
            drawFinalDoubleBarline(rightMargin: rightMargin, topLineY: topLineY, bottomLineY: bottomLineY, inkColor: style.inkColor, in: &context)
        } else if hasClosingBarline {
            var barline = Path()
            barline.move(to: CGPoint(x: rightMargin, y: topLineY))
            barline.addLine(to: CGPoint(x: rightMargin, y: bottomLineY))
            context.stroke(barline, with: .color(style.inkColor.opacity(0.9)), lineWidth: 1.35)
        }

        if let previewPitch = style.previewPitch {
            let pPos = clef.staffPosition(for: previewPitch)
            let py = bottomLineY - CGFloat(pPos) * halfStep
            let px = min(rightMargin - staffSpacing * 2.0, noteAreaStart + availableWidth * 0.72)
            drawLedgerLines(minPos: pPos, maxPos: pPos, x: px, halfWidth: noteheadWidth * 0.85, bottomLineY: bottomLineY, halfStep: halfStep, color: style.accentColor.opacity(0.7), in: &context)
            if previewPitch.accidental != .natural {
                context.draw(
                    Text(SMuFLGlyph.glyph(for: previewPitch.accidental)).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.accentColor.opacity(0.85)),
                    at: CGPoint(x: px - noteheadWidth * 1.25, y: py),
                    anchor: .center
                )
            }
            context.draw(
                Text(SMuFLGlyph.noteheadWhole).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(style.accentColor.opacity(0.85)),
                at: CGPoint(x: px, y: py),
                anchor: .center
            )
        }
    }

    private static func drawAugmentationDots(
        duration: Double,
        x: CGFloat,
        y: CGFloat,
        smuflSize: CGFloat,
        spacing: CGFloat,
        color: Color,
        in context: inout GraphicsContext
    ) {
        let isDoubleDotted = abs(duration - 3.5) < 0.05 || abs(duration - 1.75) < 0.05 || abs(duration - 0.875) < 0.05
        let isSingleDotted = !isDoubleDotted && (abs(duration - 3.0) < 0.05 || abs(duration - 1.5) < 0.05 || abs(duration - 0.75) < 0.05 || abs(duration - 0.375) < 0.05)
        guard isDoubleDotted || isSingleDotted else { return }
        context.draw(Text(SMuFLGlyph.augDot).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(color), at: CGPoint(x: x, y: y), anchor: .center)
        if isDoubleDotted {
            context.draw(Text(SMuFLGlyph.augDot).font(BravuraFontLoader.font(size: smuflSize)).foregroundStyle(color), at: CGPoint(x: x + spacing * 0.52, y: y), anchor: .center)
        }
    }

    private static func drawLedgerLines(
        minPos: Int,
        maxPos: Int,
        x: CGFloat,
        halfWidth: CGFloat,
        bottomLineY: CGFloat,
        halfStep: CGFloat,
        color: Color,
        in context: inout GraphicsContext
    ) {
        if minPos <= -2 {
            for p in stride(from: -2, through: minPos, by: -2) {
                let ly = bottomLineY - CGFloat(p) * halfStep
                var lPath = Path()
                lPath.move(to: CGPoint(x: x - halfWidth, y: ly))
                lPath.addLine(to: CGPoint(x: x + halfWidth, y: ly))
                context.stroke(lPath, with: .color(color), lineWidth: 1.1)
            }
        }
        if maxPos >= 10 {
            for p in stride(from: 10, through: maxPos, by: 2) {
                let ly = bottomLineY - CGFloat(p) * halfStep
                var lPath = Path()
                lPath.move(to: CGPoint(x: x - halfWidth, y: ly))
                lPath.addLine(to: CGPoint(x: x + halfWidth, y: ly))
                context.stroke(lPath, with: .color(color), lineWidth: 1.1)
            }
        }
    }

    private static func drawFinalDoubleBarline(
        rightMargin: CGFloat,
        topLineY: CGFloat,
        bottomLineY: CGFloat,
        inkColor: Color,
        in context: inout GraphicsContext
    ) {
        var thin = Path()
        thin.move(to: CGPoint(x: rightMargin - 4.5, y: topLineY))
        thin.addLine(to: CGPoint(x: rightMargin - 4.5, y: bottomLineY))
        context.stroke(thin, with: .color(inkColor.opacity(0.9)), lineWidth: 1.2)

        var thick = Path()
        thick.move(to: CGPoint(x: rightMargin, y: topLineY))
        thick.addLine(to: CGPoint(x: rightMargin, y: bottomLineY))
        context.stroke(thick, with: .color(inkColor.opacity(0.95)), lineWidth: 3.2)
    }
}
