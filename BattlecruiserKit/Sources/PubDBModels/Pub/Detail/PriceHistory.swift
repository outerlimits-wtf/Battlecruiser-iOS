import Foundation

/// Every Guinness price reported, oldest first, for the price graph, with the
/// graph's frame (S7): the £ band shared between pubs, the time window, the
/// heading and the change, so the app only plots.
public struct PriceHistory: Decodable, Hashable, Sendable {
    public struct Point: Decodable, Hashable, Sendable {
        public let pence: Int
        public let at: String
        public let formatted: String
    }

    /// The £ axis: £4–£8 unless this pub's prices fall outside it.
    public struct Band: Decodable, Hashable, Sendable {
        public struct Tick: Decodable, Hashable, Sendable {
            public let pence: Int
            public let label: String
        }

        public let minPence: Int
        public let maxPence: Int
        public let ticks: [Tick]
    }

    /// The time axis, and every 1 January inside it.
    public struct Window: Decodable, Hashable, Sendable {
        public struct Year: Decodable, Hashable, Sendable {
            public let at: String
            public let label: String
        }

        public let from: String
        public let to: String
        public let years: [Year]
    }

    /// First report to last: "▲ £0.40", "▼ £0.20", "No change".
    public struct Change: Decodable, Hashable, Sendable {
        public let pence: Int
        public let label: String
    }

    public let points: [Point]
    public let minPence: Int?
    public let maxPence: Int?
    /// Nil with no points, or from an older server.
    public let band: Band?
    public let window: Window?
    /// "6 reports since 4 Nov 2022"; nil with no points or from an older server.
    public let summaryLabel: String?
    /// Nil under two points.
    public let change: Change?

    private enum CodingKeys: String, CodingKey {
        case points, minPence, maxPence, band, window, summaryLabel, change
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        points = try container.decode([Point].self, forKey: .points)
        minPence = try container.decodeIfPresent(Int.self, forKey: .minPence)
        maxPence = try container.decodeIfPresent(Int.self, forKey: .maxPence)
        // The frame is extra: unreadable, the graph falls back to its own scale.
        band = try? container.decodeIfPresent(Band.self, forKey: .band)
        window = try? container.decodeIfPresent(Window.self, forKey: .window)
        summaryLabel = try? container.decodeIfPresent(String.self, forKey: .summaryLabel)
        change = try? container.decodeIfPresent(Change.self, forKey: .change)
    }
}
