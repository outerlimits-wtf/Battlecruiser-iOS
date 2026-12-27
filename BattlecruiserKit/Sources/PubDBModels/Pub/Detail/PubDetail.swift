import Foundation

/// One pub in full, from `GET /pubs/{id}`. The server sends every summary field
/// plus the extras below in one flat object; `summary` holds the shared part so a
/// detail screen can start from the summary it already has and fill in the rest.
public struct PubDetail: Decodable, Hashable, Sendable, Identifiable {
    public let summary: PubSummary
    public let description: String?
    public let city: String?
    public let `operator`: String?
    public let brewery: String?
    public let contact: Contact
    public let hours: Hours
    /// Always seven rows, Monday first. The row with `isTonight` is tonight's session.
    public let weekTable: [WeekRow]
    public let gardenCloses: String?
    /// "Garden closes at 9:30pm" (S27); nil when unknown, or from an older server.
    public let gardenClosesLabel: String?
    /// Starts on the current name and runs backwards in time.
    public let timeline: [TimelineStop]
    /// Every feature with its yes/no/unknown answer. `summary.features` keeps only the yeses.
    public let features: [FeatureAnswer]
    /// Drinkers' reviews, in the server's order (newest first).
    public let reviews: [Review]
    /// Where the data came from. Displaying these is a licence condition.
    public let sources: [DataSource]
    /// Every photo, gallery order, the cover photo first. Empty with none.
    public let photos: [Photo]
    public let priceHistory: PriceHistory?
    public let heritage: Heritage?
    /// Facts drinkers added, newest first.
    public let contributions: [Contribution]
    /// Short weekdays ("Tue") for quiz and karaoke night, when known.
    public let quizNightDay: String?
    public let karaokeNightDay: String?
    /// When someone last confirmed the details, and when the scrape last ran.
    public let checkedAt: String?
    public let lastScrapedAt: String?
    /// "26 Aug 2026" for each (S7); nil when the date is.
    public let checkedAtLabel: String?
    public let lastScrapedAtLabel: String?
    /// "Crowd-sourced by 3 people" (S7).
    public let contributorLabel: String?
    /// The raw OpenStreetMap tags; drawn only from an older server without `osmFacts`.
    public let osmTags: [String: String]
    /// "Everything else we know", ready to list (S7). Nil from an older server.
    public let osmFacts: [OSMFact]?
    /// Each contributable field's current value, by key, for prefilling the
    /// Fix panel (S4). Empty from an older server.
    public let editable: [String: EditableValue]
    /// The night a report made now belongs to (S3).
    public let session: NightSession?

    public var reopensLabel: String? { summary.reopensLabel ?? summary.status.reopensLabel }
    public var id: String { summary.id }

    private enum CodingKeys: String, CodingKey {
        case description, city, `operator`, brewery, contact, hours, weekTable,
             gardenCloses, gardenClosesLabel, timeline, features, reviews, sources, photos, priceHistory,
             heritage, contributions, quizNightDay, karaokeNightDay, checkedAt,
             lastScrapedAt, osmTags, editable, session, checkedAtLabel,
             lastScrapedAtLabel, contributorLabel, osmFacts
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        description = try container.decodeIfPresent(String.self, forKey: .description)
        city = try container.decodeIfPresent(String.self, forKey: .city)
        `operator` = try container.decodeIfPresent(String.self, forKey: .operator)
        brewery = try container.decodeIfPresent(String.self, forKey: .brewery)
        contact = try container.decode(Contact.self, forKey: .contact)
        hours = try container.decode(Hours.self, forKey: .hours)
        weekTable = try container.decode([WeekRow].self, forKey: .weekTable)
        gardenCloses = try container.decodeIfPresent(String.self, forKey: .gardenCloses)
        gardenClosesLabel = try container.decodeIfPresent(String.self, forKey: .gardenClosesLabel)
        timeline = try container.decode([TimelineStop].self, forKey: .timeline)
        features = try container.decode([FeatureAnswer].self, forKey: .features)
        reviews = try Self.decodeReviews(from: container)
        sources = try container.decode([DataSource].self, forKey: .sources)
        // Extras: missing or unreadable, they cost a section, never the pub.
        photos = (try? container.decodeIfPresent([Photo].self, forKey: .photos)) ?? []
        priceHistory = try? container.decodeIfPresent(PriceHistory.self, forKey: .priceHistory)
        heritage = try? container.decodeIfPresent(Heritage.self, forKey: .heritage)
        contributions = (try? container.decodeIfPresent([Contribution].self, forKey: .contributions)) ?? []
        quizNightDay = try? container.decodeIfPresent(String.self, forKey: .quizNightDay)
        karaokeNightDay = try? container.decodeIfPresent(String.self, forKey: .karaokeNightDay)
        checkedAt = try? container.decodeIfPresent(String.self, forKey: .checkedAt)
        lastScrapedAt = try? container.decodeIfPresent(String.self, forKey: .lastScrapedAt)
        checkedAtLabel = try? container.decodeIfPresent(String.self, forKey: .checkedAtLabel)
        lastScrapedAtLabel = try? container.decodeIfPresent(String.self, forKey: .lastScrapedAtLabel)
        contributorLabel = try? container.decodeIfPresent(String.self, forKey: .contributorLabel)
        osmTags = (try? container.decodeIfPresent([String: String].self, forKey: .osmTags)) ?? [:]
        osmFacts = try? container.decodeIfPresent([OSMFact].self, forKey: .osmFacts)
        editable = (try? container.decodeIfPresent([String: EditableValue].self, forKey: .editable)) ?? [:]
        session = try? container.decodeIfPresent(NightSession.self, forKey: .session)

        // The detail payload's `features` carries every answer, so decoding a
        // summary from it would wrongly list "no" and "unknown" as features the
        // pub has. Keep the summary true to its meaning: yeses only.
        var summary = try PubSummary(from: decoder)
        summary.features = features
            .filter { $0.value == .yes }
            .map { LabelledSymbol(key: $0.key, label: $0.label, symbol: $0.symbol) }
        self.summary = summary
    }

    /// Reviews are extra to the core of a pub: a missing list, or one review
    /// that can't be read, must not cost the user the whole detail. Lossy in
    /// the same way as `PubList`.
    private static func decodeReviews(from container: KeyedDecodingContainer<CodingKeys>) throws -> [Review] {
        guard container.contains(.reviews), try !container.decodeNil(forKey: .reviews) else {
            return []
        }
        var elements = try container.nestedUnkeyedContainer(forKey: .reviews)
        var reviews: [Review] = []
        while !elements.isAtEnd {
            do {
                reviews.append(try elements.decode(Review.self))
            } catch {
                _ = try elements.decode(SkippedElement.self)
            }
        }
        return reviews
    }
}
