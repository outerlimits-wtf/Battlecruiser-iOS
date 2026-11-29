import Foundation
import Testing
@testable import PubDBModels

/// Decodes the real `GET /meta` (Fixtures/meta.json). Checks shapes and the
/// cases the app depends on, not exact lists that grow over time.
struct MetaDecodingTests {
    private let meta: Meta

    init() throws {
        meta = try Fixture.decode(Meta.self, from: "meta")
    }

    @Test func theTwoAmenityGroupsArePubsAndBars() {
        #expect(meta.amenities.map(\.key) == ["pub", "bar"])
    }

    @Test func venueKindsBelongToAGroupAndGastropubCarriesANote() throws {
        let groups = Set(meta.amenities.map(\.key))
        #expect(meta.venueKinds.allSatisfy { groups.contains($0.group) })

        let gastropub = try #require(meta.venueKinds.first { $0.key == "gastropub" })
        #expect(gastropub.note != nil)
    }

    @Test func filterChipsComeFromMetaWhenTheServerSendsThem() throws {
        let newer = try Fixture.decode(Meta.self, from: "meta-1127")
        let filters = try #require(newer.filters)
        #expect(filters.ratingSteps.first == .init(value: 6, label: "6+"))
        #expect(filters.guinnessSteps.allSatisfy { $0.label.hasPrefix("£") && $0.pence > 0 })
        #expect(meta.filters == nil, "The older fixture predates S8's filters")
    }

    /// S21 and S22, live.
    @Test func statusesAndSingleTimesComeFromMeta() throws {
        let newer = try Fixture.decode(Meta.self, from: "meta-1129")
        #expect(newer.statuses?.first?.key == "open")
        #expect(newer.statuses?.filter(\.listingError).map(\.key) == ["duplicate", "broken"])
        let kinds = Dictionary(uniqueKeysWithValues: newer.contributableFields.map { ($0.key, $0.kind) })
        #expect(kinds["garden_closes"] == .time)
        #expect(kinds["opening_hours"] == .hours)
        // S23: the price takes a paid date, back as far as the limit.
        #expect(newer.contributableFields.filter(\.datable).map(\.key) == ["guinness_price"])
        #expect(newer.limits.maxObservedDays == 90)
        // S35: the sort menu comes from /meta, default (nil) first.
        #expect(newer.sorts?.first == SortOption(key: nil, label: "Open first"))
        #expect(newer.sorts?.map(\.key) == [
            nil, "latest_close", "rating_desc", "rating_asc", "price_asc", "price_desc", "distance",
        ])
    }

    @Test func sevenWeekdaysMondayFirst() {
        #expect(meta.weekdays.map(\.day) == Array(0...6))
        #expect(meta.weekdays.first?.short == "Mon")
    }

    @Test func everyContributableFieldHasAKindThisBuildKnows() {
        let unknown = meta.contributableFields.filter {
            if case .other = $0.kind { return true }
            return false
        }
        #expect(unknown.isEmpty, "Unknown kinds: \(unknown.map(\.key))")
    }

    @Test func theGuinnessPriceIsAPriceWithBoundsAndCorroborates() throws {
        let price = try #require(meta.contributableFields.first { $0.key == "guinness_price" })

        #expect(price.kind == .price)
        #expect(price.corroborating)
        #expect(price.min != nil && price.max != nil)
    }

    @Test func boardsPhotoKindsAndReportReasonsArePresent() {
        #expect(!meta.boards.isEmpty)
        #expect(!meta.photoKinds.isEmpty)
        #expect(meta.reportReasons.contains { $0.applies(to: "photo") })
        #expect(meta.reportReasons.contains { $0.applies(to: "review") })
    }

    @Test func limitsDescribeARatingScale() {
        #expect(meta.limits.minRating < meta.limits.maxRating)
        #expect(meta.limits.clientMaxSide > 0)
    }

    @Test func sortsDecodeDefaultAndKeysAndStayOptionalOnOlderServers() throws {
        #expect(meta.sorts == nil)
        let decoded = try JSONDecoder().decode([SortOption].self, from: Data(#"""
        [{"key": null, "label": "Open first"},
         {"key": "rating_desc", "label": "Highest rated"}]
        """#.utf8))
        #expect(decoded == [
            SortOption(key: nil, label: "Open first"),
            SortOption(key: "rating_desc", label: "Highest rated"),
        ])
    }
}
