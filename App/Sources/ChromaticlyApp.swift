import AppIntents
import MusicTheoryCore
import SwiftUI

public struct StartDailyTheorySprintIntent: AppIntent {
    public static let title: LocalizedStringResource = "Start Daily Theory Sprint"
    public static let description = IntentDescription("Opens Chromaticly directly into your smart review.")
    public static let openAppWhenRun: Bool = true

    public init() {}

    public func perform() async throws -> some IntentResult {
        .result()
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
    @State private var appState = AppState()

    init() {
        RevenueCatConfig.configureIfAvailable()
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.hasCompletedOnboarding {
                    MainTabShell()
                } else {
                    OnboardingView()
                }
            }
            .environment(appState)
            .tint(ChromaticlyColor.cobaltAccent)
        }
    }
}

public struct MainTabShell: View {
    public init() {}

    public var body: some View {
        TabView {
            Tab("Today", systemImage: "calendar") {
                TodayView()
            }
            Tab("Practice", systemImage: "book") {
                PracticeView()
            }
            Tab("Mocks", systemImage: "list.clipboard") {
                MocksView()
            }
            Tab("Library", systemImage: "books.vertical") {
                LibraryView()
            }
        }
    }
}
