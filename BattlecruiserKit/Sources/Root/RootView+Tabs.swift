import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import Me
import Social
import Lists
import Profile
import PubDBClient
import PubDBModels
import PubDetailFeature
import PubsFeature
import PubsMap
import UserLocation

private enum TabPill {
    static let buttonHeight: CGFloat = 38
    static let padding = Metrics.xs
    static let edgeGap: CGFloat = 22
    static let clearance = edgeGap + buttonHeight + 2 * padding + Metrics.s
}

/// The tab bar and what each tab shows.
extension RootView {
    /// Compact, icon-only floating tab pill: keeps TabView state preservation
    /// while hiding the oversized system tab bar.
    var tabs: some View {
        TabView(selection: $tab) {
            Tab("Map", systemImage: "map", value: RootTab.map) {
                mapTab
                    .toolbar(.hidden, for: .tabBar)
            }
            Tab("Social", systemImage: "person.2", value: RootTab.social) {
                SocialScreen(
                    source: client,
                    boards: meta.meta?.boards ?? [],
                    session: session,
                    location: userCoordinate,
                    onOpenPub: open,
                    profileDestination: profile,
                    notifications: session.isSignedIn ? notifications : nil,
                    popToRootTrigger: tab == .social ? popToRootTrigger : 0
                )
                .toolbar(.hidden, for: .tabBar)
            }
            Tab("Saved", systemImage: "bookmark", value: RootTab.lists) {
                ListsScreen(
                    source: client,
                    session: session,
                    location: userCoordinate,
                    onOpenPub: { id, name in open(PubLink(id: id, name: name)) }
                )
                .id(session.user?.id)
                .toolbar(.hidden, for: .tabBar)
            }
            Tab("Me", systemImage: "person.crop.circle", value: RootTab.me) {
                MeScreen(
                    session: session,
                    notifications: notifications,
                    meta: meta.meta,
                    profileDestination: profile,
                    popToRootTrigger: tab == .me ? popToRootTrigger : 0
                )
                .toolbar(.hidden, for: .tabBar)
            }
        }
        .tint(Palette.beer)
        .environment(\.floatingBarClearance, TabPill.clearance)
        .overlay(alignment: .bottom) {
            compactTabBar
                .padding(.bottom, TabPill.edgeGap)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .ignoresSafeArea(.container, edges: .bottom)
        }
    }

    private var compactTabBar: some View {
        HStack(spacing: 4) {
            compactTabButton(.map, label: "Map", icon: "map", selectedIcon: "map.fill")
            compactTabButton(.social, label: "Social", icon: "person.2", selectedIcon: "person.2.fill", badge: notifications.unread)
            compactTabButton(.lists, label: "Saved", icon: "bookmark", selectedIcon: "bookmark.fill")
            compactTabButton(.me, label: "Me", icon: "person.crop.circle", selectedIcon: "person.crop.circle.fill")
        }
        .padding(TabPill.padding)
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().stroke(Palette.surfaceSunken, lineWidth: 1))
        .elevation(.float)
    }

    private func compactTabButton(_ target: RootTab, label: String, icon: String, selectedIcon: String, badge: Int = 0) -> some View {
        let isSelected = tab == target
        return Button {
            if isSelected {
                Haptics.select()
                if target == .map { detail.deselect() }
                popToRootTrigger += 1
            } else {
                Haptics.tap()
                withAnimation(.easeInOut(duration: 0.16)) { tab = target }
            }
        } label: {
            ZStack(alignment: .topTrailing) {
                Image(systemName: isSelected ? selectedIcon : icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isSelected ? Palette.beer : Palette.inkMuted)
                    .frame(width: 48, height: TabPill.buttonHeight)
                    .background(isSelected ? Palette.surface.opacity(0.9) : .clear, in: Capsule())
                if badge > 0 {
                    Circle()
                        .fill(Palette.beer)
                        .frame(width: 7, height: 7)
                        .offset(x: -10, y: 7)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(badge > 0 ? "\(label), \(badge) unread" : label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    var mapTab: some View {
        PubsMapScreen(
            pubs: pubs,
            pins: pins,
            userCoordinate: userCoordinate,
            isLocationDenied: location.authorization == .denied,
            selectedID: detail.selectedID,
            onSelectPin: select,
            onSelectPub: { pub in detail.select(pub, near: userCoordinate) },
            panel: detail.selectedID == nil ? nil : PubDetailPanel(
                model: detail,
                context: PanelContext(
                    session: session,
                    marks: marks,
                    meta: meta.meta,
                    writer: client,
                    location: userCoordinate,
                    onOpenProfile: { presentedProfile = $0 }
                ),
                onClose: detail.deselect,
                onSelectPub: { pub in detail.select(pub, near: userCoordinate) }
            ),
            meta: meta.meta,
            visitedIDs: marks.visited,
            fetchBrands: { try await client.brands() },
            onAddPub: { centre in
                proposalLocation = centre
                if !session.isSignedIn {
                    proposalPrompt = SignInPrompt(title: "Add a pub", message: "Sign in to suggest a missing venue.")
                }
            },
            onSearch: detail.deselect
        )
        .sheet(item: $proposalPrompt, onDismiss: {
            if !session.isSignedIn { proposalLocation = nil }
        }) { prompt in
            SignInPromptSheet(prompt: prompt, session: session)
        }
        .sheet(isPresented: Binding(
            get: { proposalLocation != nil && proposalPrompt == nil && session.isSignedIn },
            set: { if !$0 { proposalLocation = nil } }
        )) {
            if let proposalLocation {
                AddPubSheet(client: client, centre: proposalLocation)
            }
        }
        .sheet(item: $presentedProfile) { link in
            NavigationStack {
                profile(link)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { presentedProfile = nil }
                        }
                    }
                    .navigationDestination(for: ProfileLink.self, destination: profile)
            }
        }
    }
}
