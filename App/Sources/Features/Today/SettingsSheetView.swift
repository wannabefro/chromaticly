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
    @State private var isRestoring = false
    @State private var restoreFeedback: String?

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
                    Toggle(
                        "Set an exam date",
                        isOn: Binding(
                            get: { appState.examDate != nil },
                            set: { enabled in
                                if enabled {
                                    appState.examDate = Calendar.current.date(byAdding: .day, value: 42, to: Date())
                                } else {
                                    appState.examDate = nil
                                }
                            }
                        )
                    )
                    if appState.examDate != nil {
                        DatePicker(
                            "Exam date",
                            selection: Binding(
                                get: { appState.examDate ?? Calendar.current.date(byAdding: .day, value: 42, to: Date())! },
                                set: { appState.examDate = $0 }
                            ),
                            in: Date()...,
                            displayedComponents: .date
                        )
                    } else {
                        Text("Self-paced — no exam countdown active.")
                            .font(.caption)
                            .foregroundStyle(ChromaticlyColor.inkSecondary)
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

                Section {
                    Picker("Notation terms", selection: $state.terminology) {
                        Text("UK (crotchet, bar)").tag(TerminologyStandard.uk)
                        Text("US (quarter, measure)").tag(TerminologyStandard.us)
                    }
                    Toggle("Read before hearing", isOn: $state.audiationLockEnabled)
                } header: {
                    Text("Study")
                } footer: {
                    Text("Hides stave audio until after you answer so you practise hearing music in your head first.")
                }

                Section {
                    if appState.isGrade5Unlocked {
                        HStack {
                            Text("Grades 1–5 Pass active")
                                .foregroundStyle(ChromaticlyColor.inkPrimary)
                            Spacer()
                            Image(systemName: ChromaticlyIcon.unlockedSeal)
                                .foregroundStyle(ChromaticlyColor.sageMastery)
                        }
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                Text("Unlock Grades 1–5 Pass")
                                    .foregroundStyle(ChromaticlyColor.inkPrimary)
                                Spacer()
                                Image(systemName: ChromaticlyIcon.chevronRight)
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                            }
                        }
                        Button {
                            Task { await restorePurchases() }
                        } label: {
                            HStack {
                                Text("Restore purchases")
                                    .foregroundStyle(ChromaticlyColor.cobaltAccent)
                                Spacer()
                                if isRestoring {
                                    ProgressView()
                                        .controlSize(.small)
                                }
                            }
                        }
                        .disabled(isRestoring)
                    }
                } header: {
                    Text("Access")
                } footer: {
                    if let restoreFeedback {
                        Text(restoreFeedback)
                    }
                }

                Section("About") {
                    Text("Aligned to ABRSM Music Theory Grades 1–5. Independent app, not affiliated with or endorsed by ABRSM.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Text("Zero ads and zero cross-app tracking. Study progress stays on your device and private iCloud; anonymous crash reports help us fix issues.")
                        .font(.caption)
                        .foregroundStyle(ChromaticlyColor.inkSecondary)
                    Link("Privacy Policy", destination: RevenueCatConfig.privacyPolicyURL)
                    Link("Terms", destination: RevenueCatConfig.termsURL)
                    Link("Support", destination: RevenueCatConfig.supportURL)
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

    private func restorePurchases() async {
        isRestoring = true
        restoreFeedback = nil
        defer { isRestoring = false }
        switch await RevenueCatService.restore() {
        case .unlocked:
            appState.applyVerifiedEntitlement(true)
            restoreFeedback = "Grades 1–5 Pass restored."
        case .noActiveEntitlement:
            restoreFeedback = "No active Grades 1–5 Pass found on this Apple Account."
        case .notConfigured:
            restoreFeedback = "In-app purchases aren't available right now. Please try again later."
        case .failed(let message):
            restoreFeedback = message
        case .cancelled, .pendingApproval:
            break
        }
    }
}
