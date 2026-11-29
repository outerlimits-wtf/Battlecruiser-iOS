import Foundation

/// How much of London someone has drunk in: overall and by postcode area.
public struct Coverage: Decodable, Hashable, Sendable {
    public struct Area: Decodable, Hashable, Sendable, Identifiable {
        public let code: String
        public let visited: Int
        public let total: Int
        public let percent: Double
        /// "40%" (S7). Nil from an older server.
        public let percentLabel: String?

        public var id: String { code }
    }

    public let visited: Int
    public let total: Int
    public let percent: Double
    /// "0.84%" (S7). Nil from an older server.
    public let percentLabel: String?
    public let areas: [Area]
}
