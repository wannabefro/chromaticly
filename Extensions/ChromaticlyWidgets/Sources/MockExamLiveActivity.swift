import ActivityKit
import SwiftUI
import WidgetKit

public struct MockExamLiveActivity: Widget {
    private static let cobalt = Color(red: 0.118, green: 0.310, blue: 0.839)
    private static let alabaster = Color(red: 0.969, green: 0.965, blue: 0.953)
    private static let inkPrimary = Color(red: 0.098, green: 0.106, blue: 0.122)
    private static let inkSecondary = Color(red: 0.396, green: 0.412, blue: 0.447)

    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: MockExamActivityAttributes.self) { context in
            let state = context.state
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.attributes.paperTitle)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Self.inkPrimary)
                        Text(state.sectionTitle)
                            .font(.caption)
                            .foregroundStyle(Self.inkSecondary)
                    }
                    Spacer()
                    Text(timerInterval: Date.now...max(Date.now, state.endsAt), countsDown: true)
                        .font(.title3.monospacedDigit().weight(.bold))
                        .foregroundStyle(Self.cobalt)
                        .multilineTextAlignment(.trailing)
                }

                HStack(spacing: 4) {
                    ForEach(1...max(1, state.totalSections), id: \.self) { idx in
                        Capsule()
                            .fill(idx <= state.sectionIndex ? Self.cobalt : Self.cobalt.opacity(0.18))
                            .frame(height: 5)
                    }
                }

                HStack {
                    Text("\(state.answeredCount) / \(state.totalQuestions) answered")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(Self.inkSecondary)
                    Spacer()
                    Text("Section \(state.sectionIndex) of \(state.totalSections)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(Self.inkSecondary)
                }
            }
            .padding(14)
            .activityBackgroundTint(Self.alabaster)
            .activitySystemActionForegroundColor(Self.cobalt)
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.attributes.paperTitle)
                            .font(.caption.weight(.bold))
                            .lineLimit(1)
                        Text(state.sectionTitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: Date.now...max(Date.now, state.endsAt), countsDown: true)
                        .font(.headline.monospacedDigit().weight(.bold))
                        .foregroundStyle(Self.cobalt)
                        .multilineTextAlignment(.trailing)
                        .frame(maxWidth: 72, alignment: .trailing)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        HStack(spacing: 4) {
                            ForEach(1...max(1, state.totalSections), id: \.self) { idx in
                                Capsule()
                                    .fill(idx <= state.sectionIndex ? Self.cobalt : Self.cobalt.opacity(0.24))
                                    .frame(height: 4)
                            }
                        }
                        Text("\(state.answeredCount) / \(state.totalQuestions) answered")
                            .font(.caption2.monospacedDigit().weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                HStack(spacing: 4) {
                    Image(systemName: "music.note")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Self.cobalt)
                    Text("\(state.answeredCount)/\(state.totalQuestions)")
                        .font(.caption2.monospacedDigit().weight(.semibold))
                }
            } compactTrailing: {
                Text(timerInterval: Date.now...max(Date.now, state.endsAt), countsDown: true)
                    .font(.caption2.monospacedDigit().weight(.bold))
                    .foregroundStyle(Self.cobalt)
                    .frame(maxWidth: 52, alignment: .trailing)
            } minimal: {
                Image(systemName: "music.note")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Self.cobalt)
            }
        }
    }
}
