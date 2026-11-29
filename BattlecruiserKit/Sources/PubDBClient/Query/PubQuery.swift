import Foundation

/// What the user is looking for: a search and the filters, sent as-is to
/// `/pubs` and `/pins`. The server does the filtering; this only names it, in
/// the same parameters the web's `lib/query.ts` builds.
public struct PubQuery: Hashable, Sendable {
    /// A name, street or brewery (`q`). Searching ignores the map's area.
    public var search = ""
    /// Look everywhere, not just the map's area.
    public var everywhere = false
    /// "pub" or "bar"; nil for both. Not sent while `kinds` is set.
    public var amenity: String? = PubQuery.defaultAmenity
    /// Venue kind keys from `/meta` (`taproom`, `oddity`…), any of which will
    /// do. Kinds cross the pub and bar groups, so they replace `amenity`.
    /// Needs server ask S18; until then the server ignores it.
    public var kinds: Set<String> = []
    /// 0 = Monday.
    public var openOnDay: Int?
    /// "HH:MM": open by this time.
    public var opensBefore: String?
    /// "HH:MM": still open at this time. Tonight, unless `openOnDay` is set
    /// (the server alone would take any day of the week).
    public var closesAfter: String?
    /// Feature keys, all of which must be "yes".
    public var features: Set<String> = []
    public var minRating: Int?
    public var hasPhoto = false
    public var listed = false
    public var maxGuinnessPence: Int?
    /// Include pubs that have shut (`status=any`).
    public var includeClosed = false
    /// How `/pubs` orders the list (`sortBy`, S35). Nil is the default (open first, nearest).
    public var sort: String?

    /// Pubs only until someone asks for bars (decision D4).
    public static let defaultAmenity = "pub"

    public init() {}

    var trimmedSearch: String {
        search.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Whether the map's area limits the list. Not when searching or "everywhere".
    public var usesArea: Bool {
        trimmedSearch.isEmpty && !everywhere
    }

    /// The same filters without the list's sort order, for `/pins` (which ignores `sortBy`).
    public var withoutSort: PubQuery {
        var copy = self
        copy.sort = nil
        return copy
    }

    /// How many filters are set, for "Reset" and "Clear filters". Sorting is apart from filters.
    public var activeFilterCount: Int {
        var count = features.count + kinds.count
        if !trimmedSearch.isEmpty { count += 1 }
        if amenity != Self.defaultAmenity { count += 1 }
        for flag in [hasPhoto, listed, includeClosed] where flag { count += 1 }
        for value in [openOnDay, minRating, maxGuinnessPence] as [Int?] where value != nil { count += 1 }
        for value in [opensBefore, closesAfter] where value != nil { count += 1 }
        return count
    }

    /// The night `now` belongs to in London, 0 = Monday. The small hours (before
    /// 6am, as the server counts them) belong to the night before.
    static func sessionDay(at now: Date) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/London") ?? .current
        let parts = calendar.dateComponents([.weekday, .hour], from: now)
        let day = ((parts.weekday ?? 2) + 5) % 7
        return (parts.hour ?? 12) < 6 ? (day + 6) % 7 : day
    }

    /// The filter parameters, without area, location or limit.
    func items(at now: Date = Date()) -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        func add(_ name: String, _ value: String?) {
            if let value { items.append(URLQueryItem(name: name, value: value)) }
        }
        add("q", trimmedSearch.isEmpty ? nil : trimmedSearch)
        add("amenity", kinds.isEmpty ? amenity : nil)
        add("kinds", kinds.isEmpty ? nil : kinds.sorted().joined(separator: ","))
        add("openOnDay", (openOnDay ?? (closesAfter == nil ? nil : Self.sessionDay(at: now))).map(String.init))
        add("opensBefore", opensBefore)
        add("closesAfter", closesAfter)
        add("features", features.isEmpty ? nil : features.sorted().joined(separator: ","))
        add("minRating", minRating.map(String.init))
        add("hasPhoto", hasPhoto ? "1" : nil)
        add("listed", listed ? "1" : nil)
        add("maxGuinnessPrice", maxGuinnessPence.map(String.init))
        add("sortBy", sort)
        add("status", includeClosed ? "any" : nil)
        return items
    }
}
