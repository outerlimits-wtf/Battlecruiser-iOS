import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// The Social tab: what people have been adding, who adds the most, and the
/// boards the server offers. The web's menu pages, as a list.
public struct SocialScreen: View {
    private let source: any CommunitySource
    private let boards: [BoardInfo]
    private let isSignedIn: Bool
    private let location: Coordinate?
    private let onOpenPub: (PubLink) -> Void
    private let profileDestination: (ProfileLink) -> AnyView
    /// Signed in: the inbox.
    private let notifications: NotificationsModel?
    /// Everyone's latest updates, for the preview.
    @State private var latest: RemoteValue<Feed>
    /// The leaderboard, for its top three.
    @State private var leaders: RemoteValue<Leaderboard>

    public init(
        source: any CommunitySource,
        boards: [BoardInfo],
        isSignedIn: Bool,
        location: Coordinate?,
        onOpenPub: @escaping (PubLink) -> Void,
        profileDestination: @escaping (ProfileLink) -> AnyView,
        notifications: NotificationsModel? = nil
    ) {
        self.source = source
        self.boards = boards
        self.isSignedIn = isSignedIn
        self.location = location
        self.onOpenPub = onOpenPub
        self.profileDestination = profileDestination
        self.notifications = notifications
        _latest = State(initialValue: RemoteValue { try await source.fetchFeed(following: false) })
        _leaders = State(initialValue: RemoteValue { try await source.fetchLeaderboard() })
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.m) {
                    if let notifications {
                        NotificationsPreview(model: notifications, onOpenPub: onOpenPub)
                    }
                    SocialSection(title: "Latest updates", route: .latest) {
                        RemotePreview(remote: latest, failure: "Couldn't load the latest updates.") { feed in
                            if feed.updates.isEmpty {
                                PreviewNote(text: "Nothing added yet. The first pint reported or review written lands here.")
                            } else {
                                ForEach(feed.updates.prefix(3)) { entry in
                                    FeedRow(entry: entry) {
                                        onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name))
                                    }
                                }
                            }
                        }
                    }
                    SocialSection(title: "Leaderboard", route: .leaderboard) {
                        RemotePreview(remote: leaders, failure: "Couldn't load the leaderboard.") { board in
                            if board.contributors.isEmpty {
                                PreviewNote(text: "Empty. One pint reported and you're top of the table.")
                            } else {
                                ForEach(board.contributors.prefix(3)) { LeaderboardLink(contributor: $0) }
                            }
                        }
                    }
                    if !boards.isEmpty {
                        SectionHeader("Boards").padding(.top, Metrics.m)
                        ForEach(boards) { board in
                            NavigationLink(value: SocialRoute.board(board)) {
                                MenuRow(emoji: board.emoji, title: board.title, blurb: board.blurb)
                            }
                        }
                    }
                }
                .buttonStyle(.plain)
                .padding(Metrics.l)
            }
            .background(Palette.canvas)
            .refreshable {
                await latest.load()
                await leaders.load()
                await notifications?.load()
            }
            .navigationTitle("Social")
            .navigationDestination(for: ProfileLink.self, destination: profileDestination)
            .navigationDestination(for: SocialRoute.self, destination: page)
        }
    }

    @ViewBuilder
    private func page(_ route: SocialRoute) -> some View {
        switch route {
        case .notifications:
            if let notifications {
                NotificationsPage(model: notifications, onOpenPub: onOpenPub)
            }
        case .latest:
            LatestPage(source: source, isSignedIn: isSignedIn, onOpenPub: onOpenPub)
        case .leaderboard:
            LeaderboardPage(source: source)
        case .board(let board):
            BoardPage(source: source, info: board, location: location, onOpenPub: onOpenPub)
        }
    }
}
