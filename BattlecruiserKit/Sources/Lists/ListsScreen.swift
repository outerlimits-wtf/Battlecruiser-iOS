import SwiftUI
import Account
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// The Lists tab: the hit list and Been here, as on the web. Signed out, an
/// invitation to sign in right here, since the lists follow the account.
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
            Group {
                if session.isSignedIn {
                    VStack(spacing: 0) {
                        Picker("List", selection: $list) {
                            Text("⭐ Hit list").tag(SavedList.watchlist)
                            Text("✅ Been here").tag(SavedList.visited)
                        }
                        .pickerStyle(.segmented)
                        .padding(Metrics.l)
                        SavedPubsList(remote: list == .watchlist ? hitList : beenHere, list: list, onOpenPub: onOpenPub)
                            .id(list)
                    }
                } else {
                    StateView(.empty(
                        emoji: "⭐",
                        title: "Keep a Hit list & Been here",
                        body: "Save pubs to try and tick off the ones you've been to. They follow your account, so they're on the web too."
                    )) {
                        if session.offersSignIn {
                            VStack(spacing: Metrics.s) {
                                SignInButton(session: session)
                                if let message = session.message {
                                    Text(message)
                                        .font(Typography.secondary)
                                        .foregroundStyle(Palette.bad)
                                }
                                Text("Reading is free. Adding needs a name.")
                                    .font(Typography.secondary)
                                    .foregroundStyle(Palette.inkFaint)
                            }
                            .padding(.top, Metrics.m)
                        }
                    }
                    .frame(maxHeight: .infinity)
                }
            }
            .background(Palette.canvas)
            .navigationTitle("Lists")
        }
    }
}
