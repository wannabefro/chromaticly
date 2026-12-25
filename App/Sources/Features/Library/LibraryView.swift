import MusicTheoryCore
import SwiftUI

public struct LibraryView: View {
    @Environment(AppState.self) private var appState
    @State private var searchText = ""
    @State private var showPaywall = false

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
                    Toggle("Ear training mode (hear after answering)", isOn: $state.audiationLockEnabled)
                    DatePicker(
                        "Target Exam Date",
                        selection: Binding(
                            get: { appState.examDate ?? Calendar.current.date(byAdding: .day, value: 18, to: Date())! },
                            set: { appState.examDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                }

                Section("Full Access") {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Text(appState.isGrade5Unlocked ? "Grades 1–5 Pass active" : "Unlock Grades 1–5 Pass")
                            Spacer()
                            Image(systemName: appState.isGrade5Unlocked ? "checkmark.seal.fill" : "chevron.right")
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                    }
                }

                Section("ABRSM Grades 1–5 Terms & Signs (\(filteredTerms.count))") {
                    ForEach(filteredTerms) { item in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(item.term)
                                    .font(.headline)
                                if let abbr = item.abbr, !abbr.isEmpty {
                                    Text("(\(abbr))")
                                        .font(.caption.italic())
                                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                                }
                                Spacer()
                                Text("G\(item.grade) · \(item.language)")
                                    .font(.caption)
                                    .foregroundStyle(ChromaticlyColor.inkSecondary)
                            }
                            Text(item.meaning)
                                .font(.subheadline)
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                        }
                    }
                }

                Section("About & Compliance") {
                    Text("Chromaticly is aligned to the ABRSM Music Theory Grades 1–5 syllabus. Chromaticly is an independent app and is not affiliated with, endorsed by, or sponsored by the Associated Board of the Royal Schools of Music.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Text("Zero ads. Zero cross-app tracking. All study progress stays on your device.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }
            .searchable(text: $searchText, prompt: "Search Italian, French, German terms")
            .scrollContentBackground(.hidden)
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationTitle("Library")
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var filteredTerms: [DeckTerm] {
        let all = CurriculumStore.shared.allTerms
        guard !searchText.isEmpty else { return all }
        let q = searchText.lowercased()
        return all.filter {
            $0.term.lowercased().contains(q)
                || $0.meaning.lowercased().contains(q)
                || $0.language.lowercased().contains(q)
        }
    }
}
