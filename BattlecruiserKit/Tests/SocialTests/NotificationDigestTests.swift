import Foundation
import Testing
import PubDBModels
@testable import Social

/// U16a: the Social tab's notifications preview folds likes and posts.
struct NotificationDigestTests {
    @Test func bannerHidesEmptyInboxAndOnlyShowsNewestGroup() throws {
        #expect(NotificationDigest.banner([]) == nil)
        let banner = try #require(NotificationDigest.banner([
            try note(3, "following_price"), try note(2, "followed"), try note(1, "following_price")
        ]))
        #expect(banner.id == 3)
        #expect(banner.others == 1)
        #expect(!banner.hasUnread)
    }

    private func note(_ id: Int, _ type: String, review: Int? = nil, pub: String? = "p1", read: Bool = true) throws -> AppNotification {
        let pubJSON = pub.map { #"{"id": "\#($0)", "name": "The Bell"}"# } ?? "null"
        let json = """
        {"id": \(id), "type": "\(type)", "text": "Someone did a thing", "agoLabel": "2h ago", "read": \(read),
         "actor": {"username": "u\(id)", "label": "@u\(id)", "avatarUrl": null},
         "pub": \(pubJSON), "reviewId": \(review.map(String.init) ?? "null"), "photoId": null}
        """
        return try JSONDecoder().decode(AppNotification.self, from: Data(json.utf8))
    }

    @Test func likesOnTheSameReviewFoldIntoTheNewest() throws {
        let inbox = [
            try note(9, "review_liked", review: 1, read: false),
            try note(8, "followed", pub: nil),
            try note(7, "review_liked", review: 1),
            try note(6, "review_liked", review: 2),
            try note(5, "review_liked", review: 1),
        ]
        let entries = NotificationDigest.entries(inbox)

        #expect(entries.map(\.id) == [9, 8, 6])
        #expect(entries[0].others == 2)
        #expect(entries[0].hasUnread)
        #expect(entries[1].others == 0)
    }

    @Test func followsAreNeverFolded() throws {
        let inbox = [try note(3, "followed", pub: nil), try note(2, "followed", pub: nil)]
        #expect(NotificationDigest.entries(inbox).count == 2)
    }

    @Test func postsOnTheSamePubFold() throws {
        let inbox = [try note(4, "following_photo", pub: "a"), try note(3, "following_photo", pub: "a"), try note(2, "following_photo", pub: "b")]
        #expect(NotificationDigest.entries(inbox).map(\.others) == [1, 0])
    }
}
