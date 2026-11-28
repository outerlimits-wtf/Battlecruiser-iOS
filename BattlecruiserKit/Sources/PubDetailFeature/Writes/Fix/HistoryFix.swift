import SwiftUI
import DesignSystem
import PubDBModels

/// Fix mode's History, as the web's: the line of former names, Remove on the
/// ones that can come off, and a form to add one. How a stop comes off is the
/// server's to say (`TimelineStop.removal`, S6), never matched on the device.
struct HistoryFix: View {
    /// The spec's field for hiding an OSM stop: post its `hideValue` here.
    static let hideKey = "previous_name_removed"

    let timeline: [TimelineStop]
    /// The `previous_name` field, whose `parts` make the add form.
    let field: ContributableField
    let writer: FactWriter

    private var formerNames: [TimelineStop] { timeline.filter { !$0.isCurrent } }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            SectionHeader("History")
            if formerNames.isEmpty {
                Text("What did this used to be called, and when did it change?")
                    .font(Typography.body)
                    .foregroundStyle(Palette.inkMuted)
            }
            ForEach(Array(formerNames.enumerated()), id: \.offset) { _, stop in
                row(stop)
            }
            if !field.parts.isEmpty {
                Text("Add a former name")
                    .font(Typography.secondary.weight(.medium))
                    .foregroundStyle(Palette.inkMuted)
                    .accessibilityAddTraits(.isHeader)
                PartsForm(parts: field.parts, submitLabel: "Add") { value in
                    await writer.submit(field.key, value)
                }
            }
        }
    }

    private func row(_ stop: TimelineStop) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Metrics.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text(TimelineText.title(stop))
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                if let note = TimelineText.note(stop) {
                    Text(note).font(Typography.secondary).foregroundStyle(Palette.inkMuted)
                }
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            if let removal = stop.removal {
                Button("Remove", role: .destructive) { remove(removal) }
                    .font(Typography.secondary.weight(.semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(Palette.bad)
                    .accessibilityLabel("Remove \(stop.name)")
            }
        }
    }

    private func remove(_ removal: TimelineStop.Removal) {
        Task {
            switch removal {
            case .delete(let id): await writer.remove(id)
            case .hide(let value): await writer.submit(Self.hideKey, value)
            }
        }
    }
}
