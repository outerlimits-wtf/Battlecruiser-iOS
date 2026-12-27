import Foundation
import Testing
@testable import PubDetailFeature

/// U39: Guinness price age colour thresholds (green <= 1 month, orange > 8 months).
struct GuinnessFreshnessTests {
    private var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        utc.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    @Test func withinTheLastMonthIsFresh() {
        let now = date(2026, 12, 27)
        #expect(GuinnessFreshness.of(updatedAt: "2026-12-27T10:00:00.000Z", now: now, calendar: utc) == .fresh)
        #expect(GuinnessFreshness.of(updatedAt: "2026-12-10T12:00:00.000Z", now: now, calendar: utc) == .fresh)
        #expect(GuinnessFreshness.of(updatedAt: "2026-11-27T12:00:00.000Z", now: now, calendar: utc) == .fresh)
    }

    @Test func betweenOneAndEightMonthsIsNormal() {
        let now = date(2026, 12, 27)
        #expect(GuinnessFreshness.of(updatedAt: "2026-11-20T12:00:00.000Z", now: now, calendar: utc) == .normal)
        #expect(GuinnessFreshness.of(updatedAt: "2026-09-27T12:00:00.000Z", now: now, calendar: utc) == .normal)
        #expect(GuinnessFreshness.of(updatedAt: "2026-04-27T12:00:00.000Z", now: now, calendar: utc) == .normal)
    }

    @Test func olderThanEightMonthsIsStale() {
        let now = date(2026, 12, 27)
        #expect(GuinnessFreshness.of(updatedAt: "2026-04-20T12:00:00.000Z", now: now, calendar: utc) == .stale)
        #expect(GuinnessFreshness.of(updatedAt: "2025-10-01T12:00:00Z", now: now, calendar: utc) == .stale)
    }

    @Test func unparseableTimestampFallsBackToNormal() {
        #expect(GuinnessFreshness.of(updatedAt: "not-a-date", now: date(2026, 12, 27), calendar: utc) == .normal)
    }
}
