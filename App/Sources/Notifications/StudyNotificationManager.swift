import Foundation
import MusicTheoryCore
import UserNotifications

public enum AppTab: String, Hashable, Sendable {
    case today
    case learn
    case mocks
    case reference
}

public struct PlannedNotification: Equatable, Sendable {
    public let id: String
    public let title: String
    public let body: String
    public let fireDate: Date
    public let destinationTab: AppTab

    public init(id: String, title: String, body: String, fireDate: Date, destinationTab: AppTab) {
        self.id = id
        self.title = title
        self.body = body
        self.fireDate = fireDate
        self.destinationTab = destinationTab
    }
}

/// Pure, deterministic local notification planner aligned with the UK ICO Children's Code
/// (calm reminders only — no punitive streak warnings, urgency, or loss aversion).
public enum NotificationPlanBuilder {
    public static func buildPlan(
        now: Date,
        calendar: Calendar = .current,
        remindersEnabled: Bool,
        examMilestonesEnabled: Bool,
        reminderHour: Int,
        reminderMinute: Int,
        targetGrade: ExamGrade,
        examDate: Date?,
        practicedToday: Bool,
        dueCount: Int,
        weakestSection: Grade5Section?
    ) -> [PlannedNotification] {
        guard remindersEnabled else { return [] }

        var planned: [PlannedNotification] = []
        let todayStart = calendar.startOfDay(for: now)

        for dayOffset in 0..<7 {
            if dayOffset == 0 && practicedToday { continue }
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: todayStart),
                  let fireDate = dateAtTime(on: day, hour: reminderHour, minute: reminderMinute, calendar: calendar),
                  fireDate > now else {
                continue
            }

            let body: String
            if dueCount > 0, let weakestSection {
                body = "\(dueCount) \(dueCount == 1 ? "concept" : "concepts") ready — starting with \(weakestSection.title)."
            } else if let weakestSection {
                body = "A short, calm session keeps \(weakestSection.title) fresh."
            } else {
                body = "A quiet 8-minute session builds steady exam confidence."
            }

            planned.append(
                PlannedNotification(
                    id: "chromaticly.daily.\(dayOffset)",
                    title: "Your 8-minute \(targetGrade.title) review",
                    body: body,
                    fireDate: fireDate,
                    destinationTab: .today
                )
            )
        }

        if examMilestonesEnabled, let examDate {
            let examDayStart = calendar.startOfDay(for: examDate)
            let milestones: [(daysBefore: Int, id: String, title: String, body: String, tab: AppTab)] = [
                (
                    28,
                    "chromaticly.exam.28d",
                    "4 weeks to \(targetGrade.title)",
                    "Your review pacing is stepping up to lock in every section.",
                    .today
                ),
                (
                    14,
                    "chromaticly.exam.14d",
                    "2 weeks to \(targetGrade.title)",
                    "Try a timed mock paper to check your pacing across all 7 sections.",
                    .mocks
                ),
                (
                    7,
                    "chromaticly.exam.7d",
                    "1 week to \(targetGrade.title)",
                    "Light daily refreshers keep key signatures, intervals, and terms sharp.",
                    .today
                ),
                (
                    1,
                    "chromaticly.exam.1d",
                    "\(targetGrade.title) tomorrow",
                    "You've done the preparation — a quiet 5-minute warm-up is plenty today.",
                    .today
                ),
            ]

            for milestone in milestones {
                guard let day = calendar.date(byAdding: .day, value: -milestone.daysBefore, to: examDayStart),
                      let fireDate = dateAtTime(on: day, hour: reminderHour, minute: reminderMinute, calendar: calendar),
                      fireDate > now else {
                    continue
                }
                planned.append(
                    PlannedNotification(
                        id: milestone.id,
                        title: milestone.title,
                        body: milestone.body,
                        fireDate: fireDate,
                        destinationTab: milestone.tab
                    )
                )
            }
        }

        return planned.sorted { $0.fireDate < $1.fireDate }
    }

    private static func dateAtTime(on day: Date, hour: Int, minute: Int, calendar: Calendar) -> Date? {
        calendar.date(bySettingHour: max(0, min(23, hour)), minute: max(0, min(59, minute)), second: 0, of: day)
    }
}

public final class StudyNotificationManager: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    public static let shared = StudyNotificationManager()

    @MainActor
    public var onRouteToTab: (@MainActor (AppTab) -> Void)?

    private static let idPrefix = "chromaticly."

    private override init() {
        super.init()
    }

    public func configure() {
        UNUserNotificationCenter.current().delegate = self
    }

    @MainActor
    public func authorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    @MainActor
    public func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    @MainActor
    public func syncSchedule(for state: AppState) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let ours = pending.map(\.identifier).filter { $0.hasPrefix(Self.idPrefix) }
        if !ours.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: ours)
        }

        guard state.remindersEnabled else { return }
        let status = await center.notificationSettings().authorizationStatus
        guard status == .authorized || status == .provisional else { return }

        let summary = state.readiness
        let weakest = summary.sections.contains { $0.state == .building } ? summary.weakestSection : nil
        let plan = NotificationPlanBuilder.buildPlan(
            now: Date(),
            remindersEnabled: state.remindersEnabled,
            examMilestonesEnabled: state.examMilestonesEnabled,
            reminderHour: state.reminderHour,
            reminderMinute: state.reminderMinute,
            targetGrade: state.targetGrade,
            examDate: state.examDate,
            practicedToday: state.practicedToday,
            dueCount: state.dueCardCount,
            weakestSection: weakest
        )

        let calendar = Calendar.current
        for item in plan {
            let content = UNMutableNotificationContent()
            content.title = item.title
            content.body = item.body
            content.sound = .default
            content.userInfo = ["tab": item.destinationTab.rawValue]

            let comps = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: item.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(identifier: item.id, content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    public nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    public nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        guard let rawTab = response.notification.request.content.userInfo["tab"] as? String,
              let tab = AppTab(rawValue: rawTab) else {
            return
        }
        await MainActor.run {
            self.onRouteToTab?(tab)
        }
    }
}
