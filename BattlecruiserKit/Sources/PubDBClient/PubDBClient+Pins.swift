import Foundation
import PubDBModels

/// The map's pins.
extension PubDBClient {
    /// Every pin for these filters, or `.unchanged` when they are the same as
    /// last time (`If-None-Match`). Decoded off the main actor: it is about
    /// 1.3 MB of JSON for all of London. `ifChanged: false` asks in full, for
    /// a caller that no longer holds this query's pins (the ETag is per URL).
    public func pins(matching query: PubQuery = PubQuery(), ifChanged: Bool = true) async throws -> Conditional<PinCollection> {
        try await sendConditional(.pins(matching: query), ifChanged: ifChanged)
    }
}
