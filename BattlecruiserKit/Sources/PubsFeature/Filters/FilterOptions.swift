import Foundation
import PubDBModels

/// The choices the rating, Guinness and sort controls offer: `/meta`'s lists,
/// else built-in copies for a server too old to send them or before `/meta`
/// has loaded.
enum FilterOptions {
    static func choices(from meta: Meta?) -> FilterChoices {
        meta?.filters ?? fallback
    }

    static func sorts(from meta: Meta?) -> [SortOption] {
        if let sorts = meta?.sorts, !sorts.isEmpty { return sorts }
        return fallbackSorts
    }

    /// Low ones too: the worst-rated pubs are half the fun.
    static let fallback = FilterChoices(
        ratingSteps: (1...9).map { .init(value: $0, label: "\($0)+") },
        guinnessSteps: [500, 550, 600, 650, 700].map {
            .init(pence: $0, label: String(format: "£%d.%02d", $0 / 100, $0 % 100))
        }
    )

    /// Mirrors `SORT_MENU` in pubdb `src/lib/sorts.ts` (S35).
    static let fallbackSorts: [SortOption] = [
        .init(key: nil, label: "Open first"),
        .init(key: "latest_close", label: "Latest open"),
        .init(key: "rating_desc", label: "Highest rated"),
        .init(key: "rating_asc", label: "Lowest rated"),
        .init(key: "price_asc", label: "Cheapest"),
        .init(key: "price_desc", label: "Most expensive"),
        .init(key: "distance", label: "Distance"),
    ]
}
