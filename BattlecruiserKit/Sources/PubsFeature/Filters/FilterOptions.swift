import Foundation
import PubDBModels

/// The choices the rating and Guinness filters offer: `/meta`'s `filters`,
/// else this copy of them, for a server too old to send them or before
/// `/meta` has loaded.
enum FilterOptions {
    static func choices(from meta: Meta?) -> FilterChoices {
        meta?.filters ?? fallback
    }

    /// Low ones too: the worst-rated pubs are half the fun.
    static let fallback = FilterChoices(
        ratingSteps: (1...9).map { .init(value: $0, label: "\($0)+") },
        guinnessSteps: [500, 550, 600, 650, 700].map {
            .init(pence: $0, label: String(format: "£%d.%02d", $0 / 100, $0 % 100))
        }
    )
}
