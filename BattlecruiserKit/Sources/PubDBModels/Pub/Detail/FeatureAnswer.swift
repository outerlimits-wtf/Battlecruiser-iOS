import Foundation

public struct FeatureAnswer: Decodable, Hashable, Sendable, Identifiable {
    public let key: String
    public let label: String
    public let symbol: Symbol
    public let value: FeatureValue

    public var id: String { key }

    public init(key: String, label: String, symbol: Symbol, value: FeatureValue) {
        self.key = key
        self.label = label
        self.symbol = symbol
        self.value = value
    }

    public func withValue(_ value: FeatureValue) -> FeatureAnswer {
        FeatureAnswer(key: key, label: label, symbol: symbol, value: value)
    }
}
