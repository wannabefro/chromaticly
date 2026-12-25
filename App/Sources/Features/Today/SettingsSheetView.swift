import MusicTheoryCore
import SwiftUI

/// Clean Settings modal presented from the top-right gear button on Today.
public struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppState.self) private var appState
    @State private var showPaywall = false

    public init() {}

    public var body: some View {
        @Bindable var state = appState
        NavigationStack {
            List {
                Section("Exam") {
                    Picker("Grade", selection: $state.targetGrade) {
                        ForEach(ExamGrade.allCases) { grade in
                            Text(grade.title).tag(grade)
                        }
                    }
                    DatePicker(
                        "Exam date",
                        selection: Binding(
                            get: { appState.examDate ?? Calendar.current.date(byAdding: .day, value: 28, to: Date())! },
                            set: { appState.examDate = $0 }
                        ),
                        displayedComponents: .date
                    )
                    if appState.examDate != nil {
                        Button("Clear exam date", role: .destructive) {
                            appState.examDate = nil
                        }
                    }
                }

                Section("Study") {
                    Picker("Terms", selection: $state.terminology) {
                        Text("UK (crotchet, bar)").tag(TerminologyStandard.uk)
                        Text("US (quarter, measure)").tag(TerminologyStandard.us)
                    }
                    Toggle("Ear training mode", isOn: $state.audiationLockEnabled)
                }

                Section("Access") {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Text(appState.isGrade5Unlocked ? "Grades 1–5 Pass active" : "Unlock Grades 1–5 Pass")
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            Spacer()
                            Image(systemName: appState.isGrade5Unlocked ? "checkmark.seal.fill" : "chevron.right")
                                .foregroundStyle(ChromaticlyColor.cobaltAccent)
                        }
                    }
                }

                Section("About") {
                    Text("Aligned to ABRSM Music Theory Grades 1–5. Independent app, not affiliated with or endorsed by ABRSM.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Text("Zero ads. Zero tracking. Progress stays on your device.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(ChromaticlyColor.alabasterCanvas)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showPaywall) {
                Grade5PaywallView()
                    .presentationDetents([.large])
                    .presentationSizing(.page)
                    .presentationDragIndicator(.visible)
            }
        }
    }
}
