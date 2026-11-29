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

    @Test func aSubtitleNeverRepeatsTheTitle() {
        #expect(PlaceSearch.subtitle(for: "Brixton", locality: "London", district: "London") == "London")
        #expect(PlaceSearch.subtitle(for: "London", locality: "London", district: nil) == "")
    }
}

/// B3: places are offered only near pubs we know.
struct PubAreaTests {
    // A few London pubs: Brixton, Camden, the City.
    private let area = PubArea(coordinates: [(51.4613, -0.1156), (51.5390, -0.1426), (51.5138, -0.0984)])

    @Test func brixtonInLondonIsCovered() {
        #expect(area.covers(latitude: 51.4626, longitude: -0.1145))
    }

    @Test func brixtonInSouthHamsIsNot() {
        #expect(!area.covers(latitude: 50.3517, longitude: -4.0333))
    }

    @Test func aPlaceAboutAMileFromAPubIsCovered() {
        #expect(area.covers(latitude: 51.4613 + 0.012, longitude: -0.1156))
    }

    @Test func aPlaceFarFromEveryPubIsNot() {
        // Croydon: London, but far from these three.
        #expect(!area.covers(latitude: 51.3762, longitude: -0.0982))
    }

    @Test func beforeThePinsLoadGreaterLondonStandsIn() {
        let empty = PubArea()
        #expect(empty.covers(latitude: 51.3762, longitude: -0.0982))
        #expect(!empty.covers(latitude: 50.3517, longitude: -4.0333))
    }

    @Test func theBoundsHoldEveryPub() {
        let bounds = area.bounds
        #expect(bounds.south <= 51.4613 && bounds.north >= 51.5390)
        #expect(bounds.west <= -0.1426 && bounds.east >= -0.0984)
    }
}
