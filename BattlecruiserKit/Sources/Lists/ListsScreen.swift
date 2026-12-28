import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// The Saved pubs tab: Hit list and Been here, with a clean custom header and
/// inline sign-in when signed out.
public struct ListsScreen: View {
    private let source: any ListsSource
    private let session: SessionModel
    private let onOpenPub: (String, String) -> Void
    @State private var list = SavedList.watchlist
    @State private var hitList: RemoteValue<SavedPubs>
    @State private var beenHere: RemoteValue<SavedPubs>

    public init(source: any ListsSource, session: SessionModel, location: Coordinate?, onOpenPub: @escaping (String, String) -> Void) {
        self.source = source
        self.session = session
        self.onOpenPub = onOpenPub
        _hitList = State(initialValue: RemoteValue { try await source.fetchSaved(.watchlist, near: location) })
        _beenHere = State(initialValue: RemoteValue { try await source.fetchSaved(.visited, near: location) })
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.xl) {
                    header
                    if session.isSignedIn {
                        SavedPubsList(
                            remote: list == .watchlist ? hitList : beenHere,
                            list: list,
                            onOpenPub: onOpenPub
                        )
                        .id(list)
                    } else {
                        signedOutCard
                    }
                }
                .padding(.horizontal, Metrics.l)
                .padding(.top, Metrics.s)
                .padding(.bottom, 100)
            }
            .background(Palette.canvas)
            .toolbar(.hidden, for: .navigationBar)
            .refreshable {
                guard session.isSignedIn else { return }
                await (list == .watchlist ? hitList : beenHere).load()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            Text("Saved pubs")
                .font(.title.bold())
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            if session.isSignedIn {
                HStack(spacing: 4) {
                    tabPill("Hit list", systemImage: "bookmark.fill", selected: list == .watchlist) {
                        list = .watchlist
                    }
                    tabPill("Been here", systemImage: "checkmark.circle.fill", selected: list == .visited) {
                        list = .visited
                    }
                }
                .padding(4)
                .background(Palette.surfaceSunken, in: Capsule())
            }
        }
    }

    private func tabPill(_ title: String, systemImage: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Typography.body.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? Palette.ink : Palette.inkMuted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(selected ? Palette.surface : .clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var signedOutCard: some View {
        VStack(alignment: .leading, spacing: Metrics.l) {
            VStack(alignment: .leading, spacing: Metrics.m) {
                featureRow(
                    icon: "bookmark.fill",
                    tint: Palette.beer,
                    fill: Palette.beerSoft,
                    title: "Hit list",
                    subtitle: "Save pubs you want to try — open ones float to the top."
                )
                Divider().overlay(Palette.surfaceSunken)
                featureRow(
                    icon: "checkmark.circle.fill",
                    tint: Palette.good,
                    fill: Palette.goodSoft,
                    title: "Been here",
                    subtitle: "Tick off every pub you've drunk in and track your London coverage."
                )
            }
            .padding(Metrics.l)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Palette.surfaceSunken, lineWidth: 1)
            )

            if session.offersSignIn {
                VStack(spacing: Metrics.s) {
                    SignInButton(session: session)
                    if let message = session.message {
                        Text(message)
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.bad)
                    }
                    Text("Follows your account across iPhone and the web.")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkFaint)
                }
            }
        }
    }

    private func featureRow(icon: String, tint: Color, fill: Color, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: Metrics.m) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(fill, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typography.rowTitle)
                    .foregroundStyle(Palette.ink)
                Text(subtitle)
                    .font(Typography.body)
                    .foregroundStyle(Palette.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
