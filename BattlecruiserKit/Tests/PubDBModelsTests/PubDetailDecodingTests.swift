import Foundation
import Testing
@testable import PubDBModels

/// Decodes real `GET /pubs/{id}` responses (docs/test-fixtures.md).
struct PubDetailDecodingTests {
    @Test func repliesAndReopeningDate() throws {
        let data = try Fixture.data("pub-detail-the-bedford-1127")
        let decoder = JSONDecoder()
        let legacy = try decoder.decode(PubDetail.self, from: data)
        #expect(legacy.reviews.first?.replies.isEmpty == true)
        #expect(legacy.reopensLabel == nil)

        var pub = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        var reviews = try #require(pub["reviews"] as? [[String: Any]])
        let reply: [String: Any] = [
            "id": 42, "text": "Agreed", "createdAt": "2026-12-01T12:00:00Z", "whenLabel": "Yesterday",
            "attribution": ["kind": "user", "label": "@alex"], "canRemove": true
        ]
        reviews[0]["replies"] = [reply]
        pub["reviews"] = reviews
        pub["reopensLabel"] = "Reopens 3 Dec"
        let updated = try decoder.decode(PubDetail.self, from: JSONSerialization.data(withJSONObject: pub))
        #expect(updated.summary.reopensLabel == "Reopens 3 Dec")
        let decoded = try #require(updated.reviews.first?.replies.first)
        #expect(decoded.text == "Agreed")
        #expect(decoded.canRemove == true)
        #expect(decoded.attribution.label == "@alex")
    }

    @Test func weekTableIsSevenRowsMondayFirstWithOneTonight() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-earl-ferrers")

