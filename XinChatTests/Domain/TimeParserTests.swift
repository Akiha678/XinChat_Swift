import Foundation
import Testing
@testable import XinChat

@Suite("TimeParser Domain Utility")
struct TimeParserTests {
    @Test("parses ISO8601 with and without fractional seconds")
    func parseISO8601() {
        #expect(TimeParser.parseISO8601("2026-12-20T08:30:00Z") != nil)
        #expect(TimeParser.parseISO8601("2026-12-20T08:30:00.123Z") != nil)
        #expect(TimeParser.parseISO8601("") == nil)
        #expect(TimeParser.parseISO8601("not-a-date") == nil)
    }

    @Test("formats today, yesterday, and previous days distinctly")
    func relativeFormatting() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(secondsFromGMT: 0))
        let now = try #require(TimeParser.parseISO8601("2026-12-20T15:00:00Z"))

        let todayText = TimeParser.formattedTime(
            from: "2026-12-20T09:15:00Z",
            now: now,
            calendar: calendar
        )
        #expect(!todayText.isEmpty)
        #expect(todayText != "昨天")

        let yesterdayText = TimeParser.formattedTime(
            from: "2026-12-19T22:00:00Z",
            now: now,
            calendar: calendar
        )
        #expect(yesterdayText == "昨天")

        let sameYearText = TimeParser.formattedTime(
            from: "2026-11-05T10:00:00Z",
            now: now,
            calendar: calendar
        )
        #expect(!sameYearText.isEmpty)
        #expect(sameYearText != "昨天")
        #expect(sameYearText != todayText)

        let lastYearText = TimeParser.formattedTime(
            from: "2025-05-01T10:00:00Z",
            now: now,
            calendar: calendar
        )
        #expect(lastYearText.contains("2025"))
    }
}
