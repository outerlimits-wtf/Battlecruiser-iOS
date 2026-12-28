import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

/// The top of the sheet when it holds the list, visible even at peek: the
/// server's `headerLabel` ("35 pubs · 12 open", the open part in green), then
/// its `scopeLabel` (S1).
struct ResultsHeader: View {
    let count: Int
    /// The server's lines; nil from an older server (then a plain count).
    let summary: PubList.Summary?
    /// For the plain count only: pubs, bars or places.
    var noun: (one: String, many: String) = ("pub", "pubs")
    let isLoading: Bool
    let knowsLocation: Bool
    /// Searching or "everywhere": the list isn't limited to the map.
    let isEverywhere: Bool
    let onTurnOffEverywhere: (() -> Void)?
    @Binding var sort: String?
    let sortOptions: [SortOption]
    var hasActiveFilters: Bool = false
    let onOpenFilters: () -> Void

    private var currentSortLabel: String {
        if sort == nil { return "Open now" }
        let label = sortOptions.first { $0.key == sort }?.label ?? "Open now"
        return label == "Open first" ? "Open now" : label
    }

    var body: some View {
        HStack(alignment: .center, spacing: Metrics.s) {
            lines
            Spacer(minLength: Metrics.s)
            if let onTurnOffEverywhere {
                Button("🌍 Everywhere ✕", action: onTurnOffEverywhere)
                    .buttonStyle(ChipStyle(isSelected: true))
                    .accessibilityLabel("Stop searching everywhere")
            }
            Menu {
                ForEach(sortOptions, id: \.label) { option in
                    Button {
                        sort = option.key
                    } label: {
                        if option.key == sort {
                            Label(option.label, systemImage: "checkmark")
                        } else {
                            Text(option.label)
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 12, weight: .semibold))
                    Text(currentSortLabel)
                        .font(Typography.body.weight(.semibold))
                        .lineLimit(1)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 6)
            }
            .accessibilityLabel("Sort by \(currentSortLabel)")

            Button(action: onOpenFilters) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(hasActiveFilters ? Palette.beer : Palette.ink)
                        .frame(width: 34, height: 34)
                        .background(Palette.surfaceSunken, in: Circle())
                    if hasActiveFilters {
                        Circle()
                            .fill(Palette.beer)
                            .frame(width: 8, height: 8)
                            .overlay(Circle().stroke(Palette.surface, lineWidth: 1.5))
                            .offset(x: 1, y: 1)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Filters")
        }
        .padding(.horizontal, Metrics.l)
        .padding(.bottom, Metrics.s)
    }

    private var lines: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if isLoading && count == 0 {
                    Text("Searching…")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                } else if let summary {
                    let parts = Self.split(summary)
                    Text(parts.lead)
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    if let open = parts.open {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(Palette.good)
                                .frame(width: 7, height: 7)
                            Text(open)
                                .font(Typography.body.weight(.semibold))
                                .foregroundStyle(Palette.good)
                        }
                    }
                } else {
                    Text("\(count) \(count == 1 ? noun.one : noun.many)")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                }
            }
            Text(scope)
                .font(Typography.secondary)
                .foregroundStyle(Palette.inkMuted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// The header split at its open part, so that part can be green. The words
    /// are the server's; only the colour (and a dot, so colour isn't alone) is ours.
    static func split(_ summary: PubList.Summary) -> (lead: String, open: String?) {
        let label = summary.headerLabel
        guard (summary.counts?.open ?? 0) > 0,
              let range = label.range(of: " · ", options: .backwards),
              label[range.upperBound...].hasSuffix("open")
        else { return (label, nil) }
        return (String(label[..<range.lowerBound]), String(label[range.upperBound...]))
    }

    /// For an older server without `headerLabel`: the `amenity` group, else
    /// "places" (no group, or kinds, which cross the groups).
    static func noun(for query: PubQuery) -> (one: String, many: String) {
        guard query.kinds.isEmpty else { return ("place", "places") }
        switch query.amenity {
        case "pub": return ("pub", "pubs")
        case "bar": return ("bar", "bars")
        default: return ("place", "places")
        }
    }

    private var scope: String {
        if let line = summary?.scopeLabel { return line }
        if isEverywhere { return "Across everywhere we know" }
        return knowsLocation ? "Near you, open ones first" : "In the area you are looking at"
    }
}
