import Foundation
import Testing
import PubDBModels
@testable import PubDetailFeature

/// Structured values go as a JSON object, one key per meta part (S5).
@MainActor
struct StructuredValueTests {
    private let parts: [FieldPart] = try! JSONDecoder().decode([FieldPart].self, from: Data("""
    [
      {"key": "state", "label": "What happened", "kind": "status", "optional": false},
      {"key": "year", "label": "Year", "kind": "year", "optional": true},
      {"key": "became", "label": "What it is now", "kind": "text", "optional": true}
    ]
    """.utf8))

    @Test func temporaryClosureWithLocalReopeningDay() throws {
        let date = try #require(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2027, month: 1, day: 3)))
        let json = StructuredValue.json(parts, values: ["state": "temporarily_closed"], reopening: date)
        #expect(json == #"{"became":null,"reopens":"2027-01-03","state":"temporarily_closed","year":null}"#)
    }

    @Test func sendsEachPartWithTheYearAsANumber() {
        let json = StructuredValue.json(parts, values: ["state": "converted", "year": "2019", "became": " a Tesco "])
        #expect(json == #"{"became":"a Tesco","state":"converted","year":2019}"#)
    }

    @Test func leavesEmptyOptionalPartsNull() {
        let json = StructuredValue.json(parts, values: ["state": "closed"])
        #expect(json == #"{"became":null,"state":"closed","year":null}"#)
    }

    @Test func refusesAMissingRequiredPartABadYearOrAPipe() {
        #expect(StructuredValue.json(parts, values: ["year": "2019"]) == nil)
        #expect(StructuredValue.json(parts, values: ["state": "closed", "year": "19"]) == nil)
        #expect(StructuredValue.json(parts, values: ["state": "closed", "became": "flats | shops"]) == nil)
    }

    @Test func listingErrorsAreTheTwoAboutTheRecord() {
        let states = StatusState.states(from: nil)
        #expect(states.filter(\.isListingError).map(\.key) == ["duplicate", "broken"])
        #expect(!StatusState.isListingError("a_state_added_later", in: states))
    }

    /// S21, live: the chips come from `/meta`'s `statuses`.
    @Test func statesComeFromMeta() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("PubDBModelsTests/Fixtures/meta-1129.json")
        let meta = try JSONDecoder().decode(Meta.self, from: Data(contentsOf: url))
        let states = StatusState.states(from: meta)
        #expect(states.map(\.key) == meta.statuses?.map(\.key))
        #expect(states.first?.label == "Open")
        #expect(states.filter(\.isListingError).map(\.key) == ["duplicate", "broken"])
    }
}
