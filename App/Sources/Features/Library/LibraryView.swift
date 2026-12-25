import MusicTheoryCore
import SwiftUI

public struct LibraryView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    @State private var showPaywall = false

    private let terms: [(String, String, String)] = [
        ("morendo", "dying", "Italian"),
        ("smorzando", "muffling, damping the tone", "Italian"),
        ("rinforzando", "reinforcing, with more emphasis", "Italian"),
        ("attacca", "go straight on to the next section", "Italian"),
        ("langsam", "slow", "German"),
        ("lebhaft", "lively", "German"),
        ("mässig", "at a moderate speed", "German"),
        ("schnell", "fast", "German"),
        ("ruhig", "peaceful", "German"),
        ("a niente", "to nothing", "Italian"),
    ]

    public init() {}

    public var body: some View {
        @Bindable var state = appState
        NavigationStack {
            List {
                Section("Study preferences") {
                    Picker("Terminology", selection: $state.terminology) {
                        Text("UK (crotchet, minim, bar)").tag(TerminologyStandard.uk)
                        Text("US (quarter, half, measure)").tag(TerminologyStandard.us)
                    }
                    Toggle("Audiation Lock (hear after answering)", isOn: $state.audiationLockEnabled)
                    DatePicker(
                        "Target Exam Date",
                        selection: Binding(
                            get: { appState.examDate ?? Calendar.current.date(byAdding: .day, value: 18, to: Date())! },
                            set: { appState.examDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }

                Section("Grade 5 Pass") {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Text(appState.isGrade5Unlocked ? "Grade 5 Pass active" : "Unlock full Grade 5 Pass")
                            Spacer()
                            Image(systemName: appState.isGrade5Unlocked ? "checkmark.seal.fill" : "chevron.right")
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                    }
                }

                Section("Grade 5 Terms & Signs") {
                    ForEach(filteredTerms, id: \.0) { term, meaning, lang in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(term)
                                    .font(.headline)
                                Spacer()
                                Text(lang)
                                    .font(.caption)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                            Text(meaning)
                                .font(.subheadline)
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                        }
                    }
                }

                Section("About & Compliance") {
                    Text("Chromaticly is aligned to the ABRSM Grade 5 Music Theory syllabus. Chromaticly is an independent app and is not affiliated with, endorsed by, or sponsored by the Associated Board of the Royal Schools of Music.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Text("Zero ads. Zero cross-app tracking. All study progress stays on your device.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }
            .searchable(text: $searchText, prompt: "Search Italian, French, German terms")
            .navigationTitle("Library")
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var filteredTerms: [(String, String, String)] {
        guard !searchText.isEmpty else { return terms }
        let q = searchText.lowercased()
        return terms.filter { $0.0.lowercased().contains(q) || $0.1.lowercased().contains(q) }
    }
}
