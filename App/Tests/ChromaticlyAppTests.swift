import Foundation
import Testing
@testable import Chromaticly
@testable import MusicTheoryCore
@testable import StudyEngine

@Suite("ChromaticlyAppTests", .serialized)
struct ChromaticlyAppTests {
    private func resetPersistedProgress() {
        let keys = [
            "chromaticly.cardStates",
            "chromaticly.sessionHistory",
            "chromaticly.mockResults",
            "chromaticly.targetGrade",
            "chromaticly.weeklySessions",
        ]
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
            NSUbiquitousKeyValueStore.default.removeObject(forKey: key)
        }
        NSUbiquitousKeyValueStore.default.synchronize()
    }

    @Test("AppState starts empty without demo fixtures and updates readiness on review")
    @MainActor
    func emptyInitialStateAndReviewUpdate() {
        resetPersistedProgress()
        let state = AppState()
        state.targetGrade = .grade5
        #expect(state.readiness.projectedTotal == 0)

        let q = Grade5QuestionGenerator.generate(section: .keysAndScales, seed: 1)
        state.recordAnswer(question: q, wasCorrect: true)
        #expect(state.readiness.projectedTotal > 0)
        #expect(state.readiness.projectedTotal < 5)
        resetPersistedProgress()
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

    @Test("ChromaticlyBrandIcon imageset declares Light and Dark assets")
    func brandIconVariantsComplete() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let iconDir = root.appendingPathComponent("Resources/Assets.xcassets/ChromaticlyBrandIcon.imageset")
        let contentsURL = iconDir.appendingPathComponent("Contents.json")
        let data = try Data(contentsOf: contentsURL)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let images = json?["images"] as? [[String: Any]] ?? []
        #expect(images.count == 2)

        for name in ["ChromaticlyBrandIcon-Light.png", "ChromaticlyBrandIcon-Dark.png"] {
            #expect(FileManager.default.fileExists(atPath: iconDir.appendingPathComponent(name).path))
        }
    }

    @Test("EntitlementPolicy enforces exact free vs Pass boundaries")
    func entitlementPolicyBoundaries() {
        #expect(EntitlementPolicy.canAccessTodaySession(sessionsCompletedToday: 0, isUnlocked: false) == true)
        #expect(EntitlementPolicy.canAccessTodaySession(sessionsCompletedToday: 1, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessTodaySession(sessionsCompletedToday: 1, isUnlocked: true) == true)
        #expect(EntitlementPolicy.canAccessTodaySession(sessionsCompletedToday: 5, isUnlocked: true) == true)

        #expect(EntitlementPolicy.canAccessLab(.clefs, isUnlocked: false) == true)
        #expect(EntitlementPolicy.canAccessLab(.transpose, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessLab(.meter, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessLab(.transpose, isUnlocked: true) == true)
        #expect(EntitlementPolicy.canAccessLab(.meter, isUnlocked: true) == true)

        #expect(EntitlementPolicy.canAccessSectionDrill(isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessSectionDrill(isUnlocked: true) == true)

        #expect(EntitlementPolicy.canAccessGuide(at: -1, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessGuide(at: 0, isUnlocked: false) == true)
        #expect(EntitlementPolicy.canAccessGuide(at: 1, isUnlocked: false) == true)
        #expect(EntitlementPolicy.canAccessGuide(at: 2, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessGuide(at: 2, isUnlocked: true) == true)

        #expect(EntitlementPolicy.canAccessMockPaper(isFullPaper: false, completedMiniCount: 0, isUnlocked: false) == true)
        #expect(EntitlementPolicy.canAccessMockPaper(isFullPaper: false, completedMiniCount: 1, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessMockPaper(isFullPaper: true, completedMiniCount: 0, isUnlocked: false) == false)
        #expect(EntitlementPolicy.canAccessMockPaper(isFullPaper: true, completedMiniCount: 0, isUnlocked: true) == true)
        #expect(EntitlementPolicy.canAccessMockPaper(isFullPaper: false, completedMiniCount: 3, isUnlocked: true) == true)
    }

    @Test("RevenueCatConfig rejects empty and placeholder API keys")
    func revenueCatKeySanitization() {
        #expect(RevenueCatConfig.sanitizedAPIKey(nil) == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("") == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("   \n ") == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("$(REVENUECAT_API_KEY)") == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("appl_YOUR_PUBLIC_SDK_KEY_HERE") == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("test_12345") == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("goog_12345") == nil)
        #expect(RevenueCatConfig.sanitizedAPIKey("  appl_TestKey123  ") == "appl_TestKey123")
    }

    @Test("AppState fails closed for isGrade5Unlocked on init")
    @MainActor
    func appStateFailsClosed() {
        let state = AppState()
        #expect(state.isGrade5Unlocked == false)
    }

    @Test("ExamBlueprintCard sections sum to 75 marks across 7 distinct sections")
    @MainActor
    func examBlueprintSumsTo75() {
        let sections = ExamBlueprintCard.sections
        #expect(sections.count == 7)
        #expect(Set(sections.map(\.section)).count == 7)
        #expect(sections.reduce(0) { $0 + $1.marks } == 75)
    }

    @Test("ActiveMockDraft saves, reloads, and clears cleanly on AppState")
    @MainActor
    func mockDraftPersistence() {
        let state = AppState()
        state.clearMockDraft()
        #expect(state.activeMockDraft == nil)

        let paper = MockExamPaper.build(grade: .grade5, seed: 99)
        let draft = ActiveMockDraft(paper: paper, index: 3, answers: [paper.questions[0].id: 1], flaggedIDs: [paper.questions[2].id], remainingSeconds: 3500)
        state.saveMockDraft(draft)
        #expect(state.activeMockDraft?.index == 3)
        #expect(state.activeMockDraft?.remainingSeconds == 3500)

        let reloaded = AppState()
        #expect(reloaded.activeMockDraft?.paper.id == paper.id)
        #expect(reloaded.activeMockDraft?.answers.count == 1)
        #expect(reloaded.activeMockDraft?.flaggedIDs.count == 1)

        reloaded.clearMockDraft()
        #expect(reloaded.activeMockDraft == nil)
    }

    @Test("Readiness and dueCardCount are isolated per target grade")
    @MainActor
    func gradeReadinessIsolation() {
        resetPersistedProgress()
        let state = AppState()
        state.targetGrade = .grade1

        let g1Q = Grade5QuestionGenerator.generate(forAtomID: "g1:key_sig:G_major", grade: .grade1, seed: 1)
        state.recordAnswer(question: g1Q, wasCorrect: true)
        #expect(state.readiness.projectedTotal > 0)

        state.targetGrade = .grade2
        #expect(state.readiness.projectedTotal == 0)
        #expect(state.dueCardCount == 0)

        state.targetGrade = .grade5
        #expect(state.readiness.projectedTotal == 0)
        #expect(state.dueCardCount == 0)

        let g5Q = Grade5QuestionGenerator.generate(section: .keysAndScales, grade: .grade5, seed: 1)
        state.recordAnswer(question: g5Q, wasCorrect: true)
        #expect(state.readiness.projectedTotal > 0)

        state.targetGrade = .grade1
        #expect(state.readiness.projectedTotal > 0)
        resetPersistedProgress()
    }

    @Test("Guide and partial drills do not consume daily Today session limit")
    @MainActor
    func dailySessionLimitAccounting() throws {
        resetPersistedProgress()
        let state = AppState()
        let before = state.readiness

        state.recordSession(correctCount: 2, totalCount: 4, before: before, after: before, countsTowardDailyLimit: false)
        #expect(state.sessionsCompletedTodayCount == 0)
        #expect(state.weeklySessionsCompleted == 0)
        #expect(state.sessionHistory.count == 1)

        state.recordSession(correctCount: 8, totalCount: 8, before: before, after: before, countsTowardDailyLimit: true)
        #expect(state.sessionsCompletedTodayCount == 1)
        #expect(state.weeklySessionsCompleted == 1)
        #expect(state.sessionHistory.count == 2)

        let legacyJSON = """
        {"id":"00000000-0000-0000-0000-000000000001","completedAt":0,"correctCount":5,"totalCount":8,"readinessBefore":0,"readinessAfter":2,"sectionDeltas":[]}
        """.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(StudySessionRecord.self, from: legacyJSON)
        #expect(decoded.countsTowardDailyLimit == true)

        resetPersistedProgress()
    }

    @Test("Legacy MockExamResult JSON decodes cleanly without id or completedAt")
    func legacyMockExamResultDecodes() throws {
        let legacyJSON = """
        {"paperID":"mock_g5_1","totalScore":60,"totalMarks":75,"band":"Merit","sectionScores":[],"missedQuestions":[]}
        """.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MockExamResult.self, from: legacyJSON)
        #expect(decoded.paperID == "mock_g5_1")
        #expect(decoded.totalScore == 60)
    }

    @Test("Entitlements declare iCloud KVS and PrivacyInfo keeps tracking disabled")
    func entitlementsAndPrivacyManifestValid() throws {
        let appDir = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()

        let entData = try Data(contentsOf: appDir.appendingPathComponent("Chromaticly.entitlements"))
        let entPlist = try PropertyListSerialization.propertyList(from: entData, format: nil) as? [String: Any]
        #expect(entPlist?["com.apple.developer.ubiquity-kvstore-identifier"] as? String == "$(TeamIdentifierPrefix)$(CFBundleIdentifier)")

        let privData = try Data(contentsOf: appDir.appendingPathComponent("Resources/PrivacyInfo.xcprivacy"))
        let privPlist = try PropertyListSerialization.propertyList(from: privData, format: nil) as? [String: Any]
        #expect(privPlist?["NSPrivacyTracking"] as? Bool == false)
    }

    @Test("CrashReportingConfig rejects invalid PostHog keys and non-HTTPS hosts")
    func crashReportingConfigSanitization() {
        #expect(CrashReportingConfig.sanitizedAPIKey(nil) == nil)
        #expect(CrashReportingConfig.sanitizedAPIKey("") == nil)
        #expect(CrashReportingConfig.sanitizedAPIKey("$(POSTHOG_API_KEY)") == nil)
        #expect(CrashReportingConfig.sanitizedAPIKey("phc_YOUR_CHROMATICLY_PROJECT_KEY") == nil)
        #expect(CrashReportingConfig.sanitizedAPIKey("appl_12345") == nil)
        #expect(CrashReportingConfig.sanitizedAPIKey("  phc_TestKey123  ") == "phc_TestKey123")

        #expect(CrashReportingConfig.defaultHost == "https://us.i.posthog.com")
        #expect(CrashReportingConfig.sanitizedHost(nil) == CrashReportingConfig.defaultHost)
        #expect(CrashReportingConfig.sanitizedHost("") == CrashReportingConfig.defaultHost)
        #expect(CrashReportingConfig.sanitizedHost("$(POSTHOG_HOST)") == CrashReportingConfig.defaultHost)
        #expect(CrashReportingConfig.sanitizedHost("http://us.i.posthog.com") == CrashReportingConfig.defaultHost)
        #expect(CrashReportingConfig.sanitizedHost("https://eu.i.posthog.com") == "https://eu.i.posthog.com")
    }

    @Test("MockExamActivityAttributes.ContentState round-trips through Codable and Hashable")
    func mockExamActivityContentStateRoundTrip() throws {
        let ends = Date(timeIntervalSince1970: 1_900_000_000)
        let original = MockExamActivityAttributes.ContentState(
            sectionIndex: 3,
            totalSections: 7,
            sectionTitle: "Rhythm",
            answeredCount: 12,
            totalQuestions: 25,
            endsAt: ends,
            remainingSeconds: 840
        )
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(MockExamActivityAttributes.ContentState.self, from: data)
        #expect(decoded == original)
        #expect(decoded.hashValue == original.hashValue)
    }

    @Test("TimeSignatureToken parses numeric ratios and rejects non-time-signature strings")
    @MainActor
    func timeSignatureTokenParsing() {
        #expect(TimeSignatureToken.parse("6/8") == TimeSignatureToken(numerator: 6, denominator: 8))
        #expect(TimeSignatureToken.parse("12/16") == TimeSignatureToken(numerator: 12, denominator: 16))
        #expect(TimeSignatureToken.parse(" 5/8 ") == TimeSignatureToken(numerator: 5, denominator: 8))
        #expect(TimeSignatureToken.parse("3 + 2") == nil)
        #expect(TimeSignatureToken.parse("Simple duple") == nil)
        #expect(TimeSignatureToken.parse("6/8 (Compound)") == nil)
        #expect(TimeSignatureToken.parse("0/4") == nil)
        #expect(TimeSignaturePad.matches(["6/8", "5/8", "9/16", "3/4"]) == true)
        #expect(TimeSignaturePad.matches(["6/8", "Simple duple"]) == false)
    }

    @Test("FormattedChordText tokenizes chords and preserves the English pronoun 'I'")
    @MainActor
    func formattedChordTextTokenization() {
        #expect(FormattedChordText.tokenize("Ic") == [.chord(roman: "I", position: "c")])
        #expect(FormattedChordText.tokenize("IIb") == [.chord(roman: "II", position: "b")])
        #expect(FormattedChordText.tokenize("chord I in F major") == [
            .plain("chord "),
            .chord(roman: "I", position: nil),
            .plain(" in F major"),
        ])
        #expect(FormattedChordText.tokenize("V – I (Perfect)") == [
            .chord(roman: "V", position: nil),
            .plain(" – "),
            .chord(roman: "I", position: nil),
            .plain(" (Perfect)"),
        ])
        #expect(FormattedChordText.tokenize("When I listen to music") == [
            .plain("When I listen to music"),
        ])
        #expect(FormattedChordText.tokenize("I") == [.chord(roman: "I", position: nil)])
    }
}
