import PubDBClient
import PubDBModels

/// Where `PinsModel` gets pins from. `PubDBClient` in the app; a fake in tests.
public protocol PinsSource: Sendable {
    /// `ifChanged` sends `If-None-Match`; false when the pins held are for
    /// another query, so a `304` would leave the wrong pins on the map.
    func fetchPins(matching query: PubQuery, ifChanged: Bool) async throws -> Conditional<PinCollection>
}

extension PubDBClient: PinsSource {
    public nonisolated func fetchPins(matching query: PubQuery, ifChanged: Bool) async throws -> Conditional<PinCollection> {
        try await pins(matching: query, ifChanged: ifChanged)
    }
}
