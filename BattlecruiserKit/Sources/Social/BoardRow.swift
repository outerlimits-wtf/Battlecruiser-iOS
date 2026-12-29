import SwiftUI
import DesignSystem
import PubDBModels

/// Clean ranked card for #4+ on a board: thumbnail with subtle rank tag,
/// full-width pub name with compact value pill top-right, and area/detail +
/// closing hours neatly on line 2 so pub names never get cut off.
struct BoardRow: View {
    let entry: Board.Entry

    var body: some View {
        HStack(alignment: .center, spacing: Metrics.m) {
            ZStack(alignment: .topLeading) {
                PubPhoto(entry.pub.photo, name: entry.pub.name, emoji: entry.pub.amenity.symbol.emoji, size: .thumbnail)
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 11))
                Text("\(entry.rank)")
                    .font(.system(size: 10, weight: .bold).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Palette.surface.opacity(0.92), in: Capsule())
                    .padding(4)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: Metrics.s) {
                    Text(entry.pub.name)
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Metrics.xs)
                    Text(entry.value)
                        .font(Typography.secondary.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Palette.surfaceSunken, in: Capsule())
                        .fixedSize()
                }

                HStack(spacing: Metrics.s) {
                    let meta = [entry.pub.area, entry.detail]
                        .compactMap { $0 }
                        .filter { !$0.isEmpty }
                        .joined(separator: " · ")
                    if !meta.isEmpty {
                        Text(meta)
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkMuted)
                            .lineLimit(1)
                    }
                    Spacer(minLength: Metrics.xs)
                    HoursPill(entry.pub.open)
                        .font(Typography.micro)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
        }
        .padding(.horizontal, Metrics.m)
        .padding(.vertical, Metrics.m)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Palette.surfaceSunken, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Shows the pub")
    }
}
