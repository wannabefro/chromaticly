import MusicTheoryCore
import SwiftUI
import UIKit
import UserNotifications

/// Clean Settings modal presented from the top-right gear button on Today.
public struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(AppState.self) private var appState
    @State private var showPaywall = false
    @State private var notificationStatus: UNAuthorizationStatus = .notDetermined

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

                Section {
                    Toggle(isOn: Binding(
                        get: { appState.remindersEnabled },
                        set: { enable in
                            if enable {
                                Task {
                                    let granted = await StudyNotificationManager.shared.requestAuthorization()
                                    notificationStatus = await StudyNotificationManager.shared.authorizationStatus()
                                    appState.remindersEnabled = granted
                                }
                            } else {
                                appState.remindersEnabled = false
                            }
                        }
                    )) {
                        Label(
                            "Study reminders",
                            systemImage: appState.remindersEnabled ? ChromaticlyIcon.remindersActive : ChromaticlyIcon.reminders
                        )
                    }

                    if appState.remindersEnabled {
                        DatePicker("Reminder time", selection: $state.reminderTime, displayedComponents: .hourAndMinute)
                        if appState.examDate != nil {
                            Toggle("Exam countdown milestones", isOn: $state.examMilestonesEnabled)
                        }
                    } else if notificationStatus == .denied {
                        HStack {
                            Text("Notifications are off in iOS Settings.")
                                .font(.caption)
                                .foregroundStyle(ChromaticlyColor.inkSecondary)
                            Spacer()
                            Button("Open Settings") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    openURL(url)
                                }
                            }
                            .font(.caption.weight(.semibold))
                        }
                    }
                } header: {
                    Text("Reminders")
                } footer: {
                    Text("Calm reminders only — skipped automatically on days you've already practised.")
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
                            Image(systemName: appState.isGrade5Unlocked ? ChromaticlyIcon.unlockedSeal : ChromaticlyIcon.chevronRight)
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
            .task {
                notificationStatus = await StudyNotificationManager.shared.authorizationStatus()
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
