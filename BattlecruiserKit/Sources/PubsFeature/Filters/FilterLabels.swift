import Foundation
import PubDBClient
import PubDBModels

/// What each filter pill says, so it reads as the filter it has set, as on the web.
enum FilterLabels {
    /// The type picked ("Oddity", "Taproom +2"), else the group.
    static func kind(_ query: PubQuery, all: [VenueKind] = []) -> String {
        if !query.kinds.isEmpty {
            // In /meta's order, so the name shown doesn't jump about.
            let first = all.first { query.kinds.contains($0.key) }?.label ?? "Type"
            return query.kinds.count == 1 ? first : "\(first) +\(query.kinds.count - 1)"
        }
        switch query.amenity {
        case "pub": return "Pubs"
        case "bar": return "Bars"
        default: return "Pubs & bars"
        }
    }

    /// "Open Mon", "Has hours", else "Hours".
    static func hours(_ query: PubQuery, weekdays: [Weekday]) -> String {
        if let day = query.openOnDay {
            return "Open \(weekdays.first { $0.day == day }?.short ?? "that day")"
        }
        if query.hasHours { return "Has hours" }
        return "Hours"
    }

    /// "Open till 1am", else "Open late".
    static func late(_ query: PubQuery) -> String {
        guard let time = query.closesAfter else { return "Open late" }
        return "Open till \(LateSteps.label(for: time))"
    }

    static func features(_ query: PubQuery, all: [LabelledSymbol]) -> String {
        switch query.features.count {
        case 0: return "Features"
        case 1: return all.first { query.features.contains($0.key) }?.label ?? "1 feature"
        case let count: return "\(count) features"
        }
    }

    static func rating(_ query: PubQuery) -> String {
        query.minRating.map { "\($0)+ ★" } ?? "Rating"
    }

    static func guinness(_ query: PubQuery, steps: [FilterChoices.GuinnessStep] = FilterOptions.fallback.guinnessSteps) -> String {
        guard let pence = query.maxGuinnessPence else { return "Guinness" }
        let label = steps.first { $0.pence == pence }?.label
            ?? String(format: "£%d.%02d", pence / 100, pence % 100)
        return "Under \(label)"
    }

    /// Whether a panel's pill shows as set.
    static func isActive(_ panel: FilterPanel, in query: PubQuery) -> Bool {
        switch panel {
        case .kind: query.amenity != PubQuery.defaultAmenity || !query.kinds.isEmpty
        case .late: query.closesAfter != nil || query.latestClose
        case .hours: query.openOnDay != nil || query.hasHours
        case .features: !query.features.isEmpty
        case .rating: query.minRating != nil
        case .guinness: query.maxGuinnessPence != nil
        }
    }
}
