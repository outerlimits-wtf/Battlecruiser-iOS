import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// "Leaderboard": top-3 podium card followed by the full ranked table inside a
/// clean rounded surface card.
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
                VStack(alignment: .leading, spacing: Metrics.l) {
                    LazyVStack(spacing: 0) {
                        ForEach(board.contributors) { person in
                            LeaderboardLink(contributor: person)
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(Palette.surfaceSunken).frame(height: 1)
                                }
                        }
                    }
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Palette.surfaceSunken, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    LeaderboardFooter(board: board)
                }
                .padding(Metrics.l)
            }
        }
        .navigationTitle("Leaderboard")
        .navigationBarTitleDisplayMode(.inline)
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
