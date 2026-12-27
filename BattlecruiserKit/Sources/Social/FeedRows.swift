import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

struct FeedRows: View {
    let remote: RemoteValue<Feed>
    let following: Bool
    let onOpenPub: (PubLink) -> Void

    var body: some View {
        if let feed = remote.value {
            if feed.updates.isEmpty {
                if following {
                    StateView(.empty(emoji: "👥", title: "Nobody followed yet", body: "Tap anyone's handle on the Leaderboard or in a pub's reviews to follow them."))
                } else {
                    StateView(.empty(emoji: "🕑", title: "Nothing added yet", body: "The first pint reported or review written lands here straight away."))
                }
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(feed.updates) { entry in
                        FeedRow(entry: entry) {
                            onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name))
                        }
                    }
                }
            }
        } else if let error = remote.state.error {
            StateView(.error(message: error.userMessage, retry: { Task { await remote.load() } }))
        } else {
            StateView(.loading())
        }
    }
}
