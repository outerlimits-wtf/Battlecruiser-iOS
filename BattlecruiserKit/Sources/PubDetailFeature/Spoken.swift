import Foundation
import PubDBModels

/// What VoiceOver says where the screen's text would read badly aloud.
///
/// The screen shows the server's labels as sent (decision D12). These only
/// rephrase them for speech: a grid of times read cell by cell means nothing,
/// "1h 24m" is read as letters, and an en dash is read as "dash".
public nonisolated enum Spoken {
    /// The price graph's change as said aloud: "▲ £0.40" is "up £0.40",
    /// "▼ £0.20" is "down £0.20"; anything else ("No change") as sent.
    public static func priceChange(_ label: String) -> String {
        if label.hasPrefix("▲") { return "up " + label.dropFirst().trimmingCharacters(in: .whitespaces) }
        if label.hasPrefix("▼") { return "down " + label.dropFirst().trimmingCharacters(in: .whitespaces) }
        return label
    }

    /// One night of the week table as a sentence:
    /// "Thursday, tonight: open 16:00 to 23:00, last orders 22:45, out not reported".
    public static func weekRow(_ row: WeekRow) -> String {
        let day = row.isTonight ? "\(row.dayLongLabel), tonight" : row.dayLongLabel
        let open = row.doorSays.map { "open " + range(ClockLabel.wrapped($0)) } ?? "hours unknown"
        let bell = "last orders " + (ClockLabel.wrapped(row.bell?.label) ?? "not reported")
        let out = "out " + (ClockLabel.wrapped(row.out?.label) ?? "not reported")
        return "\(day): \(open), \(bell), \(out)"
    }

    /// One day in the opening hours card: omits unreported bell/out times so
    /// VoiceOver doesn't repeat "not reported" on every row.
    public static func openingHoursRow(_ row: WeekRow) -> String {
        let day = row.isTonight ? "\(row.dayLongLabel), today" : row.dayLongLabel
        var parts = [row.doorSays.map { "open " + range(ClockLabel.wrapped($0)) } ?? "hours unknown"]
        if let bell = row.bell { parts.append("last orders " + ClockLabel.wrapped(bell.label)) }
        if let out = row.out { parts.append("out " + ClockLabel.wrapped(out.label)) }
        return "\(day): \(parts.joined(separator: ", "))"
    }

    /// Minutes until closing, in words: "1 hour, 24 minutes".
    public static func countdown(minutes: Int, locale: Locale = .current) -> String {
        Duration.seconds(minutes * 60).formatted(
            .units(allowed: [.hours, .minutes], width: .wide).locale(locale)
        )
    }

    /// "12:00–23:00" → "12:00 to 23:00".
    private static func range(_ text: String) -> String {
        text.replacingOccurrences(of: "–", with: " to ")
    }
}
