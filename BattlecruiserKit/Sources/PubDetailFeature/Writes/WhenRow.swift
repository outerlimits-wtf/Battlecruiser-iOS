import SwiftUI
import DesignSystem

/// "When: Today" on a price form (U1): the day the price was paid, today by
/// default, any earlier day back to the server's limit, never the future.
struct WhenRow: View {
    @Binding var date: Date
    /// `/meta`'s `limits.maxObservedDays` (S23).
    let maxDays: Int

    var body: some View {
        DatePicker(selection: $date, in: PaidDate.range(maxDays: maxDays, now: .now), displayedComponents: .date) {
            Text("When")
                .font(Typography.secondary.weight(.medium))
                .foregroundStyle(Palette.inkMuted)
        }
        .datePickerStyle(.compact)
        .accessibilityHint("The day you paid it. Today unless you change it.")
    }
}

/// The day a price was paid, as the server takes it (S23).
enum PaidDate {
    /// Earliest to today, in the phone's calendar.
    static func range(maxDays: Int, now: Date, calendar: Calendar = .current) -> ClosedRange<Date> {
        let today = calendar.startOfDay(for: now)
        let earliest = calendar.date(byAdding: .day, value: -max(maxDays, 0), to: today) ?? today
        return earliest...now
    }

    /// "2026-11-27" for an earlier day; nil for today (the server's "now").
    static func observedOn(_ date: Date, now: Date, calendar: Calendar = .current) -> String? {
        guard !calendar.isDate(date, inSameDayAs: now), date < now else { return nil }
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else { return nil }
        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// Used when `/meta` hasn't said: the server's limit as of S23.
    static let fallbackMaxDays = 1826
}
