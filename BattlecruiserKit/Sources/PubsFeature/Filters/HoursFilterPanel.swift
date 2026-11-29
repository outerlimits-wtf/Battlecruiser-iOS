import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

/// "WHEN ARE YOU DRINKING": a day. How late is its own
/// pill (`LateFilterPanel`).
struct HoursFilterPanel: View {
    @Binding var query: PubQuery
    let weekdays: [Weekday]

    var body: some View {
        SectionHeader("When are you drinking")
        Text("Open on a day").font(Typography.secondary).foregroundStyle(Palette.inkMuted)
        ChipFlow {
            ForEach(weekdays) { weekday in
                Button(weekday.short) {
                    query.openOnDay = query.openOnDay == weekday.day ? nil : weekday.day
                }
                .buttonStyle(ChipStyle(isSelected: query.openOnDay == weekday.day))
                .accessibilityLabel(weekday.long)
            }
        }
    }
}
