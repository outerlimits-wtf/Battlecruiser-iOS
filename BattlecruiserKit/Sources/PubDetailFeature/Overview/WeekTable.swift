import SwiftUI
import DesignSystem
import PubDBModels

/// "OPENING HOURS": collapsed to today's hours by default, tap to expand the
/// full week. Last-orders (bell) and kicked-out (out) times are shown quietly
/// only when actual reports exist — never as empty columns.
struct WeekTable: View {
    let rows: [WeekRow]
    /// Short weekday strings ("Tue") for quiz and karaoke nights, when known.
    var quizNightDay: String? = nil
    var karaokeNightDay: String? = nil
    /// Opens the quick sheet to share last orders, kicked-out or garden close.
    var onReportNight: (() -> Void)? = nil
    /// Opens Fix mode (or prompts sign-in) so the user can correct hours.
    var onEditHours: (() -> Void)? = nil

    @State private var isExpanded = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var hasAnyData: Bool {
        rows.contains { $0.doorSays != nil || $0.bell != nil || $0.out != nil }
    }

    private var today: WeekRow? {
        rows.first(where: \.isTonight) ?? rows.first
    }

    private var reports: Int {
        rows.reduce(0) { $0 + ($1.bell?.reports ?? 0) + ($1.out?.reports ?? 0) }
    }

    var body: some View {
        if hasAnyData, let today {
            VStack(alignment: .leading, spacing: 0) {
                headerButton(today)
                if isExpanded {
                    Divider()
                        .overlay(Palette.inkFaint.opacity(0.2))
                        .padding(.vertical, Metrics.m)
                    weekList
                    if reports > 0 {
                        Text("Last orders and kicked-out times are the middle of \(reports) \(reports == 1 ? "report" : "reports") from people who were there.")
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkMuted)
                            .padding(.top, Metrics.m)
                    }
                    if let onEditHours {
                        Button(action: onEditHours) {
                            Label("Edit opening hours", systemImage: "pencil")
                                .font(Typography.secondary.weight(.semibold))
                                .foregroundStyle(Palette.beer)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, Metrics.m)
                    }
                }
                if let onReportNight {
                    Divider()
                        .overlay(Palette.inkFaint.opacity(0.2))
                        .padding(.vertical, Metrics.m)
                    Button {
                        Haptics.tap()
                        onReportNight()
                    } label: {
                        HStack(spacing: Metrics.m) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Been in recently?")
                                    .font(Typography.secondary.weight(.semibold))
                                    .foregroundStyle(Palette.ink)
                                Text("Share last orders, kicked-out or garden close")
                                    .font(Typography.micro)
                                    .foregroundStyle(Palette.inkMuted)
                            }
                            Spacer(minLength: Metrics.s)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Palette.inkFaint)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(Metrics.l)
            .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
        }
    }

    private func headerButton(_ today: WeekRow) -> some View {
        Button {
            if reduceMotion {
                isExpanded.toggle()
            } else {
                withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
            }
        } label: {
            HStack(alignment: .center, spacing: Metrics.m) {
                VStack(alignment: .leading, spacing: 4) {
                    SectionHeader("Opening hours")
                    if dynamicTypeSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Today")
                                .font(Typography.rowTitle)
                                .foregroundStyle(Palette.ink)
                            hoursText(today.doorSays, highlight: false)
                        }
                    } else {
                        HStack(alignment: .firstTextBaseline, spacing: Metrics.s) {
                            Text("Today")
                                .font(Typography.rowTitle)
                                .foregroundStyle(Palette.ink)
                            hoursText(today.doorSays, highlight: false)
                        }
                    }
                    if today.bell != nil || today.out != nil {
                        nightSummary(for: today, verbose: true)
                    }
                    let todayEvents = events(for: today)
                    if !todayEvents.isEmpty {
                        eventPills(todayEvents, highlight: true)
                            .padding(.top, 2)
                    }
                }
                Spacer(minLength: Metrics.s)
                HStack(spacing: 4) {
                    if !dynamicTypeSize.isAccessibilitySize {
                        Text(isExpanded ? "Hide" : "Full week")
                            .font(Typography.secondary.weight(.semibold))
                    }
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(Typography.secondary.weight(.semibold))
                }
                .foregroundStyle(Palette.inkMuted)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Opening hours. \(Spoken.openingHoursRow(today))")
        .accessibilityHint(isExpanded ? "Hides the full week" : "Shows the full week")
    }

