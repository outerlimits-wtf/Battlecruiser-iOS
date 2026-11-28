import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// "Leaderboard": who has added the most, and the totals underneath.
struct LeaderboardPage: View {
    @State private var remote: RemoteValue<Leaderboard>

    init(source: any CommunitySource) {
        _remote = State(initialValue: RemoteValue { try await source.fetchLeaderboard() })
    }

    var body: some View {
        LoadableContent(remote: remote) { board in
            if board.contributors.isEmpty {
                StateView(.empty(emoji: "🏆", title: "Empty", body: "One pint reported and you're top of the table."))
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(board.contributors) { LeaderboardLink(contributor: $0) }
                    LeaderboardFooter(board: board).padding(Metrics.l)
                }
            }
        }
        .navigationTitle("Leaderboard")
    }
}

/// A row on the board; a person's opens their profile, an importer's doesn't.
struct LeaderboardLink: View {
    let contributor: Leaderboard.Contributor

    var body: some View {
        if contributor.attribution.kind == "user" {
            NavigationLink(value: ProfileLink(contributor.name)) {
                LeaderboardRow(contributor: contributor)
            }
            .buttonStyle(.plain)
        } else {
            LeaderboardRow(contributor: contributor)
        }
    }
}
