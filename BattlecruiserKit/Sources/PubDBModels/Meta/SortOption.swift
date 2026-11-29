import Foundation

/// One order the `/pubs` list can come back in (`meta.sorts`, S35).
/// The default ("Open first") has a nil `key`.
public struct SortOption: Decodable, Hashable, Sendable, Identifiable {
    /// The `sortBy` query value, or nil for the default order.
    public let key: String?
    public let label: String

    public init(key: String?, label: String) {
        self.key = key
        self.label = label
    }

    public var id: String { key ?? "" }
}
