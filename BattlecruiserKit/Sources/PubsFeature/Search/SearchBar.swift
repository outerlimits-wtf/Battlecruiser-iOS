import SwiftUI
import DesignSystem

/// The web's search pill over the map. Hands the text on 250 ms after typing
/// stops, so a word is one fetch, not one per letter. The screen holds the
/// text, so going to a place can clear it.
struct SearchBar: View {
    @Binding var text: String
    var filterCount: Int = 0
    var onOpenFilters: (() -> Void)? = nil
    let onSearch: (String) -> Void
    @FocusState private var isFocused: Bool

    static let debounce: Duration = .milliseconds(250)

    var body: some View {
        HStack(spacing: Metrics.s) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Palette.inkMuted)
                .accessibilityHidden(true)
            TextField("Search pubs, places, breweries", text: $text)
                .font(.body)
                .foregroundStyle(Palette.ink)
                .focused($isFocused)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .onSubmit { onSearch(text) }
            if !text.isEmpty {
                Button {
                    text = ""
                    onSearch("")
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Palette.inkFaint)
                        .frame(minWidth: 32, minHeight: Metrics.minTap)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
            if let onOpenFilters {
                Button {
                    isFocused = false
                    onOpenFilters()
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(filterCount > 0 ? Palette.beer : Palette.ink)
                            .frame(width: 34, height: 34)
                        if filterCount > 0 {
                            Circle()
                                .fill(Palette.beer)
                                .frame(width: 8, height: 8)
                                .overlay(Circle().stroke(Palette.surface, lineWidth: 1.5))
                                .offset(x: -2, y: 4)
                        }
                    }
                    .frame(minWidth: Metrics.minTap, minHeight: Metrics.minTap)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(filterCount > 0 ? "Filters, \(filterCount) active" : "Filters")
            }
        }
        .padding(.leading, Metrics.l)
        .padding(.trailing, onOpenFilters == nil ? Metrics.m : Metrics.xs)
        .frame(height: 48)
        .background(Palette.surface, in: Capsule())
        .elevation(.float)
        .task(id: text) {
            try? await Task.sleep(for: Self.debounce)
            guard !Task.isCancelled else { return }
            onSearch(text)
        }
    }
}
