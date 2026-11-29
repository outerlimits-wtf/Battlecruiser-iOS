import Foundation

/// `GET /pubs`, `GET /pubs/{id}` and `GET /pubs/{id}/similar`.
extension Endpoint {
    /// Only the latest list is kept: areas vary, and on launch the last one
    /// the user saw is the useful one.
    static let lastPubsCacheKey = "pubs/last"

    static func pubCacheKey(_ id: String) -> String {
        "pub/\(id)"
    }

    /// The list. `area` is left out when the query searches or looks everywhere.
    /// `offset` is always sent, so the server knows the app pages (S34) and the
    /// header counts every match; only the first page is saved for launch.
    static func pubs(matching query: PubQuery, in area: BoundingBox?, near location: Coordinate?, offset: Int = 0, limit: Int) -> Endpoint {
        let areaItems = query.usesArea ? area.map { [URLQueryItem(name: "bbox", value: $0.queryValue)] } ?? [] : []
        let page = [URLQueryItem(name: "offset", value: String(offset)), URLQueryItem(name: "limit", value: String(limit))]
        return Endpoint(
            path: ["pubs"],
            query: areaItems + query.items() + page + QueryItems.location(location),
            cacheKey: offset == 0 ? lastPubsCacheKey : nil
        )
    }

    static func pub(id: String, near location: Coordinate?) -> Endpoint {
        Endpoint(path: ["pubs", id], query: QueryItems.location(location), cacheKey: pubCacheKey(id), revalidates: true)
    }

    static func similar(to id: String, near location: Coordinate?) -> Endpoint {
        Endpoint(path: ["pubs", id, "similar"], query: QueryItems.location(location))
    }
}
