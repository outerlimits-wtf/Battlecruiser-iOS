import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// One board, in the server's order: full-width hero card for #1, side-by-side
/// 2-up podium cards for #2 and #3, and clean full-width cards for #4+ so pub
/// names never truncate.
struct BoardPage: View {
    let info: BoardInfo
    let onOpenPub: (PubLink) -> Void
    @State private var remote: RemoteValue<Board>

    init(source: any CommunitySource, info: BoardInfo, location: Coordinate?, onOpenPub: @escaping (PubLink) -> Void) {
        self.info = info
        self.onOpenPub = onOpenPub
        _remote = State(initialValue: RemoteValue { try await source.fetchBoard(info.key, near: location) })
    }

    var body: some View {
        LoadableContent(remote: remote) { board in
            if board.entries.isEmpty {
                StateView(.empty(emoji: board.board.emoji, title: board.empty.title, body: board.empty.body))
            } else {
                VStack(alignment: .leading, spacing: Metrics.m) {
                    if let first = board.entries.first {
                        heroCard(first)
                    }

                    let podium = Array(board.entries.dropFirst().prefix(2))
                    if !podium.isEmpty {
                        HStack(alignment: .top, spacing: Metrics.m) {
                            ForEach(podium) { entry in
                                podiumCard(entry)
                            }
                        }
                    }

                    let rest = Array(board.entries.dropFirst(3))
                    if !rest.isEmpty {
                        LazyVStack(spacing: Metrics.s) {
                            ForEach(rest) { entry in
                                Button {
                                    Haptics.tap()
                                    onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name))
                                } label: {
                                    BoardRow(entry: entry)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.top, Metrics.xs)
                    }

                    BoardNote(note: board.board.note, excluded: board.excluded?.reason)
                        .padding(.top, Metrics.xs)
                }
                .padding(Metrics.l)
            }
        }
        .navigationTitle(info.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func heroCard(_ entry: Board.Entry) -> some View {
        Button {
            Haptics.tap()
            onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name))
        } label: {
            Color.clear
                .frame(height: 192)
                .overlay {
                    PubPhoto(entry.pub.photo, name: entry.pub.name, emoji: entry.pub.amenity.symbol.emoji)
                }
                .overlay {
                    LinearGradient(
                        colors: [.black.opacity(0.05), .black.opacity(0.25), .black.opacity(0.82)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .overlay(alignment: .topLeading) {
                    Text("#1 · \(info.title)")
                        .font(Typography.micro.weight(.bold))
                        .foregroundStyle(Palette.onBeer)
                        .padding(.horizontal, Metrics.s + 2)
                        .padding(.vertical, 5)
                        .background(Palette.beer, in: Capsule())
                        .padding(Metrics.m)
                }
                .overlay(alignment: .bottomLeading) {
                    HStack(alignment: .bottom, spacing: Metrics.m) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(entry.pub.name)
                                .font(Typography.title)
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                            let meta = [entry.pub.area, entry.detail, entry.pub.open.state == .open ? entry.pub.open.label : nil]
                                .compactMap { $0 }
                                .filter { !$0.isEmpty }
                                .joined(separator: " · ")
                            if !meta.isEmpty {
                                Text(meta)
                                    .font(Typography.secondary)
                                    .foregroundStyle(.white.opacity(0.88))
                                    .lineLimit(1)
                            }
                        }
                        Spacer(minLength: Metrics.s)
                        Text(entry.value)
                            .font(Typography.title.monospacedDigit())
                            .foregroundStyle(.white)
                            .fixedSize()
                    }
                    .padding(Metrics.l)
                }
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Number 1, \(entry.pub.name), \(entry.value)")
    }

    private func podiumCard(_ entry: Board.Entry) -> some View {
        Button {
            Haptics.tap()
            onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name))
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                Color.clear
                    .frame(height: 110)
                    .overlay {
                        PubPhoto(entry.pub.photo, name: entry.pub.name, emoji: entry.pub.amenity.symbol.emoji)
                    }
                    .clipped()
                    .overlay(alignment: .topLeading) {
                        Text("#\(entry.rank)")
                            .font(Typography.micro.weight(.bold).monospacedDigit())
                            .foregroundStyle(Palette.ink)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.ultraThinMaterial, in: Capsule())
                            .padding(Metrics.s)
                    }
                    .overlay(alignment: .topTrailing) {
                        Text(entry.value)
                            .font(Typography.secondary.weight(.bold).monospacedDigit())
                            .foregroundStyle(Palette.ink)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Palette.surface.opacity(0.94), in: Capsule())
                            .padding(Metrics.s)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.pub.name)
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    let subtitle = [entry.pub.area, entry.detail]
                        .compactMap { $0 }
                        .filter { !$0.isEmpty }
                        .joined(separator: " · ")
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(Typography.micro)
                            .foregroundStyle(Palette.inkMuted)
                            .lineLimit(1)
                    }

                    HoursPill(entry.pub.open)
                        .font(Typography.micro)
                        .lineLimit(1)
                }
                .padding(Metrics.m)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Palette.surfaceSunken, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Number \(entry.rank), \(entry.pub.name), \(entry.value)")
    }
}