        let days = detail.weekTable.map(\.day)
        #expect(days == Array(0...6))
        let tonightRows = detail.weekTable.filter(\.isTonight)
        #expect(tonightRows.count == 1)
        // The fixture was captured on a Thursday evening.
        #expect(tonightRows.first?.day == 3)
    }

    @Test func reportedNightTimesDecodeIntoTheWeekTableAndTonight() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-earl-ferrers")
        // Key paths passed to rethrowing functions inside #require/#expect read as
        // throwing once the macro expands, so work the value out first.
        let tonightRow = detail.weekTable.first(where: \.isTonight)
        let thursday = try #require(tonightRow)

        #expect(thursday.bell != nil)
        #expect(thursday.out != nil)
        #expect(detail.summary.tonight?.kind == "kicked_out")
    }

    @Test func summaryFeaturesKeepOnlyTheYesAnswers() throws {
        // Earl Ferrers answers every feature "no" or "unknown": the detail lists
        // all of them, the summary must list none.
        let earlFerrers = try Fixture.decode(PubDetail.self, from: "pub-detail-earl-ferrers")
        #expect(!earlFerrers.features.isEmpty)
        #expect(earlFerrers.features.allSatisfy { $0.value != .yes })
        #expect(earlFerrers.summary.features.isEmpty)

        // The Bedford answers "yes" to the garden only.
        let bedford = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford")
        let bedfordFeatures = bedford.summary.features.map(\.key)
        #expect(bedfordFeatures == ["garden"])
    }

    @Test func photoAndPriceDecodeWhereTheyExist() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford")
        let photo = try #require(detail.summary.photo)

        #expect(photo.imageURL != nil)
        #expect(photo.thumbnailURL != nil)
        #expect(detail.summary.guinness?.formatted.hasPrefix("£") == true)
    }

    @Test func sourcesIncludeOpenStreetMapWithALink() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford")
        let osm = try #require(detail.sources.first(where: { $0.key == "osm" }))

        #expect(osm.label == "OpenStreetMap")
        #expect(osm.linkURL != nil)
    }

    @Test func sparsePubDecodesWithHoursUnknown() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-sparse-british-legion")

        #expect(detail.summary.open.state == .unknown)
        #expect(detail.summary.photo == nil)
        // The server sends an hours object with every field null, not a null object.
        #expect(detail.hours.raw == nil)
        #expect(detail.hours.attribution == nil)
        #expect(detail.weekTable.allSatisfy { $0.doorSays == nil })
    }

    @Test func reviewsDecodeWithScoreBylineAndText() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford")
        let review = try #require(detail.reviews.first)

        #expect((1...10).contains(review.rating))
        #expect(review.attribution.label.hasPrefix("@"))
        #expect(!review.createdAtLabel.isEmpty)
        #expect(review.text != nil)
    }

    @Test func pubWithoutReviewsHasAnEmptyList() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-earl-ferrers")

        #expect(detail.reviews.isEmpty)
    }

    @Test func blankReviewBodyHasNoText() throws {
        let json = Data("""
        { "id": 1, "rating": 7, "body": "  ", "createdAt": "2026-09-11T20:50:07.583Z",
          "createdAtLabel": "11 Sept 2026",
          "attribution": { "kind": "user", "label": "@someone", "sourceKey": null } }
        """.utf8)
        let review = try JSONDecoder().decode(Review.self, from: json)

        #expect(review.text == nil)
        // Fixtures from before S28 carry no edit fields.
        #expect(review.canEdit == nil)
        #expect(review.editedLabel == nil)
        // Before S31: no "ago" label, so the date shows.
        #expect(review.whenLabel == "11 Sept 2026")
    }

    /// S31, written from the spec until a live fixture exists.
    @Test func aRecentReviewSaysHowLongAgo() throws {
        let json = Data("""
        { "id": 1, "rating": 7, "body": "Good", "createdAt": "2026-11-27T12:00:00.000Z",
          "createdAtLabel": "27 Nov 2026", "agoLabel": "2 days ago",
          "attribution": { "kind": "user", "label": "@someone", "sourceKey": null } }
        """.utf8)
        let review = try JSONDecoder().decode(Review.self, from: json)

        #expect(review.whenLabel == "2 days ago")
    }

    /// S28, written from the spec until a live fixture exists.
    @Test func anEditedReviewSaysSo() throws {
        let json = Data("""
        { "id": 1, "rating": 7, "body": "Better now", "createdAt": "2026-09-11T20:50:07.583Z",
          "createdAtLabel": "11 Sept 2026",
          "attribution": { "kind": "user", "label": "@someone", "sourceKey": null },
          "canRemove": true, "canEdit": true,
          "editedAt": "2026-11-28T15:00:00.000Z", "editedLabel": "edited 2h ago" }
        """.utf8)
        let review = try JSONDecoder().decode(Review.self, from: json)

        #expect(review.canEdit == true)
        #expect(review.editedLabel == "edited 2h ago")
    }

    /// S32, live: Graveney and Meadow reopened on 29 Nov 2026.
    @Test func aReopenedPubSaysSo() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-graveney-1129")
        #expect(detail.summary.reopened?.label == "Reopened Nov 2026")
        #expect(detail.reviews.allSatisfy { $0.agoLabel != nil })
        #expect(detail.timeline.contains { $0.name == "Oberon" })
    }

    /// S27, live: times read as people say them.
    @Test func timesReadAsPeopleSayThem() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-graveney-1129")
        #expect(detail.summary.open.label == "Closes at 12:30am")
        #expect(detail.weekTable.contains { $0.doorSays == "noon–12:30am" })
        #expect(detail.gardenClosesLabel == nil, "Nobody has said when its garden shuts")
    }

    @Test func anOlderPubSummaryHasNoReopened() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford-1127")
        #expect(detail.summary.reopened == nil)
    }

    @Test func timelineStartsOnTheCurrentName() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford")

        #expect(detail.timeline.first?.isCurrent == true)
    }

    @Test func theCurrentNameCannotBeRemoved() throws {
        let detail = try Fixture.decode(PubDetail.self, from: "pub-detail-the-bedford-1127")
        let current = try #require(detail.timeline.first)

        #expect(current.isCurrent)
        #expect(current.removal == nil)
    }

    /// S6, from the spec's example: a drinker's stop is deleted, an OSM one hidden.
    @Test func aStopSaysHowItComesOff() throws {
        let json = Data("""
        [ { "name": "The Old Larrik", "fromLabel": null, "untilLabel": "1988", "owner": "Trumans",
            "isCurrent": false, "attribution": { "kind": "source", "label": "OpenStreetMap" },
            "contributionId": null, "canRemove": false, "hideValue": "The Old Larrik | 1988" },
          { "name": "The Crown", "fromLabel": "1970", "untilLabel": "1980", "owner": null,
            "isCurrent": false, "attribution": { "kind": "user", "label": "@goatloaf" },
            "contributionId": 88, "canRemove": true, "hideValue": null },
          { "name": "The Swan", "fromLabel": null, "untilLabel": "1970", "owner": null,
            "isCurrent": false, "attribution": { "kind": "user", "label": "@someone" },
            "contributionId": 90, "canRemove": false, "hideValue": null } ]
        """.utf8)
        let stops = try JSONDecoder().decode([TimelineStop].self, from: json)

        #expect(stops[0].removal == .hide(value: "The Old Larrik | 1988"))
        #expect(stops[1].removal == .delete(contributionID: 88))
        // Someone else's, and not yours to take back.
        #expect(stops[2].removal == nil)
    }
}
