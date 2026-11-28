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
                    SocialSection(title: "Latest updates") {
                        LatestPage(source: source, isSignedIn: isSignedIn, onOpenPub: onOpenPub)
                    } content: {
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
                    SocialSection(title: "Leaderboard") {
                        LeaderboardPage(source: source)
                    } content: {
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
                            NavigationLink {
                                BoardPage(source: source, info: board, location: location, onOpenPub: onOpenPub)
                            } label: {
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
        }
    }
}
