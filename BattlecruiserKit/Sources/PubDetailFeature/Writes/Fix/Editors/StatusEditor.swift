import SwiftUI
import UIKit
import DesignSystem
import PubDBModels

/// Temporary closures wait for an optional reopening date before submission.
/// Other status chips send immediately.
struct StatusEditor: View {
    let field: ContributableField
    let status: PubStatus?
    /// From `/meta` (S21), else the copy (`StatusState.states(from:)`).
    let states: [StatusState]
    let send: (String) -> Void

    @State private var values: [String: String] = [:]

    @State private var selectingClosure = false
    @State private var includesDate = false
    @State private var reopening = Date.now

    private var temporary: Bool { selectingClosure || status?.key == "temporarily_closed" }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.s) {
            chips(states.filter { !$0.isListingError })
            Text("Listing problem")
                .font(Typography.secondary.weight(.medium))
                .foregroundStyle(Palette.inkMuted)
                .accessibilityAddTraits(.isHeader)
            chips(states.filter(\.isListingError))
            if temporary {
                Toggle("Reopening date known", isOn: $includesDate)
                if includesDate {
                    DatePicker("Reopens", selection: $reopening, displayedComponents: .date)
                }
                details(state: "temporarily_closed")
            } else if let status, !status.serving, !StatusState.isListingError(status.key, in: states), !detailParts.isEmpty {
                details(state: status.key)
            }
        }
        .onChange(of: status?.key) {
            values = [:]
            selectingClosure = false
            includesDate = false
        }
    }

    private func chips(_ states: [StatusState]) -> some View {
        ChipFlow {
            ForEach(states) { state in
                let isOn = selectingClosure ? state.key == "temporarily_closed" : status?.key == state.key
                Button {
                    if state.key == "temporarily_closed" {
                        selectingClosure.toggle()
                    } else if !isOn {
                        selectingClosure = false
                        includesDate = false
                        if status?.key != state.key { send(state.key) }
                    }
                } label: {
                    Emoji.label(state.emoji, state.label)
                }
                .buttonStyle(ChipStyle(isSelected: isOn))
                .accessibilityLabel("Mark as \(state.label)")
            }
        }
    }

    /// The parts other than the state itself, which the chips already hold.
    private var detailParts: [FieldPart] { field.parts.filter { $0.kind != "status" && $0.key != "reopens" } }

    private func details(state: String) -> some View {
        let stateParts = field.parts.filter { $0.kind == "status" }
        var all = values
        for part in stateParts { all[part.key] = state }
        if stateParts.isEmpty { all["state"] = state }
        let date = temporary && includesDate ? reopening : nil
        let value = StructuredValue.json(field.parts, values: all, reopening: date)
        let canSend = value != nil && (hasAnyDetail || date != nil || (selectingClosure && status?.key != state))
        return VStack(alignment: .leading, spacing: Metrics.s) {
            ForEach(detailParts) { part in
                TextField(part.optional ? part.label : "\(part.label) (needed)", text: binding(part))
                    .font(Typography.body)
                    .keyboardType(part.kind == "year" ? .numberPad : .default)
                    .padding(Metrics.s)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.inputRadius))
                    .accessibilityLabel(part.label)
            }
            Button(temporary ? "Save temporary closure" : "Add") {
                if let value { send(value) }
            }
            .buttonStyle(ChipStyle(isSelected: canSend))
            .disabled(!canSend)
            .accessibilityHint("Submits the status details")
        }
    }

    private var hasAnyDetail: Bool {
        detailParts.contains { !(values[$0.key] ?? "").trimmingCharacters(in: .whitespaces).isEmpty }
    }

    private func binding(_ part: FieldPart) -> Binding<String> {
        Binding(
            get: { values[part.key] ?? "" },
            set: { new in
                values[part.key] = part.kind == "year" ? String(new.filter(\.isNumber).prefix(4)) : new
            }
        )
    }
}
