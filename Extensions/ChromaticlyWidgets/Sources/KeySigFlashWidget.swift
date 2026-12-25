import AppIntents
import MusicTheoryCore
import NotationKit
import SwiftUI
import WidgetKit

public struct KeySigFlashEntry: TimelineEntry {
    public let date: Date
    public let keySignature: KeySignature
    public let options: [String]
}

public struct KeySigFlashProvider: TimelineProvider {
    public func placeholder(in context: Context) -> KeySigFlashEntry {
        makeEntry(for: Date())
    }

    public func getSnapshot(in context: Context, completion: @escaping (KeySigFlashEntry) -> Void) {
        completion(makeEntry(for: Date()))
    }

    public func getTimeline(in context: Context, completion: @escaping (Timeline<KeySigFlashEntry>) -> Void) {
        let now = Date()
        let entry = makeEntry(for: now)
        let next = Calendar.current.date(byAdding: .hour, value: 4, to: now) ?? now.addingTimeInterval(14400)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func makeEntry(for date: Date) -> KeySigFlashEntry {
        let key = KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 3)
        return KeySigFlashEntry(
            date: date,
            keySignature: key,
            options: ["A major", "F♯ minor", "C♯ minor"]
        )
    }
}

public struct AnswerWidgetKeyIntent: AppIntent {
    public static let title: LocalizedStringResource = "Answer Key Signature"
    @Parameter(title: "Choice")
    public var choice: String

    public init() { self.choice = "" }
    public init(choice: String) { self.choice = choice }

    public func perform() async throws -> some IntentResult {
        .result()
    }
}

public struct KeySigFlashWidget: Widget {
    public let kind = "KeySigFlashWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: KeySigFlashProvider()) { entry in
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    StaveView(score: StaveScore(clef: .treble, keySignature: entry.keySignature, notes: []))
                        .frame(height: 82)
                    Text("Which minor key?")
                        .font(.caption.weight(.semibold))
                }
                VStack(spacing: 6) {
                    ForEach(entry.options, id: \.self) { opt in
                        Button(intent: AnswerWidgetKeyIntent(choice: opt)) {
                            Text(opt)
                                .font(.caption.weight(.medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 5)
                                .background(Color.blue.opacity(0.08), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(width: 108)
            }
            .containerBackground(.white, for: .widget)
        }
        .configurationDisplayName("Key Signature Flash")
        .description("Quick Grade 5 key signature practice right from your Home Screen.")
        .supportedFamilies([.systemMedium])
    }
}

@main
struct ChromaticlyWidgetsBundle: WidgetBundle {
    var body: some Widget {
        KeySigFlashWidget()
    }
}
