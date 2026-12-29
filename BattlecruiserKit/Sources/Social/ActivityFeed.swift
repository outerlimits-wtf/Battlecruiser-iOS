import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// The Social tab: custom compact header, Leaderboard snippet, image-forward
/// London boards, and the compact grouped Activity feed below.
struct ActivityFeed: View {
    private let source: any CommunitySource
    private let boards: [BoardInfo]
    private let location: Coordinate?
    let notifications: NotificationsModel?
    let session: SessionModel
    let onOpenPub: (PubLink) -> Void

    @State private var following = false
    @State private var everyone: RemoteValue<Feed>
    @State private var followed: RemoteValue<Feed>
    @State private var leaderboard: RemoteValue<Leaderboard>
    @State private var loadedBoards: [String: Board] = [:]
    @State private var londonCoverage: CoverageLeaderboard?
    @State private var signInPrompt: SignInPrompt?

    private var isSignedIn: Bool { session.isSignedIn }

    init(
        source: any CommunitySource,
        boards: [BoardInfo],
        location: Coordinate?,
        session: SessionModel,
        notifications: NotificationsModel?,
        onOpenPub: @escaping (PubLink) -> Void
    ) {
        self.source = source
        self.boards = boards
        self.location = location
        self.session = session
        self.notifications = notifications
        self.onOpenPub = onOpenPub
        _everyone = State(initialValue: RemoteValue { try await source.fetchFeed(following: false) })
        _followed = State(initialValue: RemoteValue { try await source.fetchFeed(following: true) })
        _leaderboard = State(initialValue: RemoteValue { try await source.fetchLeaderboard() })
    }

    var body: some View {
        let remote = following ? followed : everyone
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.xl) {
                header
                if let notifications {
                    NotificationsPreview(model: notifications)
                }
                LeaderboardSnippet(remote: leaderboard, currentUser: session.user)
                BoardsShowcase(boards: boards, loaded: loadedBoards, coverageLeader: londonCoverage?.entries.first)
                VStack(alignment: .leading, spacing: Metrics.m) {
                    HStack(alignment: .center) {
                        SectionHeader("Activity")
                        Spacer()
                        if isSignedIn {
                            HStack(spacing: 4) {
                                scopeButton("Everyone", selected: !following) { following = false }
                                scopeButton("Following", selected: following) { following = true }
                            }
                            .padding(3)
                            .background(Palette.surfaceSunken, in: Capsule())
                        }
                    }
                    FeedRows(remote: remote, following: following, onOpenPub: onOpenPub)
                }
            }
            .padding(.horizontal, Metrics.l)
            .padding(.top, Metrics.s)
            .padding(.bottom, 100)
        }
        .background(Palette.canvas)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $signInPrompt) { prompt in
            SignInPromptSheet(prompt: prompt, session: session)
        }
        .task(id: following) {
            if remote.value == nil { await remote.load() }
        }
        .task {
            async let lb: Void = { if leaderboard.value == nil { await leaderboard.load() } }()
            async let notif: Void = { await notifications?.load() }()
            async let bds: Void = loadFeaturedBoards()
            async let cov: Void = { londonCoverage = try? await source.fetchCoverageLeaderboard(area: nil) }()
            _ = await (lb, notif, bds, cov)
        }
        .refreshable {
            async let feed: Void = remote.load()
            async let lb: Void = leaderboard.load()
            async let notif: Void = { await notifications?.load() }()
            async let bds: Void = loadFeaturedBoards()
            async let cov: Void = { londonCoverage = try? await source.fetchCoverageLeaderboard(area: nil) }()
            _ = await (feed, lb, notif, bds, cov)
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("Social")
                .font(.title.bold())
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let notifications {
                NavigationLink(value: SocialRoute.notifications) {
                    bellIcon(unread: notifications.unread)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(notifications.unread > 0 ? "Notifications, \(notifications.unread) unread" : "Notifications")
            } else {
                Button {
                    signInPrompt = SignInPrompt(
                        title: "Notifications",
                        message: "Sign in to see likes, new followers and activity from people you follow."
                    )
                } label: {
                    bellIcon(unread: 0)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Notifications")
            }
        }
    }

    private func bellIcon(unread: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            Image(systemName: unread > 0 ? "bell.fill" : "bell")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(unread > 0 ? Palette.beer : Palette.ink)
                .frame(width: 38, height: 38)
                .background(Palette.surface, in: Circle())
                .overlay(Circle().stroke(Palette.surfaceSunken, lineWidth: 1))
            if unread > 0 {
                Circle()
                    .fill(Palette.beer)
                    .frame(width: 9, height: 9)
                    .overlay(Circle().stroke(Palette.canvas, lineWidth: 1.5))
                    .offset(x: -4, y: 5)
            }
        }
    }

    private func scopeButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typography.secondary.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? Palette.ink : Palette.inkMuted)
                .padding(.horizontal, Metrics.m)
                .padding(.vertical, 5)
                .background(selected ? Palette.surface : .clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func loadFeaturedBoards() async {
        let preferred = ["top_rated", "worst_rated", "cheapest", "most_expensive"]
        var keys = preferred.filter { key in boards.contains { $0.key == key } }
        for board in boards where keys.count < 4 && !keys.contains(board.key) {
            keys.append(board.key)
        }
        await withTaskGroup(of: (String, Board?).self) { group in
            for key in keys {
                group.addTask { [source, location] in
                    (key, try? await source.fetchBoard(key, near: location))
                }
            }
            for await (key, board) in group {
                if let board { loadedBoards[key] = board }
            }
        }
    }
}
