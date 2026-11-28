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

    /// The contribution open for correction, if any.
    @State private var editingID: Int?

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
                if let id = stop.contributionId, id == editingID {
                    edit(stop, id: id)
                } else {
                    row(stop)
                }
            }
            if !field.parts.isEmpty, editingID == nil {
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
            if case .delete(let id) = stop.removal, !field.parts.isEmpty {
                Button("Edit") { editingID = id }
                    .font(Typography.secondary.weight(.semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(Palette.beer)
                    .accessibilityLabel("Edit \(stop.name)")
            }
            if let removal = stop.removal {
                Button("Remove", role: .destructive) { remove(removal) }
                    .font(Typography.secondary.weight(.semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(Palette.bad)
                    .accessibilityLabel("Remove \(stop.name)")
            }
        }
    }

    /// The form filled in. The year is the one the name changed, as the web
    /// says, so it comes from the end of the span.
    private func edit(_ stop: TimelineStop, id: Int) -> some View {
        let initial = HistoryEdit.values(for: stop)
        return VStack(alignment: .leading, spacing: Metrics.s) {
            Text("Correcting **\(stop.name)**. The year is the one the name changed, not the one it started.")
                .font(Typography.secondary)
                .foregroundStyle(Palette.inkMuted)
            PartsForm(parts: field.parts, initial: initial, submitLabel: "Save") { value in
                // Unchanged: nothing to send.
                if value == StructuredValue.json(field.parts, values: initial) {
                    editingID = nil
                    return true
                }
                // Nothing is versioned: the new name goes in, then the old row comes out.
                guard await writer.submit(field.key, value), await writer.remove(id) else { return false }
                editingID = nil
                return true
            }
            Button("Cancel") { editingID = nil }
                .buttonStyle(ChipStyle())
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

/// What a stop holds, as `previous_name`'s parts (`name`, `year`, `owner`,
/// the keys the spec gives them), to fill the edit form.
enum HistoryEdit {
    static func values(for stop: TimelineStop) -> [String: String] {
        var values = ["name": stop.name]
        if let year = year(in: stop.untilLabel) { values["year"] = year }
        if let owner = stop.owner, !owner.isEmpty { values["owner"] = owner }
        return values
    }

    /// The first four-digit year in a label ("1988", "c. 1988").
    static func year(in label: String?) -> String? {
        guard let label, let range = label.range(of: "[0-9]{4}", options: .regularExpression) else { return nil }
        return String(label[range])
    }
}
