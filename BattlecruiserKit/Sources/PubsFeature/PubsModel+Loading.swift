import Foundation
import Observation
import PubDBClient
import PubDBModels

/// Deciding when to fetch, and fetching.
extension PubsModel {

    // MARK: - Loading

    /// Whether `area` needs a fetch. An area inside the one already asked for
    /// is covered, unless it is less than half as wide: the server returns the
    /// pubs nearest the centre, so zooming well in can reveal pubs the wider
    /// fetch left out. After a failure, any change retries.
    func shouldFetch(_ area: BoundingBox) -> Bool {
        guard let requested = requestedArea, lastError == nil else {
            return true
        }
        let zoomedWellIn = (area.east - area.west) < (requested.east - requested.west) / 2
        return !requested.contains(area) || zoomedWellIn
    }

    /// Fetch the list again from the top. A refresh of the same list asks for
    /// as many as are loaded, so a list scrolled deep isn't cut back to a page.
    func load(_ area: BoundingBox?, debounced: Bool, keepingLoaded: Bool = false) {
        loadTask?.cancel()
        moreTask?.cancel()
        isLoadingMore = false
        if let area { requestedArea = area }
        let location = userLocation
        let query = query
        let fetchArea = query.usesArea ? area : nil
        let limit = keepingLoaded
            ? min(max(pageSize, pubs.count), PubsModel.maxLimit)
            : pageSize
        loadTask = Task { [debounce, sleep] in
            do {
                if debounced {
                    try await sleep(debounce)
                }
                isLoading = true
                let list = try await source.fetchPubs(matching: query, in: fetchArea, near: location, offset: 0, limit: limit)
                // A newer request may have started while this one was in flight.
                try Task.checkCancellation()
                fetched = Fetch(query: query, area: fetchArea, location: location)
                pagingEnded = false
                pubs = list.pubs
                summary = list.summary
                // Paging isn't a filter: an older server reports `offset` ignored.
                ignoredFilters = list.ignored.map(\.param).filter { $0 != "offset" }
                fetchedAt = now()
                isShowingCached = false
                lastError = nil
                isLoading = false
            } catch {
                if let shown = PubDBError.wrapping(error) {
                    lastError = shown
                    isLoading = false
                } else if !Task.isCancelled {
                    // Superseded: the newer load owns `isLoading`. If nothing
                    // superseded it, stop showing a spinner.
                    isLoading = false
                }
            }
        }
    }

    /// The most `/pubs` will send at once (`MAX_LIMIT` on the server).
    static let maxLimit = 2000

    /// Load the next page of the list on show, if there is one. Called as
    /// the last cards come into view; a second call while one runs does nothing.
    public func loadMore() {
        guard hasMore, !isLoadingMore, !isLoading, let fetched else { return }
        isLoadingMore = true
        let offset = pubs.count
        moreTask = Task { [source, pageSize] in
            do {
                let list = try await source.fetchPubs(
                    matching: fetched.query, in: fetched.area, near: fetched.location,
                    offset: offset, limit: pageSize
                )
                try Task.checkCancellation()
                let known = Set(pubs.map(\.id))
                let new = list.pubs.filter { !known.contains($0.id) }
                // A server without S34 says it ignored `offset` and sends the
                // first page again (maybe reshuffled at the edges): stop there.
                let pages = !list.ignored.contains { $0.param == "offset" }
                if !pages || new.isEmpty {
                    pagingEnded = true
                } else {
                    pubs += new
                    summary = list.summary ?? summary
                }
                isLoadingMore = false
            } catch {
                // A failed page leaves the list as it was; the next scroll retries.
                if !Task.isCancelled { isLoadingMore = false }
            }
        }
    }
}
