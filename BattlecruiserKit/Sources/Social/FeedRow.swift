import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// Compact, full-width activity row: reviews lead with score + quote, Guinness
/// prices lead with a £ pill, and consecutive fact edits collapse into one
/// expandable line instead of looking like a database log.
struct FeedRow: View {
    let item: FeedItem
    let onOpenPub: (PubLink) -> Void

    @State private var isExpanded = false
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            switch item {
            case .review(let entry):
                reviewRow(entry)
            case .guinness(let entry):
                guinnessRow(entry)
            case .details(let entries):
                if entries.count == 1, let single = entries.first {
                    singleDetailRow(single)
                } else {
                    groupedDetailsRow(entries)
                }
            }
        }
        .padding(.horizontal, Metrics.l)
        .padding(.vertical, Metrics.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.surfaceSunken).frame(height: 1)
        }
    }

    private func reviewRow(_ entry: FeedEntry) -> some View {
        VStack(alignment: .leading, spacing: Metrics.s) {
            HStack(alignment: .center, spacing: Metrics.m) {
                avatarLink(for: entry)
                Button { onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name)) } label: {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(entry.pub.name)
                            .font(Typography.rowTitle)
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                        Text("\(entry.attribution.label) · \(entry.agoLabel)")
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkMuted)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if let rating = entry.rating {
                    HStack(spacing: 3) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Palette.beerBright)
                        Text("\(rating)/10")
                            .font(Typography.secondary.weight(.semibold).monospacedDigit())
                            .foregroundStyle(Palette.ink)
                    }
                    .padding(.horizontal, Metrics.s)
                    .padding(.vertical, 4)
                    .background(Palette.surfaceSunken, in: Capsule())
                }
            }
            if let body = entry.body, !body.isEmpty {
                Button { onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name)) } label: {
                    Text("“\(body)”")
                        .font(Typography.body)
                        .foregroundStyle(Palette.inkMuted)
                        .lineLimit(size.isAccessibilitySize ? nil : 2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func guinnessRow(_ entry: FeedEntry) -> some View {
        HStack(alignment: .center, spacing: Metrics.m) {
            avatarLink(for: entry)
            Button { onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name)) } label: {
                VStack(alignment: .leading, spacing: 1) {
                    Text(entry.pub.name)
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                    Text("\(entry.attribution.label) · Guinness · \(entry.agoLabel)")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if let value = entry.displayValue {
                HStack(spacing: 5) {
                    Image(uiImage: BrandImage.guinness)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 11, height: 16)
                        .accessibilityHidden(true)
                    Text(value)
                        .font(Typography.body.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Palette.beer)
                }
                .padding(.horizontal, Metrics.s + 2)
                .padding(.vertical, 5)
                .background(Palette.beerSoft, in: Capsule())
            }
        }
    }

    private func singleDetailRow(_ entry: FeedEntry) -> some View {
        Button { onOpenPub(PubLink(id: entry.pub.id, name: entry.pub.name)) } label: {
            HStack(alignment: .firstTextBaseline, spacing: Metrics.s) {
                summaryText(
                    actor: entry.attribution.label,
                    action: detailPhrase(entry),
                    pub: entry.pub.name
                )
                .font(Typography.body)
                .lineLimit(size.isAccessibilitySize ? nil : 2)
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(entry.agoLabel)
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkFaint)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func groupedDetailsRow(_ entries: [FeedEntry]) -> some View {
        guard let first = entries.first else { return AnyView(EmptyView()) }
        return AnyView(
            VStack(alignment: .leading, spacing: Metrics.s) {
                Button {
                    if reduceMotion {
                        isExpanded.toggle()
                    } else {
                        withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
                    }
                } label: {
                    HStack(alignment: .center, spacing: Metrics.s) {
                        (
                            Text(first.attribution.label).fontWeight(.semibold).foregroundStyle(Palette.ink)
                            + Text(" updated ").foregroundStyle(Palette.inkMuted)
                            + Text("\(entries.count) details").fontWeight(.semibold).foregroundStyle(Palette.beer)
                            + Text(" at ").foregroundStyle(Palette.inkMuted)
                            + Text(first.pub.name).fontWeight(.semibold).foregroundStyle(Palette.ink)
                        )
                        .font(Typography.body)
                        .lineLimit(size.isAccessibilitySize ? nil : 2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(first.agoLabel)
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkFaint)
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(Typography.micro.weight(.semibold))
                            .foregroundStyle(Palette.inkFaint)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(isExpanded ? "Hides updated details" : "Shows all \(entries.count) updated details")

                if isExpanded {
                    VStack(alignment: .leading, spacing: Metrics.xs) {
                        LazyVGrid(
                            columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)],
                            alignment: .leading,
                            spacing: Metrics.xs
                        ) {
                            ForEach(entries) { entry in
                                Text(entry.displayValue ?? entry.fieldLabel ?? "Updated")
                                    .font(Typography.secondary)
                                    .foregroundStyle(Palette.ink)
                            }
                        }
                        .padding(Metrics.m)
                        .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 10))
                        Button {
                            onOpenPub(PubLink(id: first.pub.id, name: first.pub.name))
                        } label: {
                            HStack(spacing: 4) {
                                Text("View \(first.pub.name)")
                                Image(systemName: "chevron.right").font(.caption2.weight(.semibold))
                            }
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(Palette.beer)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 2)
                    }
                }
            }
        )
    }

    @ViewBuilder
    private func avatarLink(for entry: FeedEntry) -> some View {
        let avatar = Avatar(url: entry.avatarURL, name: entry.attribution.label, size: .sm)
        if let link = ProfileLink(entry.attribution) {
            NavigationLink(value: link) { avatar }
                .buttonStyle(.plain)
                .accessibilityLabel("Show \(entry.attribution.label)'s profile")
        } else {
            avatar
        }
    }

    private func summaryText(actor: String, action: String, pub: String) -> Text {
        Text(actor).fontWeight(.semibold).foregroundStyle(Palette.ink)
            + Text(" \(action) at ").foregroundStyle(Palette.inkMuted)
            + Text(pub).fontWeight(.semibold).foregroundStyle(Palette.ink)
    }

    private func detailPhrase(_ entry: FeedEntry) -> String {
        if let label = entry.fieldLabel, label.localizedCaseInsensitiveContains("hours") {
            return "updated opening hours"
        }
        if let value = entry.displayValue, !value.isEmpty, value.count <= 28, !value.contains(";") {
            return "updated \(value)"
        }
        if let label = entry.fieldLabel, !label.isEmpty {
            return "updated \(label.lowercased())"
        }
        return "updated details"
    }
}
