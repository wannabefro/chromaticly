import Foundation
import Testing
@testable import Chromaticly
@testable import MusicTheoryCore
@testable import StudyEngine

@Suite("ChromaticlyAppTests")
struct ChromaticlyAppTests {
    @Test("AppState starts empty without demo fixtures and updates readiness on review")
    @MainActor
    func emptyInitialStateAndReviewUpdate() {
        UserDefaults.standard.removeObject(forKey: "chromaticly.cardStates")
        let state = AppState()
        #expect(state.readiness.projectedTotal == 0)

        let q = Grade5QuestionGenerator.generate(section: .keysAndScales, seed: 1)
        state.recordAnswer(question: q, wasCorrect: true)
        #expect(state.readiness.projectedTotal > 0)
        #expect(state.readiness.projectedTotal < 5)
    }

    @Test("NotificationPlanBuilder returns empty when reminders are disabled")
    func notificationPlanDisabled() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let plan = NotificationPlanBuilder.buildPlan(
            now: now,
            remindersEnabled: false,
            examMilestonesEnabled: true,
            reminderHour: 18,
            reminderMinute: 0,
            targetGrade: .grade5,
            examDate: now.addingTimeInterval(86_400 * 30),
            practicedToday: false,
            dueCount: 6,
            weakestSection: .keysAndScales
        )
        #expect(plan.isEmpty)
    }

    @Test("NotificationPlanBuilder skips today when practicedToday or past reminder hour")
    func notificationPlanTodaySkipping() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let morning = cal.date(from: DateComponents(year: 2027, month: 1, day: 10, hour: 10, minute: 0))!
        let evening = cal.date(from: DateComponents(year: 2027, month: 1, day: 10, hour: 19, minute: 0))!

        let notPracticedMorning = NotificationPlanBuilder.buildPlan(
            now: morning,
            calendar: cal,
            remindersEnabled: true,
            examMilestonesEnabled: false,
            reminderHour: 18,
            reminderMinute: 0,
            targetGrade: .grade5,
            examDate: nil,
            practicedToday: false,
            dueCount: 4,
            weakestSection: .rhythm
        )
        #expect(notPracticedMorning.count == 7)
        #expect(notPracticedMorning.first?.id == "chromaticly.daily.0")
        #expect(notPracticedMorning.first?.body.contains("4 concepts ready") == true)

        let practicedMorning = NotificationPlanBuilder.buildPlan(
            now: morning,
            calendar: cal,
            remindersEnabled: true,
            examMilestonesEnabled: false,
            reminderHour: 18,
            reminderMinute: 0,
            targetGrade: .grade5,
            examDate: nil,
            practicedToday: true,
            dueCount: 0,
            weakestSection: .pitchAndTransposition
        )
        #expect(practicedMorning.count == 6)
        #expect(practicedMorning.first?.id == "chromaticly.daily.1")

        let notPracticedEvening = NotificationPlanBuilder.buildPlan(
            now: evening,
            calendar: cal,
            remindersEnabled: true,
            examMilestonesEnabled: false,
            reminderHour: 18,
            reminderMinute: 0,
            targetGrade: .grade5,
            examDate: nil,
            practicedToday: false,
            dueCount: 0,
            weakestSection: nil
        )
        #expect(notPracticedEvening.count == 6)
        #expect(notPracticedEvening.first?.id == "chromaticly.daily.1")
    }

    @Test("NotificationPlanBuilder schedules exam milestones and routes 14d milestone to Mocks")
    func notificationPlanExamMilestones() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let now = cal.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 9, minute: 0))!
        let examDate = cal.date(from: DateComponents(year: 2027, month: 2, day: 1, hour: 9, minute: 0))! // 31 days away

        let plan = NotificationPlanBuilder.buildPlan(
            now: now,
            calendar: cal,
            remindersEnabled: true,
            examMilestonesEnabled: true,
            reminderHour: 18,
            reminderMinute: 0,
            targetGrade: .grade5,
            examDate: examDate,
            practicedToday: false,
            dueCount: 3,
            weakestSection: .keysAndScales
        )

        let milestones = plan.filter { $0.id.hasPrefix("chromaticly.exam.") }
        #expect(milestones.count == 4)
        #expect(milestones.first(where: { $0.id == "chromaticly.exam.14d" })?.destinationTab == .mocks)
        #expect(milestones.first(where: { $0.id == "chromaticly.exam.28d" })?.destinationTab == .today)
        #expect(milestones.first(where: { $0.id == "chromaticly.exam.7d" })?.destinationTab == .today)
        #expect(milestones.first(where: { $0.id == "chromaticly.exam.1d" })?.destinationTab == .today)

        let banned = ["streak", "missed", "lose", "hurry", "urgent"]
        for item in plan {
            let text = "\(item.title) \(item.body)".lowercased()
            for word in banned {
                #expect(!text.contains(word))
            }
        }
    }

    @Test("AppIcon set declares Light, Dark, and Tinted 1024x1024 assets")
    func appIconVariantsComplete() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let iconDir = root.appendingPathComponent("Resources/Assets.xcassets/AppIcon.appiconset")
        let contentsURL = iconDir.appendingPathComponent("Contents.json")
        let data = try Data(contentsOf: contentsURL)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let images = json?["images"] as? [[String: Any]] ?? []
        #expect(images.count == 3)

        for name in ["AppIcon-1024.png", "AppIcon-1024-Dark.png", "AppIcon-1024-Tinted.png"] {
            #expect(FileManager.default.fileExists(atPath: iconDir.appendingPathComponent(name).path))
        }
    }
}
