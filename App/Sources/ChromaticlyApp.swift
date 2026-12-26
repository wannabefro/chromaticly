import AppIntents
import MusicTheoryCore
import SwiftUI

public struct StartDailyTheorySprintIntent: AppIntent {
    public static let title: LocalizedStringResource = "Start Smart Theory Review"
    public static let description = IntentDescription("Opens Chromaticly directly into your smart review.")
    public static let openAppWhenRun: Bool = true

    public init() {}

    public func perform() async throws -> some IntentResult {
        await MainActor.run {
            NotificationCenter.default.post(name: AppState.startSmartReviewNotification, object: nil)
        }
        return .result()
    }
}

public struct ChromaticlyShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartDailyTheorySprintIntent(),
            phrases: ["Start \(.applicationName) smart review"],
            shortTitle: "Smart Review",
            systemImageName: "music.note"
        )
    }
}

@main
struct ChromaticlyApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var appState = AppState()

    init() {
        CrashReportingService.configureIfAvailable()
        RevenueCatConfig.configureIfAvailable()
        StudyNotificationManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("--qa-review-demo") || ProcessInfo.processInfo.arguments.contains("--qa-iap-screenshot") {
                    ReviewDemoWalkthroughView()
                } else if ProcessInfo.processInfo.arguments.contains("--qa-store-shot") {
                    StoreScreenshotHarnessView()
                } else if ProcessInfo.processInfo.arguments.contains("--qa-engraving-showcase") {
                    EngravingQAShowcaseView()
                } else if appState.hasCompletedOnboarding {
                    MainTabShell()
                } else {
                    OnboardingView()
                }
                #else
                if appState.hasCompletedOnboarding {
                    MainTabShell()
                } else {
                    OnboardingView()
                }
                #endif
            }
            .environment(appState)
            .tint(ChromaticlyColor.cobaltAccent)
            .onAppear {
                StudyNotificationManager.shared.onRouteToTab = { tab in
                    appState.selectedTab = tab
                }
                appState.syncNotifications()
                appState.startEntitlementListener()
                Task { await appState.refreshEntitlement() }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    appState.syncNotifications()
                    Task { await appState.refreshEntitlement() }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: AppState.startSmartReviewNotification)) { _ in
                appState.selectedTab = .today
                appState.pendingStartSmartReview = true
            }
        }
    }
}

public struct MainTabShell: View {
    @Environment(AppState.self) private var appState

    public init() {}

    public var body: some View {
        @Bindable var state = appState
        TabView(selection: $state.selectedTab) {
            Tab("Today", systemImage: ChromaticlyIcon.tabToday, value: AppTab.today) {
                TodayView()
            }
            Tab("Learn", systemImage: ChromaticlyIcon.tabLearn, value: AppTab.learn) {
                PracticeView()
            }
            Tab("Mocks", systemImage: ChromaticlyIcon.tabMocks, value: AppTab.mocks) {
                MocksView()
            }
            Tab("Reference", systemImage: ChromaticlyIcon.tabReference, value: AppTab.reference) {
                LibraryView()
            }
        }
    }
}
