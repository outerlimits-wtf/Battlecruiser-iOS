import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// Image-forward Boards showcase: Best & Worst side-by-side photo cards plus
/// sleek full-width Cheapest pint and Priciest pint cards right below.
struct BoardsShowcase: View {
    let boards: [BoardInfo]
    let loaded: [String: Board]
    let coverageLeader: CoverageLeaderboard.Entry?

    private var featured: [BoardInfo] {
        let preferred = ["top_rated", "worst_rated", "cheapest", "most_expensive"]
        var picked: [BoardInfo] = preferred.compactMap { key in
            boards.first { $0.key == key }
        }
        for board in boards where picked.count < 4 && !picked.contains(where: { $0.key == board.key }) {
            picked.append(board)
        }
        return picked
    }

    var body: some View {
        if !boards.isEmpty {
            VStack(alignment: .leading, spacing: Metrics.m) {
                HStack(alignment: .firstTextBaseline) {
                    SectionHeader("London boards")
                    Spacer()
                    NavigationLink(value: SocialRoute.boards) {
                        HStack(spacing: 3) {
                            Text("All boards")
                            Image(systemName: "chevron.right").font(.caption2.weight(.semibold))
                        }
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(Palette.beer)
                    }
                    .buttonStyle(.plain)
                }

                if featured.count >= 2 {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: Metrics.m),
                            GridItem(.flexible(), spacing: Metrics.m),
                        ],
                        spacing: Metrics.m
                    ) {
                        photoCard(featured[0], leader: loaded[featured[0].key]?.entries.first)
                        photoCard(featured[1], leader: loaded[featured[1].key]?.entries.first)
                    }
                    ForEach(featured.dropFirst(2)) { board in
                        wideBoardCard(board, leader: loaded[board.key]?.entries.first)
                    }
                    londonCoverageCard
                } else if let first = featured.first {
                    wideBoardCard(first, leader: loaded[first.key]?.entries.first)
                    londonCoverageCard
                }
            }
        }
    }

    private var londonCoverageCard: some View {
        NavigationLink(value: SocialRoute.coverageLeaderboard(nil)) {
            HStack(spacing: Metrics.m) {
                if let leader = coverageLeader {
                    Avatar(url: leader.avatarURL, name: leader.label, size: .md)
                        .frame(width: 52, height: 52)
                } else {
                    Image(systemName: "map.fill")
                        .font(.title3)
                        .foregroundStyle(Palette.good)
                        .frame(width: 52, height: 52)
                        .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 11))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("London pub coverage")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                    Text(coverageLeader.map { "\($0.label) · \($0.visited) / \($0.total) pubs" } ?? "Most London pubs ticked off")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: Metrics.s)
                if let leader = coverageLeader {
                    Text(leader.percentLabel ?? "\(leader.percent.formatted())%")
                        .font(Typography.rowTitle.monospacedDigit())
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, Metrics.s + 2)
                        .padding(.vertical, 5)
                        .background(Palette.surfaceSunken, in: Capsule())
                }
                Image(systemName: "chevron.right")
                    .font(Typography.micro.weight(.semibold))
                    .foregroundStyle(Palette.inkFaint)
            }
            .padding(Metrics.m)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Palette.surfaceSunken, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("London pub coverage leaderboard")
    }

    private func photoCard(_ info: BoardInfo, leader: Board.Entry?) -> some View {
        NavigationLink(value: SocialRoute.board(info)) {
            Color.clear
                .frame(height: 152)
                .overlay {
                    if let pub = leader?.pub {
                        PubPhoto(pub.photo, name: pub.name, emoji: pub.amenity.symbol.emoji)
                    } else {
                        Palette.surfaceSunken
                    }
                }
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.05), .black.opacity(0.25), .black.opacity(0.80)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 4) {
                        if info.key == "top_rated" {
                            Image(systemName: "star.fill")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Palette.beerBright)
                        } else {
                            Text(info.emoji)
                        }
                        Text(info.title)
                    }
                    .font(Typography.micro.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.horizontal, Metrics.s)
                    .padding(.vertical, 4)
                    .background(.black.opacity(0.48), in: Capsule())
                    .padding(Metrics.m)
                }
                .overlay(alignment: .bottomLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        if let value = leader?.value {
                            Text(value)
                                .font(Typography.rowTitle.monospacedDigit())
                                .foregroundStyle(.white)
                                .lineLimit(1)
                        }
                        Text(leader?.pub.name ?? info.blurb)
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .lineLimit(1)
                    }
                    .padding(Metrics.m)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(info.title). \(leader.map { "\($0.pub.name), \($0.value)" } ?? info.blurb)")
    }

    private func wideBoardCard(_ info: BoardInfo, leader: Board.Entry?) -> some View {
        NavigationLink(value: SocialRoute.board(info)) {
            HStack(spacing: Metrics.m) {
                if let pub = leader?.pub {
                    PubPhoto(pub.photo, name: pub.name, emoji: pub.amenity.symbol.emoji)
                        .frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 11))
                } else {
                    Text(info.emoji)
                        .font(.title3)
                        .frame(width: 52, height: 52)
                        .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 11))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(info.title)
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                    Text(leader.map { entry in
                        [entry.pub.name, entry.detail].compactMap { $0 }.joined(separator: " · ")
                    } ?? info.blurb)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: Metrics.s)
                if let value = leader?.value {
                    Text(value)
                        .font(Typography.rowTitle.monospacedDigit())
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, Metrics.s + 2)
                        .padding(.vertical, 5)
                        .background(Palette.surfaceSunken, in: Capsule())
                }
                Image(systemName: "chevron.right")
                    .font(Typography.micro.weight(.semibold))
                    .foregroundStyle(Palette.inkFaint)
            }
            .padding(Metrics.m)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Palette.surfaceSunken, lineWidth: 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(info.title). \(leader.map { "\($0.pub.name), \($0.value)" } ?? info.blurb)")
    }
}
