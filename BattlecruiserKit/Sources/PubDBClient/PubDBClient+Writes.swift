import Foundation
import PubDBModels

/// Adding to a pub, and taking your own additions back. All need sign-in.
extension PubDBClient {
    private struct Proposal: Encodable, Sendable {
        let name, amenity: String
        let lat, lon: Double
        let address, postcode, notes: String?
    }

    public func postReply(reviewID: Int, on pubID: String, body: String, near location: Coordinate?) async throws -> WriteResult {
        try await send(Endpoint(
            method: .post, path: ["pubs", pubID, "reviews", String(reviewID), "replies"],
            query: QueryItems.location(location), body: .json(["body": body])
        ))
    }

    public func deleteReply(_ replyID: Int, on reviewID: Int, pubID: String, near location: Coordinate?) async throws -> WriteResult {
        try await send(Endpoint(
            method: .delete, path: ["pubs", pubID, "reviews", String(reviewID), "replies", String(replyID)],
            query: QueryItems.location(location)
        ))
    }

    public func proposePub(name: String, amenity: String, lat: Double, lon: Double, address: String?, postcode: String?, notes: String?) async throws -> WriteResult {
        try await send(Endpoint(
            method: .post, path: ["pubs"],
            body: .json(Proposal(name: name, amenity: amenity, lat: lat, lon: lon,
                                 address: address, postcode: postcode, notes: notes)), sendsClock: false
        ))
    }

    /// One fact: `field` is a `/meta` contributable field key, `value` as its
    /// kind takes it. A repeat of a non-corroborating value is `409`.
    /// `location` is for the distances in the updated pub that comes back.
    /// `observedOn` ("2026-11-27") says when it was seen, on `datable` fields (S23).
    public func contribute(to pubID: String, field: String, value: String, observedOn: String? = nil, near location: Coordinate? = nil) async throws -> WriteResult {
        try await send(.contribute(to: pubID, field: field, value: value, observedOn: observedOn, near: location))
    }

    public func removeContribution(_ id: Int, from pubID: String) async throws -> WriteResult {
        try await send(.removeContribution(id, from: pubID))
    }

    /// A score within `/meta`'s rating limits, and optionally some words.
    public func review(_ pubID: String, rating: Int, body: String?, near location: Coordinate? = nil) async throws -> WriteResult {
        try await send(.review(pubID, rating: rating, body: body, near: location))
    }

    /// Change your own review's score and words (S28); `nil` clears the words.
    /// Keeps its id, date and likes. `403` for anyone else's.
    public func editReview(_ id: Int, on pubID: String, rating: Int, body: String?, near location: Coordinate? = nil) async throws -> WriteResult {
        try await send(.editReview(id, on: pubID, rating: rating, body: body, near: location))
    }

    public func removeReview(_ id: Int, from pubID: String) async throws -> WriteResult {
        try await send(.removeReview(id, from: pubID))
    }

    /// Flag a photo, review or contribution for an admin. Takes nothing down.
    public func report(type: String, id: String, reason: String, note: String? = nil) async throws -> WriteResult {
        try await send(.report(type: type, id: id, reason: reason, note: note))
    }

    /// A photo: JPEG at most `/meta`'s `clientMaxSide`, a `/meta` photo kind,
    /// and an optional caption. Shared under `/meta`'s `photoLicense`.
    public func uploadPhoto(to pubID: String, image: MultipartForm.File, kind: String, caption: String?) async throws -> PhotoUploadResult {
        try await send(.uploadPhoto(to: pubID, image: image, kind: kind, caption: caption))
    }

    /// Delete an uploaded photo (uploader or admin).
    public func removePhoto(_ photoID: String, from pubID: String) async throws -> WriteResult {
        try await send(Endpoint(method: .delete, path: ["pubs", pubID, "photos", photoID], sendsClock: false))
    }

    /// Hide a scraped or Commons photo by URL (admin only).
    public func hidePhoto(url: String, from pubID: String) async throws -> WriteResult {
        try await send(Endpoint(
            method: .post,
            path: ["pubs", pubID, "photos", "hide"],
            body: .json(["url": url]),
            sendsClock: false
        ))
    }

    /// Like a review, or stop liking it. Not your own (`400`).
    public func setLike(_ reviewID: Int, on pubID: String, _ on: Bool) async throws -> LikeChange {
        try await send(.like(reviewID, on: pubID, on))
    }

    /// Ranked drinkers by visited pubs across London (nil) or one postcode district ("SW17").
    public func coverageLeaderboard(area: String? = nil, limit: Int = 25) async throws -> CoverageLeaderboard {
        var query: [URLQueryItem] = [URLQueryItem(name: "limit", value: String(limit))]
        if let area { query.append(URLQueryItem(name: "area", value: area)) }
        return try await send(Endpoint(method: .get, path: ["coverage-leaderboard"], query: query, sendsClock: false))
    }

    /// Followers and following for a user handle.
    public func follows(for username: String) async throws -> FollowList {
        try await send(Endpoint(method: .get, path: ["users", username, "follows"], sendsClock: false))
    }
}
