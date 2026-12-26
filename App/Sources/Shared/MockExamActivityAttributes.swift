import ActivityKit
import Foundation

public struct MockExamActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public var sectionIndex: Int
        public var totalSections: Int
        public var sectionTitle: String
        public var answeredCount: Int
        public var totalQuestions: Int
        public var endsAt: Date
        public var remainingSeconds: Int

        public init(
            sectionIndex: Int,
            totalSections: Int,
            sectionTitle: String,
            answeredCount: Int,
            totalQuestions: Int,
            endsAt: Date,
            remainingSeconds: Int
        ) {
            self.sectionIndex = sectionIndex
            self.totalSections = totalSections
            self.sectionTitle = sectionTitle
            self.answeredCount = answeredCount
            self.totalQuestions = totalQuestions
            self.endsAt = endsAt
            self.remainingSeconds = remainingSeconds
        }
    }

    public var paperTitle: String

    public init(paperTitle: String) {
        self.paperTitle = paperTitle
    }
}