    private var weekList: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(rows) { row in
                dayRow(row)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Spoken.openingHoursRow(row))
            }
        }
    }

    private func dayRow(_ row: WeekRow) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            if dynamicTypeSize.isAccessibilitySize {
                Text(row.isTonight ? "\(row.dayLongLabel) · Today" : row.dayLongLabel)
                    .font(Typography.body.weight(row.isTonight ? .semibold : .medium))
                    .foregroundStyle(row.isTonight ? Palette.beer : Palette.ink)
                hoursText(row.doorSays, highlight: row.isTonight)
                if row.bell != nil || row.out != nil {
                    nightSummary(for: row, verbose: true)
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: Metrics.m) {
                    Text(row.dayLabel)
                        .font(Typography.body.weight(row.isTonight ? .semibold : .medium))
                        .foregroundStyle(row.isTonight ? Palette.beer : Palette.inkMuted)
                        .frame(width: 36, alignment: .leading)
                    hoursText(row.doorSays, highlight: row.isTonight)
                    Spacer(minLength: Metrics.s)
                    if row.isTonight {
                        Text("Today")
                            .font(Typography.micro.weight(.semibold))
                            .foregroundStyle(Palette.beer)
                    }
                }
                if row.bell != nil || row.out != nil {
                    nightSummary(for: row, verbose: false)
                        .padding(.leading, 36 + Metrics.m)
                }
                let rowEvents = events(for: row)
                if !rowEvents.isEmpty {
                    eventPills(rowEvents, highlight: row.isTonight)
                        .padding(.leading, 36 + Metrics.m)
                        .padding(.top, 2)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Metrics.s)
        .padding(.vertical, 6)
        .background(
            row.isTonight ? Palette.beerSoft : .clear,
            in: RoundedRectangle(cornerRadius: 8)
        )
    }

    private func hoursText(_ doorSays: String?, highlight: Bool) -> some View {
        let label = ClockLabel.wrapped(doorSays)
        return Text(label ?? "Not known")
            .font(Typography.body.monospacedDigit().weight(highlight ? .semibold : .regular))
            .foregroundStyle(highlight ? Palette.beer : (label == nil ? Palette.inkFaint : Palette.ink))
    }

    private func events(for row: WeekRow) -> [String] {
        var list: [String] = []
        if let q = quizNightDay, q.caseInsensitiveCompare(row.dayLabel) == .orderedSame {
            list.append(row.isTonight ? "Quiz tonight" : "Quiz night")
        }
        if let k = karaokeNightDay, k.caseInsensitiveCompare(row.dayLabel) == .orderedSame {
            list.append(row.isTonight ? "Karaoke tonight" : "Karaoke")
        }
        return list
    }

    private func eventPills(_ events: [String], highlight: Bool) -> some View {
        HStack(spacing: 6) {
            ForEach(events, id: \.self) { label in
                Text(label)
                    .font(Typography.micro.weight(highlight ? .semibold : .medium))
                    .foregroundStyle(highlight ? Palette.beer : Palette.inkMuted)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2.5)
                    .background(
                        highlight ? Palette.beerSoft : Palette.surface,
                        in: Capsule()
                    )
            }
        }
    }

    private func nightSummary(for row: WeekRow, verbose: Bool) -> some View {
        HStack(spacing: Metrics.m) {
            if let bell = row.bell {
                Text(verbose ? "🔔 Last orders \(ClockLabel.wrapped(bell.label))" : "🔔 \(ClockLabel.wrapped(bell.label))")
            }
            if let out = row.out {
                Text(verbose ? "🚪 Out \(ClockLabel.wrapped(out.label))" : "🚪 \(ClockLabel.wrapped(out.label))")
            }
        }
        .font(Typography.secondary.monospacedDigit())
        .foregroundStyle(Palette.inkMuted)
    }
}
