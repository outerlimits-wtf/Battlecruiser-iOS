import Foundation
import Testing
@testable import PubDBClient

/// The same parameters the web's `buildQuery` sends.
struct PubQueryTests {
    private let area = BoundingBox(west: -0.2, south: 51.4, east: -0.1, north: 51.5)

    private func items(_ endpoint: Endpoint) -> [String: String] {
        Dictionary(endpoint.query.map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { $1 })
    }

    @Test func theDefaultIsPubsInTheAreaWithNoFilters() {
        let sent = items(.pubs(matching: PubQuery(), in: area, near: nil, limit: 200))

        #expect(Set(sent.keys) == ["bbox", "amenity", "offset", "limit"])
        #expect(sent["amenity"] == "pub")
    }

    @Test func pagesSendTheirOffsetAndOnlyTheFirstIsSaved() {
        let first = Endpoint.pubs(matching: PubQuery(), in: area, near: nil, limit: 200)
        let next = Endpoint.pubs(matching: PubQuery(), in: area, near: nil, offset: 200, limit: 200)

        #expect(items(first)["offset"] == "0")
        #expect(items(next)["offset"] == "200")
        #expect(first.cacheKey != nil)
        #expect(next.cacheKey == nil)
    }

    @Test func kindsReplaceTheAmenityGroup() {
        var query = PubQuery()
        query.kinds = ["taproom", "oddity"]

        let sent = items(.pubs(matching: query, in: area, near: nil, limit: 200))

        #expect(sent["kinds"] == "oddity,taproom")
        #expect(sent["amenity"] == nil)
        #expect(query.activeFilterCount == 1)
    }

    @Test func everyFilterIsSentUnderTheServersName() {
        var query = PubQuery()
        query.amenity = nil
        query.openOnDay = 4
        query.opensBefore = "18:00"
        query.closesAfter = "23:30"
        query.features = ["garden", "darts"]
        query.minRating = 7
        query.hasPhoto = true
        query.listed = true
        query.maxGuinnessPence = 600
        query.brands = ["Fuller's"]
        query.excludedBrands = ["Wetherspoon"]
        query.includeClosed = true
        query.sort = "rating_desc"

        let sent = items(.pubs(matching: query, in: area, near: nil, limit: 200))

        #expect(sent["amenity"] == nil)
        #expect(sent["openNow"] == nil)
        #expect(sent["openOnDay"] == "4")
        #expect(sent["opensBefore"] == "18:00")
        #expect(sent["closesAfter"] == "23:30")
        #expect(sent["features"] == "darts,garden")
        #expect(sent["minRating"] == "7")
        #expect(sent["hasHours"] == nil && sent["hasPhoto"] == "1" && sent["listed"] == "1")
        #expect(sent["maxGuinnessPrice"] == "600")
        #expect(sent["brand"] == "Fuller's")
        #expect(sent["excludeBrand"] == "Wetherspoon")
        #expect(sent["status"] == "any")
        #expect(sent["sortBy"] == "rating_desc")
        #expect(query.activeFilterCount == 7)
    }

    @Test func stillOpenAtMeansTonightUnlessADayIsPicked() {
        var query = PubQuery()
        query.closesAfter = "01:00"
        // Saturday 28 November 2026, 22:00 and then 00:30 Sunday in London.
        let saturdayNight = Date(timeIntervalSince1970: 1_795_903_200)
        let smallHours = saturdayNight.addingTimeInterval(9_000)
        let sent = { (now: Date) in Dictionary(query.items(at: now).map { ($0.name, $0.value ?? "") }, uniquingKeysWith: { $1 }) }

        #expect(sent(saturdayNight)["openOnDay"] == "5")
        #expect(sent(smallHours)["openOnDay"] == "5")
        query.openOnDay = 1
        #expect(sent(saturdayNight)["openOnDay"] == "1")
        query.closesAfter = nil
        query.openOnDay = nil
        #expect(sent(saturdayNight)["openOnDay"] == nil)
    }

    @Test func aSearchOrEverywhereDropsTheArea() {
        var search = PubQuery()
        search.search = "  red lion "
        var everywhere = PubQuery()
        everywhere.everywhere = true

        #expect(items(.pubs(matching: search, in: area, near: nil, limit: 200))["bbox"] == nil)
        #expect(items(.pubs(matching: search, in: area, near: nil, limit: 200))["q"] == "red lion")
        #expect(items(.pubs(matching: everywhere, in: area, near: nil, limit: 200))["bbox"] == nil)
    }

    @Test func pinsCarryTheFiltersButNeverAnAreaLimitOrSort() {
        var query = PubQuery()
        query.minRating = 7
        query.sort = "price_asc"

        let sent = items(.pins(matching: query))

        #expect(sent["minRating"] == "7")
        #expect(sent["bbox"] == nil && sent["limit"] == nil && sent["sortBy"] == nil)
    }
}
