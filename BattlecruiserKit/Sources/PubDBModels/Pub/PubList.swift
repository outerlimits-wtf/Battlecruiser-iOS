import Foundation

/// The body of `GET /pubs` and `GET /pubs/{id}/similar`.
///
/// Decoding is lossy on purpose: a pub that fails to decode is skipped and
/// counted rather than failing the whole response, so one odd record never
/// blanks the map. Tests assert `droppedCount` is zero for real payloads.
public struct PubList: Decodable, Hashable, Sendable {
    public let pubs: [PubSummary]
    /// Sent by `GET /pubs`; absent from `similar`.
    public let count: Int?
    /// Filters the server didn't apply (S8): an unknown name, a bad value, or
    /// `amenity` beside `kinds`. Empty when it applied everything.
    public let ignored: [IgnoredParam]
    /// Pubs in the response that could not be decoded. Not part of the JSON.
    public let droppedCount: Int

    private enum CodingKeys: String, CodingKey {
        case pubs, count, ignored
    }

    /// One entry of `ignored`: the parameter and, where there was one, its value.
    public struct IgnoredParam: Decodable, Hashable, Sendable {
        public let param: String
        public let value: String?

        private enum CodingKeys: String, CodingKey { case param, value }

        public init(from decoder: any Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            param = try container.decode(String.self, forKey: .param)
            value = try? container.decodeIfPresent(String.self, forKey: .value)
        }
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        count = try container.decodeIfPresent(Int.self, forKey: .count)
        ignored = (try? container.decodeIfPresent([IgnoredParam].self, forKey: .ignored)) ?? []

        var elements = try container.nestedUnkeyedContainer(forKey: .pubs)
        var pubs: [PubSummary] = []
        var dropped = 0
        while !elements.isAtEnd {
            do {
                pubs.append(try elements.decode(PubSummary.self))
            } catch {
                // A failed decode does not advance the container; consume the
                // element with a type that always succeeds, then move on.
                _ = try elements.decode(SkippedElement.self)
                dropped += 1
            }
        }
        self.pubs = pubs
        droppedCount = dropped
    }
}
