import SwiftUI
import DesignSystem
import PubDBClient

/// The bottom sheet: the list with its header, or the selected pub's panel.
extension PubsMapScreen {
    var sheet: some View {
        BottomSheet(
            detent: $detent,
            resetKey: selectedID,
            // Until the controls are measured, the sheet's own default. Below
            // the filters by the same gap as the filters are below the search
            // box (`Metrics.s`, in PubsMapScreen); the grabber's own padding
            // keeps a thumb going for it off the pills.
            topInset: controlsHeight > 0 ? controlsHeight + Metrics.s : nil,
            overlaysGrabber: panel != nil
        ) {
            if panel == nil {
                VStack(spacing: 0) {
                    ResultsHeader(
                        count: pubs.pubs.count,
                        summary: pubs.summary,
                        noun: ResultsHeader.noun(for: query),
                        isLoading: pubs.isLoading,
                        knowsLocation: userCoordinate != nil,
                        isEverywhere: !query.usesArea,
                        onTurnOffEverywhere: query.everywhere ? { query.everywhere = false } : nil,
                        sort: $query.sort,
                        sortOptions: FilterOptions.sorts(from: meta),
                        hasActiveFilters: query.activeFilterCount > 0,
                        onOpenFilters: {
                            inlineEditor = nil
                            isShowingFilters = true
                        }
                    )
                    if detent != .peek {
                        ActiveFiltersBar(
                            query: $query,
                            editor: $inlineEditor,
                            meta: meta,
                            onOpenAllFilters: {
                                inlineEditor = nil
                                isShowingFilters = true
                            }
                        )
                    }
                }
            }
        } content: {
            if let panel {
                panel
            } else {
                ResultsList(
                    pubs: pubs,
                    selectedID: selectedID,
                    visitedIDs: visitedIDs,
                    places: query.search.trimmingCharacters(in: .whitespaces).isEmpty ? [] : places.suggestions,
                    onGoToPlace: goToPlace,
                    onGoToLondon: goToLondon,
                    onAddPub: {
                        Keyboard.dismiss()
                        onAddPub(mapCentre)
                    },
                    onSelect: { pub in
                        Keyboard.dismiss()
                        onSelectPub(pub)
                    },
                    onSearchLondon: searchLondon,
                    onSearchBrighton: searchBrighton,
                    // Not with a type picked: kinds already cross pubs and bars.
                    onIncludeBars: query.amenity == "pub" && query.kinds.isEmpty ? { query.amenity = nil } : nil,
                    onClearFilters: query.activeFilterCount > 0 ? {
                        inlineEditor = nil
                        query.clearFilters()
                    } : nil,
                    scrolledID: $listScrolledID
                )
            }
        }
    }
}
