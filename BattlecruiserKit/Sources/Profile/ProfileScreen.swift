import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import PubDBModels

/// Someone's page, as the web's: who they are, follow, what they've done,
/// how much of London they've drunk in, their reviews and their pubs.
public struct ProfileScreen: View {
    private let source: any ProfileSource
    private let session: SessionModel
    private let onOpenPub: (String, String) -> Void
    @State private var remote: RemoteValue<Profile>
    @State private var tab = ProfileTab.reviews
    @State private var signInPrompt: SignInPrompt?
    @State private var showingFollows = false
    @State private var coverageBoardArea: CoverageBoardTarget?
    @State private var presentedProfile: ProfileLink?

    private struct CoverageBoardTarget: Identifiable {
        let area: String?
        var id: String { area ?? "london" }
    }

    /// - Parameters:
    ///   - session: The current account session (signed-out visitors see Follow
    ///     and get an inline sign-in prompt on tap).
    ///   - onOpenPub: Open a pub by id and name.
    public init(username: String, source: any ProfileSource, session: SessionModel, onOpenPub: @escaping (String, String) -> Void) {
        self.source = source
        self.session = session
        self.onOpenPub = onOpenPub
        _remote = State(initialValue: RemoteValue { try await source.fetchProfile(username) })
    }

    public var body: some View {
        ScrollView {
            if let profile = remote.value {
                VStack(alignment: .leading, spacing: Metrics.l) {
                    ProfileHeader(
                        profile: profile,
                        source: source,
                        canFollow: session.isSignedIn && !profile.isSelf,
                        onRequireSignIn: !session.isSignedIn && session.offersSignIn && !profile.isSelf ? {
                            signInPrompt = SignInPrompt(
                                title: "Follow \(profile.user.label)",
                                message: "Sign in to follow \(profile.user.label) and keep up with their pub reviews."
                            ) {
                                followAfterSignIn(username: profile.user.username)
                            }
                        } : nil,
                        onOpenFollows: { showingFollows = true }
                    )
                    StatTiles(stats: profile.stats)
                    if let coverage = profile.coverage, profile.stats.visited > 0 {
                        CoverageCard(coverage) { area in
                            coverageBoardArea = CoverageBoardTarget(area: area)
                        }
                    }
                    Picker("Show", selection: $tab) {
                        Text("Reviews (\(profile.stats.reviews))").tag(ProfileTab.reviews)
                        Text("Been here (\(profile.stats.visited))").tag(ProfileTab.visited)
                    }
                    .pickerStyle(.segmented)
                    ProfileTabContent(profile: profile, tab: tab, onOpenPub: onOpenPub)
                }
                .padding(Metrics.l)
                .padding(.bottom, 80)
            } else if let error = remote.state.error {
                StateView(.error(message: error.userMessage, retry: { Task { await remote.load() } }))
            } else {
                StateView(.loading(rows: 3))
            }
        }
        .background(Palette.canvas)
        .navigationTitle(remote.value?.user.label ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $signInPrompt) { prompt in
            SignInPromptSheet(prompt: prompt, session: session)
        }
        .sheet(isPresented: $showingFollows) {
            if let profile = remote.value {
                FollowsSheet(username: profile.user.username, label: profile.user.label, source: source) { picked in
                    showingFollows = false
                    presentedProfile = ProfileLink(picked)
                }
            }
        }
        .sheet(item: $coverageBoardArea) { target in
            NavigationStack {
                CoverageLeaderboardView(
                    area: target.area,
                    load: { try await source.fetchCoverageLeaderboard(area: target.area) },
                    onSelectUsername: { picked in
                        coverageBoardArea = nil
                        presentedProfile = ProfileLink(picked)
                    }
                )
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { coverageBoardArea = nil }
                            .foregroundStyle(Palette.ink)
                    }
                }
            }
        }
        .sheet(item: $presentedProfile) { link in
            NavigationStack {
                ProfileScreen(username: link.username, source: source, session: session, onOpenPub: onOpenPub)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { presentedProfile = nil }
                                .foregroundStyle(Palette.ink)
                        }
                    }
            }
        }
        .task { if remote.value == nil { await remote.load() } }
        .refreshable { await remote.load() }
    }

    /// After signing in from the Follow prompt, reload to check whether this is
    /// their own page or someone they already follow, then follow if not.
    private func followAfterSignIn(username: String) {
        Task {
            await remote.load()
            guard let profile = remote.value, !profile.isSelf, !profile.isFollowing else { return }
            _ = try? await source.setFollowing(username, true)
            await remote.load()
        }
    }
}
