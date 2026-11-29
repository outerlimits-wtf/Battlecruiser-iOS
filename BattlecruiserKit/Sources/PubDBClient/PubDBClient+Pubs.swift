import Foundation
import PubDBModels

/// Pub lists and pub details, live and from the cache.
extension PubDBClient {
    /// Pubs matching `query`, inside `area` unless the query searches or
    /// looks everywhere. Pass the user's `location` to get a distance on each.
    /// `offset` skips into the server's order, for the next page (S34).
    public func pubs(
        matching query: PubQuery = PubQuery(),
        in area: BoundingBox?,
        near location: Coordinate? = nil,
        offset: Int = 0,
        limit: Int = PubDBClient.defaultLimit
    ) async throws -> PubList {
        try await send(.pubs(matching: query, in: area, near: location, offset: offset, limit: limit))
    }

    /// One pub in full.
    public func pub(id: String, near location: Coordinate? = nil) async throws -> PubDetail {
        try await send(.pub(id: id, near: location))
    }

    /// Up to six of the nearest other places to a pub.
    public func similar(to id: String, near location: Coordinate? = nil) async throws -> PubList {
        try await send(.similar(to: id, near: location))
    }

    /// The last pub list fetched, if one was saved.
    public func cachedPubs() async -> Cached<PubList>? {
        await cached(PubList.self, key: Endpoint.lastPubsCacheKey)
    }

    /// The last detail fetched for this pub, if one was saved.
    public func cachedPub(id: String) async -> Cached<PubDetail>? {
        await cached(PubDetail.self, key: Endpoint.pubCacheKey(id))
    }
}
