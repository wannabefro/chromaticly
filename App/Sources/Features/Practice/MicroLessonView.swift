import MusicTheoryCore
import SwiftUI

/// Real 2-step visual micro-lesson backed by `Grade5Lesson.teach`, leading into a focused drill.
public struct MicroLessonView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState

    let lesson: Grade5Lesson
    let startsDrillOnFinish: Bool

    @State private var step = 0
    @State private var launchDrill = false

    public init(lesson: Grade5Lesson, startsDrillOnFinish: Bool = true) {
        self.lesson = lesson
        self.startsDrillOnFinish = startsDrillOnFinish
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: ChromaticlySpacing.sectionGap) {
                    stepPills

                    if step == 0 {
                        AlabasterCard(showStaffWatermark: true) {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(lesson.teach.concept.title)
                                    .font(.system(.title3, design: .serif, weight: .bold))
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Text(lesson.teach.concept.body)
                                    .font(.body)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    } else {
                        AlabasterCard {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Exam tip", systemImage: ChromaticlyIcon.hintActive)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(ChromaticlyColor.amberAttention)
                                Text(lesson.teach.smartTip)
                                    .font(.body)
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                    .fixedSize(horizontal: false, vertical: true)

                                if let fact = lesson.teach.didYouKnow, !fact.isEmpty {
                                    Divider()
                                    Text(fact)
                                        .font(.subheadline)
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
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
                VStack(spacing: 8) {
                    if step == 0 {
                        Button("Next: Exam tip") {
                            withAnimation(.snappy) { step = 1 }
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else if startsDrillOnFinish {
                        Button("Try 4 questions") {
                            launchDrill = true
                        }
                        .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    } else {
                        Button("Got it") { dismiss() }
                            .buttonStyle(ChromaticlyPrimaryButtonStyle())
                    }
                }
                .padding(.horizontal, ChromaticlySpacing.screenPadding)
                .padding(.vertical, 12)
                .background(ChromaticlyColor.alabasterCanvas)
            }
            .navigationTitle(lesson.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
            .fullScreenCover(isPresented: $launchDrill, onDismiss: { dismiss() }) {
                ActiveDrillView(
                    title: lesson.title,
                    sections: Array(repeating: lesson.section, count: 4),
                    grade: appState.targetGrade,
                    seedOffset: UInt64(lesson.id.hashValue & 0xFFFF)
                )
            }
        }
    }

    private var stepPills: some View {
        let labels = ["1. Rule", "2. Tip"]
        return HStack(spacing: 8) {
            ForEach(0..<labels.count, id: \.self) { idx in
                let active = step == idx
                Button {
                    withAnimation(.snappy) { step = idx }
                } label: {
                    Text(labels[idx])
                        .font(.caption.weight(.bold))
                        .foregroundStyle(active ? .white : ChromaticlyColor.inkSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(active ? ChromaticlyColor.cobaltAccent : ChromaticlyColor.cardWhite, in: Capsule())
                        .overlay(Capsule().strokeBorder(ChromaticlyColor.hairline, lineWidth: active ? 0 : 1))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }
}
