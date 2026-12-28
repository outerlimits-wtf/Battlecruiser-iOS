import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// One saved list's pubs inside a clean rounded surface card; Been here leads
/// with the London coverage card.
struct SavedPubsList: View {
    let remote: RemoteValue<SavedPubs>
    let list: SavedList
    let onOpenPub: (String, String) -> Void

    var body: some View {
        Group {
            if let saved = remote.value {
                VStack(alignment: .leading, spacing: Metrics.l) {
                    if let coverage = saved.coverage, list == .visited {
                        CoverageCard(coverage)
                    }
                    if saved.pubs.isEmpty {
                        empty
                    } else {
                        summaryLine(saved.pubs)
                        LazyVStack(spacing: 0) {
                            ForEach(saved.pubs) { pub in
                                Button { onOpenPub(pub.id, pub.name) } label: {
                                    PubCard(pub, isVisited: list == .visited)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Palette.surfaceSunken, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            } else if let error = remote.state.error {
                StateView(.error(message: error.userMessage, retry: { Task { await remote.load() } }))
            } else {
                StateView(.loading())
            }
        }
        .task { if remote.value == nil { await remote.load() } }
    }

    private func summaryLine(_ pubs: [PubSummary]) -> some View {
        let openCount = pubs.filter { $0.open.state == .open }.count
        return HStack(spacing: Metrics.s) {
            SectionHeader("\(pubs.count) \(pubs.count == 1 ? "pub" : "pubs")")
            if openCount > 0 {
                Text("· \(openCount) open")
                    .font(Typography.sectionHeader)
                    .foregroundStyle(Palette.good)
            }
            Spacer()
        }
    }

    private var empty: some View {
        list == .watchlist
            ? StateView(.empty(emoji: "🔖", title: "Nothing saved yet", body: "Open any pub and tap Save. Open ones float to the top here."))
            : StateView(.empty(emoji: "✅", title: "Nowhere ticked off yet", body: "Open a pub you've drunk in and tap Been here."))
    }
}
