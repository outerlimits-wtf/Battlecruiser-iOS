import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// "Latest updates": facts and reviews as they arrive. Signed in, the people
/// you follow too.
struct ActivityFeed: View {
    let notifications: NotificationsModel?
    let isSignedIn: Bool
    let onOpenPub: (PubLink) -> Void

    @State private var following = false
    @State private var everyone: RemoteValue<Feed>
    @State private var followed: RemoteValue<Feed>

    init(source: any CommunitySource, isSignedIn: Bool, notifications: NotificationsModel?, onOpenPub: @escaping (PubLink) -> Void) {
        self.notifications = notifications
        self.isSignedIn = isSignedIn
        self.onOpenPub = onOpenPub
        _everyone = State(initialValue: RemoteValue { try await source.fetchFeed(following: false) })
        _followed = State(initialValue: RemoteValue { try await source.fetchFeed(following: true) })
    }


    var body: some View {
        let remote = following ? followed : everyone
        ScrollView {
            VStack(spacing: Metrics.m) {
                SocialShortcuts()
                if let notifications {
                    NotificationsPreview(model: notifications)
                }
                if isSignedIn {
                    Picker("Activity", selection: $following) {
                        Text("Everyone").tag(false)
                        Text("Following").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityHint("Filters updates by who posted them")
                }
            }
            .padding(Metrics.l)

            FeedRows(remote: remote, following: following, onOpenPub: onOpenPub)
        }
        .background(Palette.canvas)
        .task(id: following) {
            if remote.value == nil { await remote.load() }
        }
        .task { await notifications?.load() }
        .refreshable {
            await remote.load()
            await notifications?.load()
        }
    }
}
