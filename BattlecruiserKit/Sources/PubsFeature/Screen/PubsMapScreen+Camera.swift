import SwiftUI
import PubDBClient
import PubsMap
import DesignSystem

/// Where the map goes when the screen moves it.
enum MapPlaces {
    /// Central London, where most of the data is: the list's fallback area,
    /// and where "Go to London" goes.
    static let london = Coordinate(latitude: 51.5098, longitude: -0.1257)
    static let fallbackArea = BoundingBox(center: london, latitudeDelta: 0.03, longitudeDelta: 0.03)

    /// How much of the map shows around the user on opening: street level,
    /// with the nearby pubs in view (the web's zoom 16).
    static let openingSpanMetres = 1000.0
}

extension PubsMapScreen {
    /// Bring the map to the user's first position, once per launch, and never
    /// if the user has already moved the map themselves.
    func centerOnUserIfNeeded(at coordinate: Coordinate?) {
        guard let coordinate, !hasCenteredOnUser, !userHasMovedMap else {
            return
        }
        hasCenteredOnUser = true
        cameraRequest = .show(latitude: coordinate.latitude, longitude: coordinate.longitude, metres: MapPlaces.openingSpanMetres)
    }

    /// A place picked from the search: the map goes there, the search is
    /// cleared so every pub's dot shows, and the list follows the map.
    func goToPlace(_ place: PlaceSearch.Suggestion) {
        Task {
            guard let request = await places.camera(for: place) else { return }
            Keyboard.dismiss()
            searchText = ""
            query.search = ""
            places.update("")
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { detent = .half }
            cameraRequest = request
        }
    }

    /// Back to where the data is, on the map.
    func goToLondon() {
        detent = .peek
        cameraRequest = .show(latitude: MapPlaces.london.latitude, longitude: MapPlaces.london.longitude, metres: 3000)
    }

    func searchLondon() {
        query.everywhere = false
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { detent = .half }
        cameraRequest = .show(latitude: 51.5074, longitude: -0.1278, metres: 14000)
    }

    func searchBrighton() {
        query.everywhere = false
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { detent = .half }
        cameraRequest = .show(latitude: 50.8225, longitude: -0.1372, metres: 4000)
    }
}
