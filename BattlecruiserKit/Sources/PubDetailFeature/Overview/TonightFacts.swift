import SwiftUI
import DesignSystem
import PubDBModels

/// Tonight, as drinkers reported it, in sentences (U20): "Last orders at
/// 11:15pm", "Kicked out at 12:30am", "Garden closes at 9:30pm". The times are
/// the server's (S27). Nothing at all when nobody has said.
struct TonightFacts: View {
    let tonight: WeekRow?
    let gardenCloses: String?
    /// The server's sentence (S27); without it, the raw time is shown.
    var gardenClosesLabel: String? = nil

    var body: some View {
        if tonight?.bell != nil || tonight?.out != nil || gardenCloses != nil {
            VStack(alignment: .leading, spacing: Metrics.s) {
                SectionHeader("Tonight")
                if let bell = tonight?.bell {
                    fact("🔔", "Last orders at", ClockLabel.wrapped(bell.label), reports: bell)
                }
                if let out = tonight?.out {
                    fact("🚪", "Kicked out at", ClockLabel.wrapped(out.label), reports: out)
                }
                if let gardenClosesLabel {
                    HStack(spacing: Metrics.s) {
                        Text("🌳").accessibilityHidden(true)
                        Text(gardenClosesLabel).foregroundStyle(Palette.ink)
                    }
                    .font(Typography.body)
                    .accessibilityElement(children: .combine)
                } else if let gardenCloses {
                    fact("🌳", "Garden closes at", gardenCloses, reports: nil)
                }
            }
        }
    }

    private func fact(_ emoji: String, _ title: String, _ value: String, reports: NightFigure?) -> some View {
        HStack(spacing: Metrics.s) {
            Text(emoji).accessibilityHidden(true)
            Text(title).foregroundStyle(Palette.inkMuted)
            Text(value).fontWeight(.semibold).foregroundStyle(Palette.ink)
        }
        .font(Typography.body)
        .accessibilityElement(children: .combine)
        .accessibilityHint(reports.map { "\($0.reports) reports, last on \($0.latestLabel)" } ?? "")
    }
}
