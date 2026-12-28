import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import PubDBModels

private enum MeDestination: Hashable {
    case appIcon
    case levels
    case about
}

/// The Me tab: custom compact header, account card, push toggles, appearance &
/// beer-mat icon picker, and info.
public struct MeScreen: View {
    private let session: SessionModel
    private let profileDestination: (ProfileLink) -> AnyView
    private let notifications: NotificationsModel?
    private let meta: Meta?
    private let popToRootTrigger: Int
    @State private var path = NavigationPath()
    @AppStorage(ThemePreference.storageKey) private var theme: ThemePreference = .system

    public init(
        session: SessionModel,
        notifications: NotificationsModel? = nil,
        meta: Meta? = nil,
        profileDestination: @escaping (ProfileLink) -> AnyView,
        popToRootTrigger: Int = 0
    ) {
        self.session = session
        self.notifications = notifications
        self.meta = meta
        self.profileDestination = profileDestination
        self.popToRootTrigger = popToRootTrigger
    }

    public var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.xl) {
                    Text("Me")
                        .font(.title.bold())
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    AccountBlock(session: session, handleRules: meta?.limits.username, onOpenProfile: { path.append(ProfileLink($0)) })
                    if let notifications, session.isSignedIn {
                        PushSettings(model: notifications)
                            .padding(Metrics.l)
                            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Palette.surfaceSunken, lineWidth: 1)
                            )
                    }
                    VStack(alignment: .leading, spacing: Metrics.m) {
                        SectionHeader("Appearance")
                        Picker("Appearance", selection: $theme) {
                            ForEach(ThemePreference.allCases) { Text($0.label).tag($0) }
                        }
                        .pickerStyle(.segmented)
                        NavigationLink(value: MeDestination.appIcon) {
                            MenuRow(emoji: "🎨", title: "App icon", blurb: "Pick your beer mat")
                        }
                        .buttonStyle(.plain)
                    }
                    VStack(alignment: .leading, spacing: Metrics.s) {
                        SectionHeader("More")
                        if let levels = meta?.levels, !levels.isEmpty {
                            NavigationLink(value: MeDestination.levels) {
                                MenuRow(emoji: "🏅", title: "Levels", blurb: "From walk-in to part of the furniture")
                            }
                            .buttonStyle(.plain)
                        }
                        NavigationLink(value: MeDestination.about) {
                            MenuRow(emoji: "ℹ️", title: "About", blurb: "What this thing is")
                        }
                        .buttonStyle(.plain)
                    }
                    Text("PubDB · © OpenStreetMap contributors, ODbL")
                        .font(Typography.micro)
                        .foregroundStyle(Palette.inkFaint)
                }
                .padding(.horizontal, Metrics.l)
                .padding(.top, Metrics.s)
                .padding(.bottom, 100)
            }
            .background(Palette.canvas)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ProfileLink.self, destination: profileDestination)
            .navigationDestination(for: MeDestination.self) { dest in
                switch dest {
                case .appIcon:
                    AppIconPage()
                case .levels:
                    LevelsPage(levels: meta?.levels ?? [], rules: meta?.xpRules ?? [])
                case .about:
                    AboutPage()
                }
            }
        }
        .onChange(of: popToRootTrigger) {
            if !path.isEmpty { path = NavigationPath() }
        }
    }
}
