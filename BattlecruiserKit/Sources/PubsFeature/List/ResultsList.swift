import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels
import PubsMap

/// The pubs in the map's area, as the web's results list: cards, with
/// skeletons, an error or an empty state in their place when there are none.
struct ResultsList: View {
    let pubs: PubsModel
    let selectedID: String?
    let visitedIDs: Set<String>
    /// Places matching the search (U14), shown above the pubs.
    let places: [PlaceSearch.Suggestion]
    let onGoToPlace: (PlaceSearch.Suggestion) -> Void
    let onGoToLondon: () -> Void
    let onAddPub: () -> Void
    let onSelect: (PubSummary) -> Void
    let onSearchLondon: (() -> Void)?
    let onSearchBrighton: (() -> Void)?
    /// Nil when bars are already included.
    let onIncludeBars: (() -> Void)?
    /// Nil when no filters are set.
    let onClearFilters: (() -> Void)?
    /// The pub at the top of the list. Kept by the screen, so opening a pub
    /// and coming back finds the list where it was.
    @Binding var scrolledID: String?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if let notice = pubs.notice, !pubs.pubs.isEmpty {
                    NoticeBanner(notice: notice, onGoToLondon: onGoToLondon, onRetry: pubs.refresh)
                        .padding(Metrics.m)
                }
                if !places.isEmpty {
                    PlaceRows(suggestions: places, onGo: onGoToPlace)
                        .padding(.bottom, Metrics.s)
                }
                if !pubs.ignoredFilters.isEmpty {
                    IgnoredFiltersNote(params: pubs.ignoredFilters)
                        .padding(.horizontal, Metrics.l)
                        .padding(.bottom, Metrics.s)
                }
                if pubs.pubs.isEmpty {
                    placeholder
                } else {
                    let prefetchID = pubs.pubs[max(0, pubs.pubs.count - Self.prefetchDistance)].id
                    ForEach(pubs.pubs) { pub in
                        Button { onSelect(pub) } label: {
                            PubCard(pub, isSelected: pub.id == selectedID, isVisited: visitedIDs.contains(pub.id))
                        }
                        .buttonStyle(.plain)
                        .onAppear { if pub.id == prefetchID { pubs.loadMore() } }
                    }
                    ResultsFooter(
                        count: pubs.pubs.count,
                        hasMore: pubs.hasMore,
                        isCut: pubs.isCut,
                        onIncludeBars: onIncludeBars,
                        onClearFilters: onClearFilters,
                        onSearchLondon: onSearchLondon,
                        onSearchBrighton: onSearchBrighton
                    )
                    // Reaching the end retries a page that failed.
                    .onAppear { pubs.loadMore() }
                }
                if !pubs.isLoading {
                    Button("Add a pub", systemImage: "plus.circle", action: onAddPub)
                        .padding()
                        .accessibilityHint("Suggest a missing venue near the centre of the map")
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition(id: $scrolledID, anchor: .top)
        // A pull down at the top moves the sheet, so no pull to refresh: the
        // list refreshes itself as it goes stale.
        .sheetScrollable()
    }

    /// How many cards before the end the next page starts loading, so
    /// scrolling rarely meets the spinner.
    static let prefetchDistance = 30

    private var emptyMessage: String {
        pubs.query.activeFilterCount > 0
            ? "Nothing round here fits all that. Have you considered lowering your standards?"
            : "No pubs round here. Bleak, frankly."
    }

    @ViewBuilder
    private var placeholder: some View {
        if let notice = pubs.notice, notice != .nothingHere {
            StateView(.empty(emoji: "🍺", title: notice.message, body: nil)) {
                NoticeActions(notice: notice, onGoToLondon: onGoToLondon, onRetry: pubs.refresh)
            }
        } else if pubs.isLoading || pubs.fetchedAt == nil {
            StateView(.loading())
                .padding(.top, Metrics.s)
        } else {
            StateView(.empty(emoji: "🍺", title: "Nothing doing", body: emptyMessage)) {
                if let onIncludeBars {
                    Button("🍸 Include bars", action: onIncludeBars).buttonStyle(ChipStyle())
                }
                if let onClearFilters {
                    Button("Clear all filters", action: onClearFilters).buttonStyle(ChipStyle())
                }
                if let onSearchLondon {
                    Button("Search London", action: onSearchLondon)
                        .buttonStyle(ChipStyle())
                }
                if let onSearchBrighton {
                    Button("Search Brighton", action: onSearchBrighton)
                        .buttonStyle(ChipStyle())
                }
            }
        }
    }
}

/// Said when the server skipped a filter, so a list longer than asked for
/// isn't a mystery. Names the parameters as sent; it only happens against a
/// server older or newer than this build.
struct IgnoredFiltersNote: View {
    let params: [String]

    var body: some View {
        Label {
            Text("Some filters weren't applied (\(params.joined(separator: ", "))), so there may be more here than you asked for.")
        } icon: {
            Image(systemName: "exclamationmark.circle")
        }
        .font(Typography.secondary)
        .foregroundStyle(Palette.inkMuted)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
