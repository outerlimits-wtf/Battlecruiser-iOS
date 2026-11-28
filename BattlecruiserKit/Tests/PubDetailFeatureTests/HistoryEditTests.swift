import Foundation
import Testing
import PubDBModels
@testable import PubDetailFeature

/// The edit form opens with what the stop holds.
struct HistoryEditTests {
    private func stop(_ json: String) throws -> TimelineStop {
        try JSONDecoder().decode(TimelineStop.self, from: Data(json.utf8))
    }

    @Test func aStopFillsNameYearAndOwner() throws {
        let crown = try stop("""
        { "name": "The Crown", "fromLabel": "1970", "untilLabel": "1980", "owner": "Trumans",
          "isCurrent": false, "contributionId": 88, "canRemove": true, "hideValue": null }
        """)
        #expect(HistoryEdit.values(for: crown) == ["name": "The Crown", "year": "1980", "owner": "Trumans"])
    }

    @Test func missingPartsStayEmpty() throws {
        let swan = try stop("""
        { "name": "The Swan", "fromLabel": null, "untilLabel": null, "owner": null,
          "isCurrent": false, "contributionId": 90, "canRemove": true, "hideValue": null }
        """)
        #expect(HistoryEdit.values(for: swan) == ["name": "The Swan"])
    }

    @Test func theYearIsFoundInsideALabel() {
        #expect(HistoryEdit.year(in: "c. 1988") == "1988")
        #expect(HistoryEdit.year(in: "unknown") == nil)
    }
}
