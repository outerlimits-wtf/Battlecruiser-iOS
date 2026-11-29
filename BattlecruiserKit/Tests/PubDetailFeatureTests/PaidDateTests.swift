import Foundation
import Testing
@testable import PubDetailFeature

/// U1 with S23: the day a price was paid, as the server takes it.
struct PaidDateTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Ho_Chi_Minh")!
        return calendar
    }()
    private let now = ISO8601DateFormatter().date(from: "2026-11-29T15:00:00Z")!

    @Test func todayIsSentAsNothing() {
        #expect(PaidDate.observedOn(now, now: now, calendar: calendar) == nil)
    }

    @Test func anEarlierDayIsItsDateInThePhonesCalendar() {
        let twoDaysAgo = now.addingTimeInterval(-2 * 86_400)
        #expect(PaidDate.observedOn(twoDaysAgo, now: now, calendar: calendar) == "2026-11-27")
    }

    @Test func theRangeRunsBackTheLimitAndStopsAtNow() {
        let range = PaidDate.range(maxDays: 90, now: now, calendar: calendar)
        #expect(range.upperBound == now)
        let days = calendar.dateComponents([.day], from: range.lowerBound, to: calendar.startOfDay(for: now)).day
        #expect(days == 90)
    }
}
