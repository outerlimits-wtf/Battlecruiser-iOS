import Foundation
import Testing
@testable import PubDBModels

/// U21: the board ranks on XP and each row leads with `xpLabel`.
struct LeaderboardXPTests {
    @Test func aRowCarriesItsXPLabel() throws {
        var json = try JSONSerialization.jsonObject(with: Fixture.data("leaderboard-1127")) as! [String: Any]
        var rows = json["contributors"] as! [[String: Any]]
        rows[0]["xpLabel"] = "14,605 XP"
        json["contributors"] = rows
        let board = try JSONDecoder().decode(Leaderboard.self, from: JSONSerialization.data(withJSONObject: json))

        #expect(board.contributors.first?.xpLabel == "14,605 XP")
    }

    @Test func aBoardFromBeforeHasNoLabelAndStillDecodes() throws {
        let board = try Fixture.decode(Leaderboard.self, from: "leaderboard-1127")
        #expect(board.contributors.allSatisfy { $0.xpLabel == nil })
    }
}
