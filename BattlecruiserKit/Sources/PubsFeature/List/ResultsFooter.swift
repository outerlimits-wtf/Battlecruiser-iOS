import SwiftUI
import DesignSystem

/// Under the last card: more on the way, or that's the lot (or that the list
/// was cut short by an older server), the same ways out as the empty state,
/// and the OSM credit (a licence condition wherever OSM data is shown).
struct ResultsFooter: View {
    let count: Int
    /// The next page is on its way (S34): a spinner, nothing else.
    var hasMore = false
    /// Cut and not paging: say how to see the rest.
    var isCut = false
    /// Nil when bars are already included.
    var onIncludeBars: (() -> Void)? = nil
    /// Nil when no filters are set.
    var onClearFilters: (() -> Void)? = nil
    var onSearchLondon: (() -> Void)? = nil
    var onSearchBrighton: (() -> Void)? = nil

    var body: some View {
        if hasMore {
            ProgressView()
                .padding(Metrics.l)
                .frame(maxWidth: .infinity)
                .accessibilityLabel("Loading more pubs")
        } else {
            end
        }
    }

    private var end: some View {
        VStack(spacing: Metrics.m) {
            Text(message)
                .font(Typography.secondary)
                .foregroundStyle(Palette.inkMuted)
                .multilineTextAlignment(.center)
            if onIncludeBars != nil || onClearFilters != nil || onSearchLondon != nil || onSearchBrighton != nil {
                ChipFlow {
                    if let onClearFilters {
                        Button("Clear all filters", action: onClearFilters).buttonStyle(ChipStyle())
                    }
                    if let onIncludeBars {
                        Button("🍸 Include bars", action: onIncludeBars).buttonStyle(ChipStyle())
                    }
                    if let onSearchLondon {
                        Button("Search London", action: onSearchLondon).buttonStyle(ChipStyle())
                    }
                    if let onSearchBrighton {
                        Button("Search Brighton", action: onSearchBrighton).buttonStyle(ChipStyle())
                    }
                }
            }
            Text("Pub data © OpenStreetMap contributors")
                .font(Typography.micro)
                .foregroundStyle(Palette.inkFaint)
        }
        .padding(Metrics.l)
        .frame(maxWidth: .infinity)
    }

    private var message: String {
        if isCut {
            return "Showing the closest \(count). Zoom in or add a filter to see the rest."
        }
        return Self.lines[count % Self.lines.count]
    }

    /// Picked by the count, so the line holds still while the list does.
    static let lines = [
        "That's the lot. Pick one, you've scrolled enough.",
        "That's all of them. Nobody's opening a new one while you watch.",
        "End of the list. The pub won't come to you.",
        "That's everything round here. Lower your standards or move the map.",
    ]
}
