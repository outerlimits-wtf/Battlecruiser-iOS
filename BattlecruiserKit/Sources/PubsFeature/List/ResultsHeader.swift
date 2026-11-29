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

    var body: some View {
        HStack(alignment: .top) {
            lines
            Spacer(minLength: Metrics.s)
            if let onTurnOffEverywhere {
                Button("🌍 Everywhere ✕", action: onTurnOffEverywhere)
                    .buttonStyle(ChipStyle(isSelected: true))
                    .accessibilityLabel("Stop searching everywhere")
            }
        }
        .padding(.horizontal, Metrics.l)
        .padding(.bottom, Metrics.s)
    }

    private var lines: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 0) {
                if isLoading && count == 0 {
                    Text("Searching…")
                } else if let summary {
                    let parts = Self.split(summary)
                    Text(parts.lead)
                    if let open = parts.open {
                        Text(" · ")
                        Text("● " + open).foregroundStyle(Palette.good)
                    }
                } else {
                    Text("\(count) \(count == 1 ? noun.one : noun.many)")
                }
            }
            .font(Typography.rowTitle)
            .foregroundStyle(Palette.ink)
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
