import Foundation

/// How much of London someone has drunk in: overall and by postcode area.
public struct Coverage: Decodable, Hashable, Sendable {
    public struct Area: Decodable, Hashable, Sendable, Identifiable {
        public let code: String
        public let visited: Int
        public let total: Int
        public let percent: Double
        /// "40%" (S7). Nil from an older server.
        public let percentLabel: String?
        /// 1-based rank among all drinkers in this postcode district.
        public let rank: Int?

        public var id: String { code }
    }

    public let visited: Int
    public let total: Int
    public let percent: Double
    /// "0.84%" (S7). Nil from an older server.
    public let percentLabel: String?
    /// 1-based rank among all drinkers across London.
    public let rank: Int?
    public let areas: [Area]
}

/// `GET /coverage-leaderboard`: ranked drinkers by visited pubs in London or one postcode district.
public struct CoverageLeaderboard: Decodable, Hashable, Sendable {
    public struct Entry: Decodable, Hashable, Sendable, Identifiable {
        public let rank: Int
        public let username: String
        public let label: String
        public let avatarUrl: String?
        public let visited: Int
        public let total: Int
        public let percent: Double
        public let percentLabel: String?

        public var id: String { username }
        public var avatarURL: URL? { avatarUrl.flatMap(URL.init(string:)) }
    }

    public let area: String?
    public let total: Int
    public let entries: [Entry]
}

/// `GET /users/{username}/follows`: who follows this person and who they follow.
public struct FollowList: Decodable, Hashable, Sendable {
    public struct Person: Decodable, Hashable, Sendable, Identifiable {
        public let username: String
        public let label: String
        public let avatarUrl: String?
        public let visited: Int
        public let reviews: Int

        public var id: String { username }
        public var avatarURL: URL? { avatarUrl.flatMap(URL.init(string:)) }
    }

    public let followers: [Person]
    public let following: [Person]
}
