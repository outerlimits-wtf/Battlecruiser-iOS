import SwiftUI
import DesignSystem
import PubDBModels

/// Picture, handle, followers, and Follow / Following (changes at once, put
/// back if the server says no). When signed out, Follow stays visible and asks
/// the visitor to sign in instead.
struct ProfileHeader: View {
    let profile: Profile
    let source: any ProfileSource
    let canFollow: Bool
    let onRequireSignIn: (() -> Void)?
    let onOpenFollows: () -> Void

    @State private var following: Bool?
    @State private var followers: Int?

    var body: some View {
        HStack(alignment: .center, spacing: Metrics.l) {
            Avatar(url: profile.user.avatarURL, name: profile.user.label, size: .lg)
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: Metrics.s) {
                    Text(profile.user.label)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                    if let level = profile.level {
                        LevelBadge(level)
                    }
                }
                HStack(spacing: Metrics.s) {
                    Button(action: onOpenFollows) {
                        Text("\(followerCount) \(followerCount == 1 ? "follower" : "followers") · \(profile.stats.following) following")
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkMuted)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Shows followers and following")
                    if let xp = profile.level?.xpLabel {
                        Text("· \(xp)")
                            .font(Typography.secondary.monospacedDigit())
                            .foregroundStyle(Palette.inkFaint)
                    }
                }
                if canFollow {
                    Button(isFollowing ? "Following" : "Follow") { toggle() }
                        .buttonStyle(ChipStyle(isSelected: !isFollowing))
                } else if let onRequireSignIn {
                    Button("Follow", action: onRequireSignIn)
                        .buttonStyle(ChipStyle(isSelected: true))
                        .accessibilityHint("Sign in to follow")
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var isFollowing: Bool { following ?? profile.isFollowing }
    private var followerCount: Int { followers ?? profile.stats.followers }

    private func toggle() {
        let was = isFollowing
        let count = followerCount
        if was { Haptics.tap() } else { Haptics.medium() }
        following = !was
        followers = count + (was ? -1 : 1)
        Task {
            do {
                let change = try await source.setFollowing(profile.user.username, !was)
                following = change.following
                followers = change.followers
            } catch {
                following = was
                followers = count
            }
        }
    }
}
