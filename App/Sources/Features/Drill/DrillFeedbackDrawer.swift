import AudioKitEngine
import CoachingEngine
import MusicTheoryCore
import NotationKit
import StudyEngine
import SwiftUI

/// Compact unspoiled Socratic retry banner shown on 1st miss or pre-answer Hint.
struct SocraticRetryBanner: View {
    let prompt: String
    let canReveal: Bool
    var canRephrase: Bool = false
    var isRephrasing: Bool = false
    var onRephrase: (() -> Void)? = nil
    let onReveal: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: ChromaticlyIcon.hintActive)
                    .font(.caption.bold())
                    .foregroundStyle(ChromaticlyColor.amberAttention)
                Text("Take a closer look")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                if canRephrase, let onRephrase {
                    Button(action: onRephrase) {
                        if isRephrasing {
                            ProgressView()
                                .controlSize(.small)
                                .frame(minWidth: 44, minHeight: 44)
                        } else {
                            Text("Rephrase")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                                .frame(minWidth: 44, minHeight: 44)
                                .contentShape(Rectangle())
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isRephrasing)
                }
                if canReveal {
                    Button(action: onReveal) {
                        Text("Reveal")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(prompt)
                .font(.subheadline)
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ChromaticlyColor.amberAttention.opacity(0.11), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .strokeBorder(ChromaticlyColor.amberAttention.opacity(0.32), lineWidth: 1)
        )
        .transition(.identity)
        .transaction { $0.animation = nil }
    }
}

/// Docked calm payoff drawer pinned cleanly to the bottom safe area — zero scroll jump.
struct DockedPayoffDrawer: View {
    let isSuccess: Bool
    let answerText: String
    let explanation: String?
    let stave: StaveScore?
    let buttonTitle: String
    let onContinue: () -> Void

    var body: some View {
        let tint = isSuccess ? ChromaticlyColor.sageMastery : ChromaticlyColor.cobaltAccent
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: isSuccess ? ChromaticlyIcon.masteryCheck : ChromaticlyIcon.hintActive)
                    .font(.title3)
                    .foregroundStyle(tint)
                FormattedChordText(
                    text: answerText,
                    baseFont: .headline,
                    accentPositionColor: tint
                )
                .foregroundStyle(ChromaticlyColor.inkPrimary)
                Spacer()
                if let stave, stave.hasPlayableAudio {
                    Button {
                        AudioTheoryPlayer.shared.play(score: stave)
                    } label: {
                        Label("Hear", systemImage: ChromaticlyIcon.audioPlay)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            .padding(.horizontal, 14)
                            .frame(minHeight: 44)
                            .chromaticlyGlassPill()
                    }
                    .buttonStyle(.plain)
                }
            }

            if let explanation, !explanation.isEmpty {
                FormattedChordText(
                    text: explanation,
                    baseFont: .subheadline,
                    chordScale: .subheadline,
                    accentPositionColor: tint
                )
                .foregroundStyle(ChromaticlyColor.inkSecondary)
                .fixedSize(horizontal: false, vertical: true)
            }

            Button(LocalizedStringKey(buttonTitle), action: onContinue)
                .buttonStyle(ChromaticlyPrimaryButtonStyle())
        }
        .padding(.horizontal, ChromaticlySpacing.screenPadding)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .background(
            isSuccess
                ? ChromaticlyColor.sageMastery.opacity(0.11)
                : ChromaticlyColor.alabasterMuted
        )
        .background(ChromaticlyColor.cardWhite)
        .overlay(alignment: .top) {
            Rectangle().fill(tint.opacity(0.25)).frame(height: 1)
        }
        .transition(.identity)
        .transaction { $0.animation = nil }
    }
}

/// Post-session progress payoff showing exact before -> after readiness lift and section gains.
struct DrillSessionSummaryView: View {
    let record: StudySessionRecord
    let missedCount: Int
    let onReviewMissed: (() -> Void)?
    let onDone: () -> Void

    var body: some View {
        let pct = record.totalCount > 0 ? Int((Double(record.correctCount) / Double(record.totalCount)) * 100) : 0
        let gainedSections = record.sectionDeltas.filter { $0.delta != 0 }

        ScrollView {
            VStack(spacing: 18) {
                ClefMedallion(glyph: SMuFLGlyph.gClef, size: 70)
                    .padding(.top, 18)

                VStack(spacing: 4) {
                    Text("Session complete")
                        .font(.system(.title2, design: .serif, weight: .bold))
                        .foregroundStyle(ChromaticlyColor.inkPrimary)
                    Text("\(record.correctCount) / \(record.totalCount) · \(pct)%")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }

                AlabasterCard(showStaffWatermark: true) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Estimated score")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                            Text("\(record.readinessBefore) → \(record.readinessAfter) / 75")
                                .font(.title.monospacedDigit().bold())
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                        }
                        Spacer()
                        if record.readinessDelta > 0 {
                            Text("+\(record.readinessDelta)")
                                .font(.subheadline.monospacedDigit().bold())
                                .foregroundStyle(ChromaticlyColor.sageMastery)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(ChromaticlyColor.sageMastery.opacity(0.14), in: Capsule())
                        }
                    }
                }

                if !gainedSections.isEmpty {
                    AlabasterCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Section gains")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ChromaticlyColor.inkPrimary)

                            ForEach(gainedSections) { item in
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text(item.section.title)
                                            .font(.caption.weight(.medium))
                                            .foregroundStyle(ChromaticlyColor.inkPrimary)
                                        Spacer()
                                        Text("\(item.beforeMarks) → \(item.afterMarks)/\(item.maxMarks)")
                                            .font(.caption.monospacedDigit().weight(.semibold))
                                            .foregroundStyle(ChromaticlyColor.inkSecondary)
                                        if item.delta > 0 {
                                            Text("+\(item.delta)")
                                                .font(.caption2.monospacedDigit().bold())
                                                .foregroundStyle(ChromaticlyColor.sageMastery)
                                        }
                                    }
                                    GeometryReader { geo in
                                        let beforeFrac = CGFloat(item.beforeMarks) / CGFloat(max(1, item.maxMarks))
                                        let afterFrac = CGFloat(item.afterMarks) / CGFloat(max(1, item.maxMarks))
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(ChromaticlyColor.hairline)
                                            if afterFrac > beforeFrac {
                                                Capsule()
                                                    .fill(ChromaticlyColor.sageMastery)
                                                    .frame(width: geo.size.width * afterFrac)
                                            }
                                            Capsule()
                                                .fill(ChromaticlyColor.cobaltAccent)
                                                .frame(width: geo.size.width * min(beforeFrac, afterFrac))
                                        }
                                    }
                                    .frame(height: 6)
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
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 10) {
                Button("Done", action: onDone)
                    .buttonStyle(ChromaticlyPrimaryButtonStyle())

                if let onReviewMissed, missedCount > 0 {
                    Button("Review \(missedCount) missed", action: onReviewMissed)
                        .buttonStyle(ChromaticlySecondaryButtonStyle())
                }
            }
            .padding(.horizontal, ChromaticlySpacing.screenPadding)
            .padding(.vertical, 12)
            .background(ChromaticlyColor.alabasterCanvas)
        }
    }
}
