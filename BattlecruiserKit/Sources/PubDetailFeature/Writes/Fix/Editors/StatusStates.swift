import Foundation
import PubDBModels

/// The states a pub can be in, for the "Still there?" chips: `/meta`'s
/// `statuses` (S21), or, from a server older than that, `fallback`, a copy of
/// the web's seven.
struct StatusState: Identifiable, Hashable {
    let key: String
    let label: String
    let emoji: String
    /// About our record, not the pub: a second listing, or never a pub.
    let isListingError: Bool

    var id: String { key }

    /// Meta's states, in its order; the copy below for an older server.
    static func states(from meta: Meta?) -> [StatusState] {
        guard let statuses = meta?.statuses, !statuses.isEmpty else { return fallback }
        return statuses.map {
            StatusState(key: $0.key, label: $0.label, emoji: $0.symbol.emoji, isListingError: $0.listingError)
        }
    }

    /// The web's seven, as of November 2026, for a server without S21.
    static let fallback: [StatusState] = [
        StatusState(key: "open", label: "Open", emoji: "🍺", isListingError: false),
        StatusState(key: "temporarily_closed", label: "Shut for now", emoji: "🚧", isListingError: false),
        StatusState(key: "closed", label: "Closed down", emoji: "🪦", isListingError: false),
        StatusState(key: "demolished", label: "Demolished", emoji: "💥", isListingError: false),
        StatusState(key: "converted", label: "Converted", emoji: "🏢", isListingError: false),
        StatusState(key: "duplicate", label: "Duplicate listing", emoji: "👯", isListingError: true),
        StatusState(key: "broken", label: "Broken listing", emoji: "🚫", isListingError: true),
    ]

    static func isListingError(_ key: String, in states: [StatusState]) -> Bool {
        states.first { $0.key == key }?.isListingError ?? false
    }
}

/// The JSON object a structured value is sent as (S5): one key per part, in
/// meta's `parts`. A `year` part goes as a number, an empty optional part as
/// null. Nil when a required part is missing or a year isn't four digits.
enum StructuredValue {
    static func json(_ parts: [FieldPart], values: [String: String], reopening: Date? = nil) -> String? {
        var object: [String: Any] = [:]
        for part in parts {
            let raw = (values[part.key] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            if raw.isEmpty {
                guard part.optional else { return nil }
                object[part.key] = NSNull()
            } else if part.kind == "year" {
                guard raw.count == 4, let year = Int(raw) else { return nil }
                object[part.key] = year
            } else {
                guard !raw.contains("|") else { return nil }
                object[part.key] = raw
            }
        }
        if !parts.contains(where: { $0.kind == "status" }), let state = values["state"] {
            object["state"] = state
        }
        if let reopening {
            let style = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()
            object["reopens"] = reopening.formatted(style)
        }
        guard let data = try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys]) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
