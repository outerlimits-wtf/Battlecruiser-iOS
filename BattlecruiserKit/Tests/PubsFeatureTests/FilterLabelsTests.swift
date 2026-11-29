import Foundation
import Testing
import PubDBClient
import PubDBModels
@testable import PubsFeature

/// The pills say what they've set, in the web's words.
@MainActor
struct FilterLabelsTests {
    @Test func kindNamesTheGroup() {
        var query = PubQuery()
        #expect(FilterLabels.kind(query) == "Pubs")
        query.amenity = nil
        #expect(FilterLabels.kind(query) == "Pubs & bars")
    }

    @Test func kindNamesThePickedTypeAndCountsTheRest() throws {
        let kinds = try JSONDecoder().decode([VenueKind].self, from: Data(#"""
        [{"key": "taproom", "group": "pub", "label": "Taproom", "symbol": {"key": "amenity.taproom", "type": "emoji", "emoji": "🍺", "url": null}, "note": null},
         {"key": "oddity", "group": "bar", "label": "Oddity", "symbol": {"key": "amenity.oddity", "type": "emoji", "emoji": "🦄", "url": null}, "note": null}]
        """#.utf8))
        var query = PubQuery()
        query.kinds = ["oddity"]
        #expect(FilterLabels.kind(query, all: kinds) == "Oddity")
        #expect(FilterLabels.isActive(.kind, in: query))
        query.kinds = ["oddity", "taproom"]
        #expect(FilterLabels.kind(query, all: kinds) == "Taproom +1")
    }

    @Test func pillsThatAreSetMoveToTheFront() {
        var query = PubQuery()
        #expect(Array(FilterPill.ordered(for: query).prefix(2)) == [.panel(.late), .panel(.kind)])
        query.closesAfter = "01:00"
        query.minRating = 7
        #expect(Array(FilterPill.ordered(for: query).prefix(2)) == [.panel(.late), .panel(.rating)])
    }

    @Test func sortIsApartFromTheLateFilterAndFallsBackWithoutMeta() {
        var query = PubQuery()
        #expect(FilterLabels.sort(query) == "Sort")
        #expect(FilterLabels.sortValue(query) == "Open first")
        query.sort = "latest_close"
        #expect(FilterLabels.sort(query) == "Latest open")
        #expect(!FilterLabels.isActive(.late, in: query))
        query.sort = "price_asc"
        #expect(FilterLabels.sort(query) == "Cheapest")
        #expect(FilterLabels.sortValue(query) == "Cheapest")
        let custom = [SortOption(key: nil, label: "Default"), SortOption(key: "price_asc", label: "Cheapest pint")]
        #expect(FilterLabels.sort(query, options: custom) == "Cheapest pint")
        #expect(FilterOptions.sorts(from: nil).map(\.key) == [
            nil, "latest_close", "rating_desc", "rating_asc", "price_asc", "price_desc", "distance",
        ])
    }

    @Test func openLateSaysTheTimeAsPeopleDo() {
        var query = PubQuery()
        #expect(FilterLabels.late(query) == "Open late")
        query.closesAfter = "01:00"
        #expect(FilterLabels.late(query) == "Open till 1am")
        #expect(FilterLabels.isActive(.late, in: query))
        #expect(LateSteps.label(for: "00:00") == "midnight")
        #expect(LateSteps.label(for: "23:00") == "11pm")
        #expect(LateSteps.label(for: "00:30") == "12:30am")
    }

    @Test func hoursPicksTheMostSpecificSetting() {
        var query = PubQuery()
        #expect(FilterLabels.hours(query, weekdays: []) == "Hours")
        query.closesAfter = "23:00"
        #expect(FilterLabels.hours(query, weekdays: []) == "Hours")
        query.openOnDay = 0
        #expect(FilterLabels.hours(query, weekdays: []) == "Open that day")
    }

    @Test func featuresCountsOrNamesTheOne() {
        var query = PubQuery()
        #expect(FilterLabels.features(query, all: []) == "Features")
        query.features = ["a", "b"]
        #expect(FilterLabels.features(query, all: []) == "2 features")
    }

    @Test func ratingAndGuinnessShowTheirLimit() {
        var query = PubQuery()
        query.minRating = 7
        query.maxGuinnessPence = 600
        #expect(FilterLabels.rating(query) == "7+ ★")
        #expect(FilterLabels.guinness(query) == "Under £6.00")
        query.maxGuinnessPence = 575
        #expect(FilterLabels.guinness(query) == "Under £5.75")
        #expect(FilterLabels.isActive(.guinness, in: query))
        #expect(!FilterLabels.isActive(.kind, in: query))
    }

    @Test func withoutMetaTheChipsFallBackToTheBuiltInSteps() {
        let choices = FilterOptions.choices(from: nil)
        #expect(choices.ratingSteps.map(\.value) == Array(1...9))
        #expect(choices.guinnessSteps.first == .init(pence: 500, label: "£5.00"))
    }

    @Test func theHeaderNamesWhatTheListIsOf() {
        var query = PubQuery()
        #expect(ResultsHeader.noun(for: query).many == "pubs")
        query.amenity = "bar"
        #expect(ResultsHeader.noun(for: query).many == "bars")
        query.amenity = nil
        #expect(ResultsHeader.noun(for: query).one == "place")
        query.amenity = "pub"
        query.kinds = ["taproom"]
        #expect(ResultsHeader.noun(for: query).many == "places")
    }

    @Test func theHeadersOpenPartIsSplitOffForItsColour() {
        let open = PubList.Summary(headerLabel: "500 of 912 pubs · 300 open", scopeLabel: nil,
                                   counts: .init(returned: 500, matched: 912, open: 300), truncated: true)
        #expect(ResultsHeader.split(open) == ("500 of 912 pubs", "300 open"))
        let none = PubList.Summary(headerLabel: "3 pubs", scopeLabel: nil,
                                   counts: .init(returned: 3, matched: 3, open: 0), truncated: false)
        #expect(ResultsHeader.split(none) == ("3 pubs", nil))
    }
}
