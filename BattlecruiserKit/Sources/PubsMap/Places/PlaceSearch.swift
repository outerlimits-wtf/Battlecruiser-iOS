import MapKit
import Observation

/// Places (towns, areas, streets) matching what's typed in the search box, from
/// Apple's own place search, so a search for "Camden" can take the map there
/// (U14). Only places in the UK, where the pubs are.
@MainActor
@Observable
public final class PlaceSearch: NSObject {
    /// One place to go to: "Camden Town", "London, England".
    public struct Suggestion: Identifiable, Hashable, Sendable {
        public let id: Int
        public let title: String
        public let subtitle: String
    }

    /// At most `limit`, best first; empty for a blank search.
    public private(set) var suggestions: [Suggestion] = []

    @ObservationIgnored private let completer = MKLocalSearchCompleter()
    @ObservationIgnored private var completions: [MKLocalSearchCompletion] = []
    @ObservationIgnored private let limit: Int

    public init(limit: Int = 3) {
        self.limit = limit
        super.init()
        completer.resultTypes = .address
        completer.region = Self.unitedKingdom
        // Only places in the UK: there are no pubs anywhere else to go to.
        completer.regionPriority = .required
        completer.delegate = self
    }

    /// The text in the search box changed.
    public func update(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            completer.cancel()
            completions = []
            suggestions = []
            return
        }
        completer.queryFragment = trimmed
    }

    /// Where a suggestion is: its centre, and how many metres across to show.
    public func camera(for suggestion: Suggestion) async -> MapCameraRequest? {
        guard completions.indices.contains(suggestion.id) else { return nil }
        let request = MKLocalSearch.Request(completion: completions[suggestion.id])
        request.region = Self.unitedKingdom
        request.regionPriority = .required
        guard let response = try? await MKLocalSearch(request: request).start() else { return nil }
        let region = response.boundingRegion
        let item = response.mapItems.first
        let center = item?.placemark.coordinate ?? region.center
        return .show(latitude: center.latitude, longitude: center.longitude, metres: Self.metresAcross(region))
    }

    /// The span to show for a place: its own size, kept between a street
    /// (where single pubs show) and a city.
    nonisolated static func metresAcross(_ region: MKCoordinateRegion) -> Double {
        let metresPerDegree = 111_000.0
        let tall = region.span.latitudeDelta * metresPerDegree
        let wide = region.span.longitudeDelta * metresPerDegree * cos(region.center.latitude * .pi / 180)
        return min(max(max(tall, wide), 1_500), 20_000)
    }

    /// The completer leans towards `region` but still offers Camden, NSW, so
    /// places are kept only when their subtitle ends in a UK nation
    /// ("London, England"). Fine for place names; pubs come from the server.
    nonisolated static func isInTheUK(subtitle: String) -> Bool {
        let last = subtitle.split(separator: ",").last?.trimmingCharacters(in: .whitespaces) ?? ""
        return ["England", "Scotland", "Wales", "Northern Ireland", "United Kingdom", "UK"].contains(last)
    }

    private static let unitedKingdom = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 54.0, longitude: -2.5),
        span: MKCoordinateSpan(latitudeDelta: 11, longitudeDelta: 11)
    )
}

extension PlaceSearch: MKLocalSearchCompleterDelegate {
    public nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        let results = completer.results
        MainActor.assumeIsolated {
            completions = Array(results.filter { Self.isInTheUK(subtitle: $0.subtitle) }.prefix(limit))
            suggestions = completions.enumerated().map { index, completion in
                Suggestion(id: index, title: completion.title, subtitle: completion.subtitle)
            }
        }
    }

    public nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: any Error) {
        MainActor.assumeIsolated {
            completions = []
            suggestions = []
        }
    }
}
