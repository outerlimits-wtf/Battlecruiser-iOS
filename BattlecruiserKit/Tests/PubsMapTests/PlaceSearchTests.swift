import MapKit
import Testing
@testable import PubsMap

/// U14: how much of the map a place gets.
struct PlaceSearchTests {
    private func region(latitudeDelta: Double, longitudeDelta: Double) -> MKCoordinateRegion {
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 51.54, longitude: -0.14),
            span: MKCoordinateSpan(latitudeDelta: latitudeDelta, longitudeDelta: longitudeDelta)
        )
    }

    @Test func aTownShowsAboutItsOwnSize() {
        let metres = PlaceSearch.metresAcross(region(latitudeDelta: 0.05, longitudeDelta: 0.05))
        #expect(metres > 5_000 && metres < 6_000)
    }

    @Test func aStreetStillShowsTheBlocksAround() {
        #expect(PlaceSearch.metresAcross(region(latitudeDelta: 0.001, longitudeDelta: 0.001)) == 1_500)
    }

    @Test func aCountyIsCappedAtACity() {
        #expect(PlaceSearch.metresAcross(region(latitudeDelta: 2, longitudeDelta: 3)) == 20_000)
    }

    @Test func onlyPlacesInTheUKAreOffered() {
        #expect(PlaceSearch.isInTheUK(subtitle: "London, England"))
        #expect(PlaceSearch.isInTheUK(subtitle: "Edinburgh, Scotland"))
        #expect(PlaceSearch.isInTheUK(subtitle: "United Kingdom"))
        #expect(!PlaceSearch.isInTheUK(subtitle: "Australia"))
        #expect(!PlaceSearch.isInTheUK(subtitle: "United States"))
        #expect(!PlaceSearch.isInTheUK(subtitle: ""))
    }
}
