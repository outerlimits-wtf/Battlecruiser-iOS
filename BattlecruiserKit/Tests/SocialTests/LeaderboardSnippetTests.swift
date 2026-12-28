import Foundation
import Testing
@testable import Social
import PubDBModels

@MainActor
struct LeaderboardSnippetTests {
    private func makeContributor(rank: Int, username: String) throws -> Leaderboard.Contributor {
        let json = """
        {
          "rank": \(rank),
          "name": "@\(username)",
          "attribution": { "kind": "user", "label": "@\(username)" },
          "contributions": 10,
          "reviews": 5,
          "total": 15,
          "pubs": 8,
          "agoLabel": "1d ago",
          "xpLabel": "\(1000 - rank * 100) XP"
        }
        """
        return try JSONDecoder().decode(Leaderboard.Contributor.self, from: Data(json.utf8))
    }

    private func makeMe(username: String) throws -> MeUser {
        let json = """
        {
          "id": "user-\(username)",
          "username": "\(username)",
          "label": "@\(username)",
          "usernameChosen": true,
          "contributions": 10,
          "admin": false
        }
        """
        return try JSONDecoder().decode(MeUser.self, from: Data(json.utf8))
    }

    @Test func signedOutShowsTopThree() throws {
        let people = try (1...5).map { try makeContributor(rank: $0, username: "u\($0)") }
        let slots = LeaderboardSnippet.slots(contributors: people, currentUser: nil)
        #expect(slots.count == 3)
        #expect(slots == people.prefix(3).map { .contributor($0, isYou: false) })
    }

    @Test func rankOneStaysFirst() throws {
        let people = try (1...5).map { try makeContributor(rank: $0, username: "u\($0)") }
        let slots = LeaderboardSnippet.slots(contributors: people, currentUser: try makeMe(username: "u1"))
        #expect(slots == [
            .contributor(people[0], isYou: true),
            .contributor(people[1], isYou: false),
            .contributor(people[2], isYou: false),
        ])
    }

    @Test func middleRankPlacesUserBetweenNeighbours() throws {
        let people = try (1...5).map { try makeContributor(rank: $0, username: "u\($0)") }
        let slots = LeaderboardSnippet.slots(contributors: people, currentUser: try makeMe(username: "u4"))
        #expect(slots == [
            .contributor(people[2], isYou: false),
            .contributor(people[3], isYou: true),
            .contributor(people[4], isYou: false),
        ])
    }

    @Test func lastRankKeepsUserInCentre() throws {
        let people = try (1...4).map { try makeContributor(rank: $0, username: "u\($0)") }
        let slots = LeaderboardSnippet.slots(contributors: people, currentUser: try makeMe(username: "u4"))
        #expect(slots == [
            .contributor(people[2], isYou: false),
            .contributor(people[3], isYou: true),
            .empty,
        ])
    }

    @Test func unrankedUserStillSitsInCentre() throws {
        let people = try (1...3).map { try makeContributor(rank: $0, username: "u\($0)") }
        let slots = LeaderboardSnippet.slots(contributors: people, currentUser: try makeMe(username: "newbie"))
        #expect(slots == [
            .contributor(people[2], isYou: false),
            .unrankedYou(name: "@newbie", avatarURL: nil),
            .empty,
        ])
    }
}
