import SwiftUI
import DesignSystem
import PubsMap

/// Places matching the search, above the pubs: tapping one takes the map
/// there and leaves the dots unfiltered (U14).
struct PlaceRows: View {
    let suggestions: [PlaceSearch.Suggestion]
    let onGo: (PlaceSearch.Suggestion) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(suggestions) { place in
                Button { onGo(place) } label: {
                    HStack(spacing: Metrics.m) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Palette.beer)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(place.title)
                                .font(Typography.body.weight(.semibold))
                                .foregroundStyle(Palette.ink)
                            if !place.subtitle.isEmpty {
                                Text(place.subtitle)
                                    .font(Typography.secondary)
                                    .foregroundStyle(Palette.inkMuted)
                            }
                        }
                        Spacer(minLength: Metrics.s)
                        Text("Go there")
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.beer)
                    }
                    .padding(.horizontal, Metrics.l)
                    .padding(.vertical, Metrics.s)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Go to \(place.title)")
                .accessibilityHint("Moves the map there")
            }
            Divider().padding(.horizontal, Metrics.l)
        }
    }
}
