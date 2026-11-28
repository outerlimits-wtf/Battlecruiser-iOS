import SwiftUI
import DesignSystem
import PubDBClient

/// "HOW LATE": still open at a time tonight (or on the day picked under
/// Hours), and the latest closing first.
struct LateFilterPanel: View {
    @Binding var query: PubQuery

    var body: some View {
        SectionHeader("Still open at")
        ChipFlow {
            ForEach(LateSteps.times, id: \.self) { time in
                Button(LateSteps.label(for: time).prefix(1).uppercased() + LateSteps.label(for: time).dropFirst()) {
                    query.closesAfter = query.closesAfter == time ? nil : time
                }
                .buttonStyle(ChipStyle(isSelected: query.closesAfter == time))
            }
            Button("Any") { query.closesAfter = nil }
                .buttonStyle(ChipStyle(isSelected: query.closesAfter == nil))
        }
        Text(query.openOnDay == nil ? "Tonight. Pick a day under Hours for another night." : "On the day picked under Hours.")
            .font(Typography.secondary)
            .foregroundStyle(Palette.inkMuted)
        Toggle("Latest closing first", isOn: $query.latestClose)
            .font(Typography.body)
            .tint(Palette.good)
    }
}

/// The times "Open late" offers, sent as "HH:MM" and shown as people say them.
enum LateSteps {
    static let times = ["23:00", "00:00", "01:00", "02:00", "03:00"]

    /// "11pm", "Midnight", "1am", "12:30am".
    static func label(for time: String) -> String {
        let parts = time.split(separator: ":").compactMap { Int($0) }
        let hour = parts.first ?? 0, minute = parts.count > 1 ? parts[1] : 0
        if hour == 0 && minute == 0 { return "midnight" }
        let suffix = hour < 12 ? "am" : "pm"
        let twelve = hour % 12 == 0 ? 12 : hour % 12
        return minute == 0 ? "\(twelve)\(suffix)" : String(format: "%d:%02d%@", twelve, minute, suffix)
    }
}
