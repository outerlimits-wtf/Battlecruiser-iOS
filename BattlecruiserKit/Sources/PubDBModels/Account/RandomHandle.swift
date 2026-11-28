import Foundation

/// `GET /usernames/random` (S14): a pub-shaped handle nobody had when it was
/// sent. Not reserved: saving it can still meet a `409`.
public struct RandomHandle: Decodable, Hashable, Sendable {
    /// Without the `@`, as `PATCH /me` takes it.
    public let username: String
    /// With the `@`, for showing.
    public let label: String?
}
