import Charts
import SwiftUI
import DesignSystem
import PubDBModels

/// Every Guinness price reported, over time, as the web draws it: in the
/// server's frame (S7), the £ band shared between pubs with its ruled ticks,
/// the time window with its years, the heading and the change. The app only
/// plots. From an older server without the frame, Charts picks the scale.
struct PriceGraph: View {
    let history: PriceHistory

    private var points: [PriceHistory.Point] { history.points }

    var body: some View {
        let plotted = points.compactMap { point in
            Self.date(point.at).map { (date: $0, point: point) }
        }
        VStack(alignment: .leading, spacing: Metrics.s) {
            HStack(alignment: .firstTextBaseline) {
                Text(history.summaryLabel ?? "\(points.count) reports")
                    .font(Typography.sectionHeader)
                    .foregroundStyle(Palette.inkMuted)
                Spacer()
                if let change = history.change {
                    Text(change.label)
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(change.pence > 0 ? Palette.bad : change.pence < 0 ? Palette.good : Palette.inkMuted)
                }
            }
            chart(plotted)
                .frame(height: 140)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    @ViewBuilder
    private func chart(_ plotted: [(date: Date, point: PriceHistory.Point)]) -> some View {
        let base = Chart {
            ForEach(Array(plotted.enumerated()), id: \.offset) { index, entry in
                LineMark(x: .value("When", entry.date), y: .value("Pence", entry.point.pence))
                    .foregroundStyle(Palette.beer)
                PointMark(x: .value("When", entry.date), y: .value("Pence", entry.point.pence))
                    .foregroundStyle(Palette.beer)
                    .annotation(position: .top) {
                        if index == plotted.count - 1 {
                            Text(entry.point.formatted)
                                .font(Typography.micro)
                                .foregroundStyle(Palette.ink)
                        }
                    }
            }
        }
        if let band = history.band, let window = history.window,
           let from = Self.date(window.from), let to = Self.date(window.to), from < to {
            let ticks = band.ticks
            let years = window.years.compactMap { year in Self.date(year.at).map { (date: $0, label: year.label) } }
            base
                .chartYScale(domain: band.minPence...band.maxPence)
                .chartXScale(domain: from...to)
                .chartYAxis {
                    AxisMarks(position: .leading, values: ticks.map(\.pence)) { value in
                        AxisGridLine().foregroundStyle(Palette.inkFaint.opacity(0.3))
                        AxisValueLabel {
                            if let pence = value.as(Int.self), let tick = ticks.first(where: { $0.pence == pence }) {
                                Text(tick.label).font(Typography.micro).foregroundStyle(Palette.inkFaint)
                            }
                        }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: years.map(\.date)) { value in
                        AxisGridLine().foregroundStyle(Palette.inkFaint.opacity(0.3))
                        AxisValueLabel {
                            if let date = value.as(Date.self), let year = years.first(where: { $0.date == date }) {
                                Text(year.label).font(Typography.micro).foregroundStyle(Palette.inkFaint)
                            }
                        }
                    }
                }
        } else {
            base
                .chartYAxis(.hidden)
                .chartYScale(domain: .automatic(includesZero: false))
        }
    }

    /// "6 reports since 4 Nov 2022, ▲ £0.40, latest £6.20", from the server's labels.
    private var spoken: String {
        guard let last = points.last else { return "No reports" }
        let heading = history.summaryLabel ?? "\(points.count) reports"
        let change = history.change.map { Spoken.priceChange($0.label) }
        return [heading, change, "latest \(last.formatted)"].compactMap { $0 }.joined(separator: ", ")
    }

    /// The server's ISO time, for placing a point on the axis (not for display).
    static func date(_ iso: String) -> Date? {
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return withFraction.date(from: iso) ?? ISO8601DateFormatter().date(from: iso)
    }
}
