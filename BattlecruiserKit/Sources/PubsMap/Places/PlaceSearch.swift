import MapKit
import Observation
import PubDBModels

/// Places (towns, areas, streets) matching what's typed in the search box, from
/// Apple's own place search, so a search for "Camden" can take the map there
/// (U14). Only places near pubs we know (`area`, B3): "Brixton" is south
/// London, never South Hams.
///
/// Apple's completer gives names without positions, so it can't be held to an
/// area; this asks `MKLocalSearch` instead, once the typing pauses, and keeps
/// the places whose position `area` covers.
@MainActor
@Observable
public final class PlaceSearch {
    /// One place to go to: "Brixton", "London".
    public struct Suggestion: Identifiable, Hashable, Sendable {
        public let id: Int
        public let title: String
        public let subtitle: String
    }

    /// At most `limit`, best first; empty for a blank search.
    public private(set) var suggestions: [Suggestion] = []

    /// Where we have pubs. Grows as pins load (`add`).
    @ObservationIgnored public private(set) var area = PubArea()
    @ObservationIgnored private var places: [Int: MapCameraRequest] = [:]
    @ObservationIgnored private var searchTask: Task<Void, Never>?
    @ObservationIgnored private let limit: Int

    public init(limit: Int = 3) {
        self.limit = limit
    }

    /// The map loaded pins: places near them can be offered.
    public func add(_ pins: [Pin]) {
        area.add(pins)
    }

    /// The text in the search box changed.
    public func update(_ text: String) {
        searchTask?.cancel()
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else {
            places = [:]
            suggestions = []
            return
        }
        searchTask = Task { [weak self] in
            // Apple throttles searches, so wait for a pause in the typing.
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled, let self else { return }
            await self.search(trimmed)
        }
    }

    /// Where a suggestion is: its centre, and how many metres across to show.
    public func camera(for suggestion: Suggestion) async -> MapCameraRequest? {
        places[suggestion.id]
    }

    private func search(_ text: String) async {
        let bounds = area.bounds
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = text
        request.resultTypes = .address
        request.region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: (bounds.south + bounds.north) / 2, longitude: (bounds.west + bounds.east) / 2),
            span: MKCoordinateSpan(latitudeDelta: bounds.north - bounds.south, longitudeDelta: bounds.east - bounds.west)
        )
        request.regionPriority = .required
        let items = (try? await MKLocalSearch(request: request).start())?.mapItems ?? []
        guard !Task.isCancelled else { return }
        var found: [Suggestion] = []
        var cameras: [Int: MapCameraRequest] = [:]
        var seen = Set<String>()
        for item in items where found.count < limit {
            let placemark = item.placemark
            let centre = placemark.coordinate
            guard area.covers(latitude: centre.latitude, longitude: centre.longitude) else { continue }
            let title = item.name ?? placemark.name ?? text
            let subtitle = Self.subtitle(for: title, locality: placemark.locality, district: placemark.subAdministrativeArea)
            guard seen.insert("\(title)|\(subtitle)").inserted else { continue }
            let id = found.count
            found.append(Suggestion(id: id, title: title, subtitle: subtitle))
            let radius = (placemark.region as? CLCircularRegion)?.radius ?? 1_000
            cameras[id] = .show(latitude: centre.latitude, longitude: centre.longitude, metres: Self.metresAcross(diameter: radius * 2))
        }
        places = cameras
        suggestions = found
    }

    /// "London" under "Brixton"; nothing when it would repeat the title.
    nonisolated static func subtitle(for title: String, locality: String?, district: String?) -> String {
        let parts = [locality, district].compactMap { $0 }.filter { !$0.isEmpty && $0 != title }
        var unique: [String] = []
        for part in parts where !unique.contains(part) { unique.append(part) }
        return unique.joined(separator: ", ")
    }

    /// The span to show for a place `diameter` metres across, kept between a
    /// street and a city.
    nonisolated static func metresAcross(diameter: Double) -> Double {
        min(max(diameter, 1_500), 20_000)
    }

    /// The span to show for a place: its own size, kept between a street
    /// (where single pubs show) and a city.
    nonisolated static func metresAcross(_ region: MKCoordinateRegion) -> Double {
        let metresPerDegree = 111_000.0
        let tall = region.span.latitudeDelta * metresPerDegree
        let wide = region.span.longitudeDelta * metresPerDegree * cos(region.center.latitude * .pi / 180)
        return min(max(max(tall, wide), 1_500), 20_000)
    }
}
