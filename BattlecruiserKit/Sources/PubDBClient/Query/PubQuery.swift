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
    /// Only currently open pubs (`openNow=1`), so you can sort open pubs by rating, price, etc.
    public var openNow = false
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
    public var quizTonight = false
    public var karaokeTonight = false
    public var maxGuinnessPence: Int?
    /// Operator / brand names to include (matches brand or operator).
    public var brands: Set<String> = []
    /// Operator / brand names to exclude (exclude wins over include).
    public var excludedBrands: Set<String> = []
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

    /// How many filter groups are active, for the badge and Reset. Sorting and search are apart from filters.
    public var activeFilterCount: Int {
        var count = 0
        if amenity != Self.defaultAmenity || !kinds.isEmpty { count += 1 }
        if openNow || openOnDay != nil || opensBefore != nil || closesAfter != nil { count += 1 }
        if maxGuinnessPence != nil { count += 1 }
        if minRating != nil { count += 1 }
        if !features.isEmpty || hasPhoto || listed || quizTonight || karaokeTonight { count += 1 }
        if !brands.isEmpty || !excludedBrands.isEmpty { count += 1 }
        if includeClosed { count += 1 }
        return count
    }

    /// Resets all filters while keeping the current search text, sort order and everywhere mode.
    public mutating func clearFilters() {
        let keepSearch = search
        let keepSort = sort
        let keepEverywhere = everywhere
        self = PubQuery()
        search = keepSearch
        sort = keepSort
        everywhere = keepEverywhere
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
        add("openNow", openNow ? "1" : nil)
        add("openOnDay", (openOnDay ?? (closesAfter == nil ? nil : Self.sessionDay(at: now))).map(String.init))
        add("opensBefore", opensBefore)
        add("closesAfter", closesAfter)
        add("features", features.isEmpty ? nil : features.sorted().joined(separator: ","))
        add("minRating", minRating.map(String.init))
        add("hasPhoto", hasPhoto ? "1" : nil)
        add("listed", listed ? "1" : nil)
        add("quizTonight", quizTonight ? "1" : nil)
        add("karaokeTonight", karaokeTonight ? "1" : nil)
        add("maxGuinnessPrice", maxGuinnessPence.map(String.init))
        add("brand", brands.isEmpty ? nil : brands.sorted().joined(separator: ","))
        add("excludeBrand", excludedBrands.isEmpty ? nil : excludedBrands.sorted().joined(separator: ","))
        add("sortBy", sort)
        add("status", includeClosed ? "any" : nil)
        return items
    }
}
