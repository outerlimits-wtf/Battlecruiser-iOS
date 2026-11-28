import Testing
@testable import PubDetailFeature

struct ClockLabelTests {
    @Test func hoursPastMidnightReadAsClockTimes() {
        #expect(ClockLabel.wrapped("26:00") == "02:00")
        #expect(ClockLabel.wrapped("24:40") == "00:40")
        #expect(ClockLabel.wrapped("12:00–25:30") == "12:00–01:30")
        #expect(ClockLabel.wrapped("Thu 26:15") == "Thu 02:15")
    }

    @Test func ordinaryTimesAndTextAreLeftAlone() {
        #expect(ClockLabel.wrapped("23:15") == "23:15")
        #expect(ClockLabel.wrapped("With the pub") == "With the pub")
        #expect(ClockLabel.wrapped(nil as String?) == nil)
    }
}
