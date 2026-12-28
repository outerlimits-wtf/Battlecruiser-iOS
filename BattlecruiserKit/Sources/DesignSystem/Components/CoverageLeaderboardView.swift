import SwiftUI
import PubDBModels

/// Ranked drinkers by pubs visited in London (when `area` is nil) or one postcode district.
public struct CoverageLeaderboardView: View {
    private let area: String?
    private let load: @Sendable () async throws -> CoverageLeaderboard
    private let onSelectUsername: ((String) -> Void)?

    @State private var board: CoverageLeaderboard?
    @State private var errorMessage: String?
    @State private var isLoading = false

    public init(
        area: String?,
        load: @escaping @Sendable () async throws -> CoverageLeaderboard,
        onSelectUsername: ((String) -> Void)? = nil
    ) {
        self.area = area
        self.load = load
        self.onSelectUsername = onSelectUsername
    }

    private var title: String {
        area.map { "\($0) leaderboard" } ?? "London pub coverage"
    }

    public var body: some View {
        ScrollView {
            if let board {
                if board.entries.isEmpty {
                    StateView(.empty(emoji: "🗺️", title: "Nobody on the board yet", body: "Tick off pubs you've visited to claim the top spot."))
                        .padding(.top, Metrics.xl)
                } else {
                    VStack(alignment: .leading, spacing: Metrics.m) {
                        Text("\(board.total) pubs in \(area ?? "London")")
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkMuted)
                        LazyVStack(spacing: 0) {
                            ForEach(board.entries) { entry in
                                row(entry)
                                    .overlay(alignment: .bottom) {
                                        Rectangle().fill(Palette.surfaceSunken).frame(height: 1)
                                    }
                            }
                        }
                        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Palette.surfaceSunken, lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .padding(Metrics.l)
                }
            } else if let errorMessage {
                StateView(.error(message: errorMessage, retry: { Task { await fetch() } }))
                    .padding(.top, Metrics.xl)
            } else {
                StateView(.loading())
                    .padding(.top, Metrics.xl)
            }
        }
        .background(Palette.canvas)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .task { if board == nil { await fetch() } }
        .refreshable { await fetch() }
    }

    @ViewBuilder
    private func row(_ entry: CoverageLeaderboard.Entry) -> some View {
        let content = HStack(spacing: Metrics.m) {
            RankBadge(entry.rank)
            Avatar(url: entry.avatarURL, name: entry.label, size: .sm)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.label)
                    .font(Typography.rowTitle)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Text("\(entry.visited) / \(entry.total) pubs")
                    .font(Typography.secondary.monospacedDigit())
                    .foregroundStyle(Palette.inkMuted)
            }
            Spacer()
            Text(entry.percentLabel ?? "\(entry.percent.formatted())%")
                .font(Typography.rowTitle.monospacedDigit())
                .foregroundStyle(entry.rank == 1 ? Palette.beer : Palette.ink)
        }
        .padding(.horizontal, Metrics.l)
        .padding(.vertical, Metrics.m)
        .contentShape(Rectangle())

        if let onSelectUsername {
            Button { onSelectUsername(entry.username) } label: { content }
                .buttonStyle(.plain)
        } else {
            content
        }
    }

    private func fetch() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            board = try await load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
