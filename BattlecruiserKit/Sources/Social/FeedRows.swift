import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// The grouped activity stream inside a clean rounded surface card.
struct FeedRows: View {
    let remote: RemoteValue<Feed>
    let following: Bool
    let onOpenPub: (PubLink) -> Void

    var body: some View {
        let items = FeedItem.group(remote.value?.updates ?? [])
        if !items.isEmpty {
            LazyVStack(spacing: 0) {
                ForEach(items) { item in
                    FeedRow(item: item, onOpenPub: onOpenPub)
                }
            }
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Palette.surfaceSunken, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        } else if remote.state.isLoading {
            StateView(.loading()).padding(.top, Metrics.l)
        } else if let error = remote.state.error {
            StateView(.error(message: error.userMessage) { Task { await remote.load() } })
        } else {
            StateView(.empty(
                emoji: "🍺",
                title: following ? "Nobody you follow has posted yet." : "Nothing yet.",
                body: following ? "Follow drinkers from their profiles to see their reviews and pint prices here." : nil
            ))
        }
    }
}
