import Foundation

/// One of `osmFacts` (S7): an OpenStreetMap tag ready to list, its key
/// humanised ("Street" for `addr:street`), with `url` when the value is a link.
public struct OSMFact: Decodable, Hashable, Sendable, Identifiable {
    public let key: String
    public let label: String
    public let value: String
    public let url: URL?

    public var id: String { key }

    private enum CodingKeys: String, CodingKey { case key, label, value, url }

    public init(key: String, label: String, value: String, url: URL?) {
        self.key = key
        self.label = label
        self.value = value
        self.url = url
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        key = try container.decode(String.self, forKey: .key)
        label = try container.decode(String.self, forKey: .label)
        value = try container.decode(String.self, forKey: .value)
        url = (try? container.decodeIfPresent(String.self, forKey: .url)).flatMap { $0 }.flatMap(URL.init(string:))
    }
}
