import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// One board, in the server's order: image-forward hero card for #1 and a clean
/// rounded card for ranks #2+.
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
                VStack(alignment: .leading, spacing: Metrics.l) {
                    if let first = board.entries.first {
                        heroCard(first)
                    }
                    let rest = Array(board.entries.dropFirst())
                    if !rest.isEmpty {
                        LazyVStack(spacing: 0) {
                            ForEach(rest) { entry in
                                Button { onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name)) } label: {
                                    BoardRow(entry: entry)
                                }
                                .buttonStyle(.plain)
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
                    BoardNote(note: board.board.note, excluded: board.excluded?.reason)
                }
                .padding(Metrics.l)
            }
        }
        .navigationTitle(info.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func heroCard(_ entry: Board.Entry) -> some View {
        Button { onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name)) } label: {
            Color.clear
                .frame(height: 188)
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
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.pub.name)
                                .font(Typography.title)
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                            if let subtitle = [entry.detail, entry.pub.distance?.label].compactMap({ $0 }).joined(separator: " · ") as String?, !subtitle.isEmpty {
                                Text(subtitle)
                                    .font(Typography.secondary)
                                    .foregroundStyle(.white.opacity(0.85))
                                    .lineLimit(1)
                            }
                        }
                        Spacer(minLength: Metrics.s)
                        Text(entry.value)
                            .font(Typography.title.monospacedDigit())
                            .foregroundStyle(.white)
                    }
                    .padding(Metrics.l)
                }
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Number 1, \(entry.pub.name), \(entry.value)")
    }
}
