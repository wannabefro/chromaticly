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

    private static let keyBank: [(KeySignature, [String], String)] = [
        (KeySignature(tonic: .f, tonicAccidental: .sharp, mode: .minor, accidentalsCount: 3), ["A major", "F♯ minor", "C♯ minor"], "Which minor key?"),
        (KeySignature(tonic: .a, tonicAccidental: .flat, mode: .major, accidentalsCount: -4), ["A♭ major", "E♭ major", "D♭ major"], "Which major key?"),
        (KeySignature(tonic: .e, tonicAccidental: .natural, mode: .major, accidentalsCount: 4), ["E major", "A major", "B major"], "Which major key?"),
        (KeySignature(tonic: .c, tonicAccidental: .natural, mode: .minor, accidentalsCount: -3), ["C minor", "G minor", "F minor"], "Which minor key?"),
        (KeySignature(tonic: .b, tonicAccidental: .natural, mode: .major, accidentalsCount: 5), ["B major", "F♯ major", "E major"], "Which major key?"),
        (KeySignature(tonic: .d, tonicAccidental: .flat, mode: .major, accidentalsCount: -5), ["D♭ major", "A♭ major", "G♭ major"], "Which major key?"),
    ]

    private func makeEntry(for date: Date) -> KeySigFlashEntry {
        let hour = Calendar.current.component(.hour, from: date)
        let idx = (hour / 4) % Self.keyBank.count
        let item = Self.keyBank[idx]
        return KeySigFlashEntry(
            date: date,
            keySignature: item.0,
            options: item.1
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

    private static let cobalt = Color(red: 0.118, green: 0.310, blue: 0.839)
    private static let alabaster = Color(red: 0.969, green: 0.965, blue: 0.953)

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: KeySigFlashProvider()) { entry in
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    StaveView(
                        score: StaveScore(clef: .treble, keySignature: entry.keySignature, notes: []),
                        minHeight: 72,
                        forceLightInk: true
                    )
                    .frame(height: 76)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Text(entry.keySignature.mode == .minor ? "Which minor key?" : "Which major key?")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(red: 0.098, green: 0.106, blue: 0.122))
                }
                VStack(spacing: 6) {
                    ForEach(entry.options, id: \.self) { opt in
                        Button(intent: AnswerWidgetKeyIntent(choice: opt)) {
                            Text(opt)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Self.cobalt)
                                .frame(maxWidth: .infinity, minHeight: 28)
                                .background(Self.cobalt.opacity(0.10), in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(width: 108)
            }
            .containerBackground(Self.alabaster, for: .widget)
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
        MockExamLiveActivity()
    }
}
