import PubDBClient
import PubDBModels

/// What a profile page reads and changes. `PubDBClient` in the app.
public protocol ProfileSource: Sendable {
    func fetchProfile(_ username: String) async throws -> Profile
    func setFollowing(_ username: String, _ on: Bool) async throws -> FollowChange
    func fetchFollows(_ username: String) async throws -> FollowList
    func fetchCoverageLeaderboard(area: String?) async throws -> CoverageLeaderboard
}

extension PubDBClient: ProfileSource {
    public nonisolated func fetchProfile(_ username: String) async throws -> Profile {
        try await profile(username)
    }

    public nonisolated func fetchFollows(_ username: String) async throws -> FollowList {
        try await follows(for: username)
    }

    public nonisolated func fetchCoverageLeaderboard(area: String?) async throws -> CoverageLeaderboard {
        try await coverageLeaderboard(area: area)
    }
}
