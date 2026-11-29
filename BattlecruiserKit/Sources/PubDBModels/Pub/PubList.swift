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
    /// The list's header, ready to draw (S1). Nil from `similar` and older servers.
    public let summary: Summary?
    /// Pubs in the response that could not be decoded. Not part of the JSON.
    public let droppedCount: Int

    private enum CodingKeys: String, CodingKey {
        case pubs, count, ignored, counts, truncated, headerLabel, scopeLabel
    }

    /// `headerLabel`, `scopeLabel`, `counts` and `truncated` (S1).
    public struct Summary: Hashable, Sendable {
        /// "35 pubs · 12 open", or "500 of 912 pubs · 300 open" when cut.
        public let headerLabel: String
        /// "Near you, open ones first", "Across everywhere we know"…
        public let scopeLabel: String?
        public let counts: Counts?
        /// More matched than came back; `headerLabel` already says so.
        public let truncated: Bool

        public init(headerLabel: String, scopeLabel: String?, counts: Counts?, truncated: Bool) {
            self.headerLabel = headerLabel
            self.scopeLabel = scopeLabel
            self.counts = counts
            self.truncated = truncated
        }
    }

    public struct Counts: Decodable, Hashable, Sendable {
        public let returned: Int
        /// Matched before `limit` cut them.
        public let matched: Int
        /// Open among the matched.
        public let open: Int

        public init(returned: Int, matched: Int, open: Int) {
            self.returned = returned
            self.matched = matched
            self.open = open
        }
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
        if let header = try? container.decodeIfPresent(String.self, forKey: .headerLabel) {
            summary = Summary(
                headerLabel: header,
                scopeLabel: try? container.decodeIfPresent(String.self, forKey: .scopeLabel),
                counts: try? container.decodeIfPresent(Counts.self, forKey: .counts),
                truncated: (try? container.decodeIfPresent(Bool.self, forKey: .truncated)) ?? false
            )
        } else {
            summary = nil
        }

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
