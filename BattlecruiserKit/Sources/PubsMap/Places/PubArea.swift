import Foundation
import PubDBModels

/// Where we have pubs, as a grid of roughly 1 km squares, so a place search
/// only offers places near them: "Brixton" is south London, never the one in
/// South Hams (B3).
///
/// Built from every pin the map has loaded. A search narrows `/pins` to the
/// pubs it matches, so squares are only ever added: the union is still where
/// the pubs are. Before any pins arrive, Greater London stands in.
public struct PubArea: Sendable, Equatable {
    struct Square: Hashable, Sendable {
        let row: Int
        let column: Int
    }

    /// About 1.1 km north to south.
    static let latitudeStep = 0.01
    /// About 1 km east to west at London's latitude.
    static let longitudeStep = 0.015
    /// How many squares out a place may be from a pub: about 2 km.
    static let reach = 2

    /// Greater London, give or take, for before the pins load.
    static let fallback = (south: 51.28, north: 51.70, west: -0.52, east: 0.34)

    private(set) var squares: Set<Square> = []

    public init() {}

    init<Coordinates: Sequence>(coordinates: Coordinates) where Coordinates.Element == (Double, Double) {
        for (latitude, longitude) in coordinates {
            squares.insert(Self.square(latitude: latitude, longitude: longitude))
        }
    }

    /// Adds the squares these pins stand in.
    public mutating func add(_ pins: [Pin]) {
        for pin in pins {
            squares.insert(Self.square(latitude: pin.latitude, longitude: pin.longitude))
        }
    }

    /// Whether a place here is near a pub we know.
    public func covers(latitude: Double, longitude: Double) -> Bool {
        guard !squares.isEmpty else {
            let box = Self.fallback
            return (box.south...box.north).contains(latitude) && (box.west...box.east).contains(longitude)
        }
        let centre = Self.square(latitude: latitude, longitude: longitude)
        for row in (centre.row - Self.reach)...(centre.row + Self.reach) {
            for column in (centre.column - Self.reach)...(centre.column + Self.reach)
            where squares.contains(Square(row: row, column: column)) {
                return true
            }
        }
        return false
    }

    /// The box around every square, to point Apple's search at; Greater
    /// London before the pins load.
    var bounds: (south: Double, north: Double, west: Double, east: Double) {
        guard let first = squares.first else { return Self.fallback }
        var rows = first.row...first.row
        var columns = first.column...first.column
        for square in squares {
            rows = min(rows.lowerBound, square.row)...max(rows.upperBound, square.row)
            columns = min(columns.lowerBound, square.column)...max(columns.upperBound, square.column)
        }
        return (
            south: Double(rows.lowerBound) * Self.latitudeStep,
            north: Double(rows.upperBound + 1) * Self.latitudeStep,
            west: Double(columns.lowerBound) * Self.longitudeStep,
            east: Double(columns.upperBound + 1) * Self.longitudeStep
        )
    }

    static func square(latitude: Double, longitude: Double) -> Square {
        Square(
            row: Int((latitude / latitudeStep).rounded(.down)),
            column: Int((longitude / longitudeStep).rounded(.down))
        )
    }
}
