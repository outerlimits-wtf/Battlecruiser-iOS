import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

public struct SocialScreen: View {
    private let source: any CommunitySource
    private let boards: [BoardInfo]
    private let session: SessionModel
    private let location: Coordinate?
    private let onOpenPub: (PubLink) -> Void
    private let profileDestination: (ProfileLink) -> AnyView
    /// Signed in: the inbox.
    private let notifications: NotificationsModel?
    public init(
        source: any CommunitySource,
        boards: [BoardInfo],
        session: SessionModel,
        location: Coordinate?,
        onOpenPub: @escaping (PubLink) -> Void,
        profileDestination: @escaping (ProfileLink) -> AnyView,
        notifications: NotificationsModel? = nil
    ) {
        self.source = source
        self.boards = boards
        self.session = session
        self.location = location
        self.onOpenPub = onOpenPub
        self.profileDestination = profileDestination
        self.notifications = session.isSignedIn ? notifications : nil
    }

    public var body: some View {
        NavigationStack {
            ActivityFeed(
                source: source,
                boards: boards,
                location: location,
                session: session,
                notifications: notifications,
                onOpenPub: onOpenPub
            )
            .id(session.isSignedIn)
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
        case .boards:
            ScrollView {
                LazyVStack(spacing: Metrics.m) {
                    if boards.isEmpty {
                        Text("No boards available yet.").font(Typography.body).foregroundStyle(Palette.inkMuted)
                    }
                    ForEach(boards) { board in
                        NavigationLink(value: SocialRoute.board(board)) {
                            MenuRow(emoji: board.emoji, title: board.title, blurb: board.blurb)
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint("Shows the ranked pubs")
                    }
                }
                .padding(Metrics.l)
            }
            .background(Palette.canvas)
            .navigationTitle("Boards")
        case .leaderboard:
            LeaderboardPage(source: source)
        case .board(let board):
            BoardPage(source: source, info: board, location: location, onOpenPub: onOpenPub)
        }
    }
}
