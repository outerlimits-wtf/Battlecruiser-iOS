import SwiftUI
import DesignSystem
import PubDBModels

/// A structured value's boxes, one per meta `part` (S5), sent as one JSON
/// object. Used for a former name: name, the year it changed, and the owner.
struct PartsForm: View {
    let parts: [FieldPart]
    let submitLabel: String
    /// Whether it went; the boxes clear when it did.
    let onSubmit: (String) async -> Bool

    @State private var values: [String: String]
    @State private var isSending = false

    init(parts: [FieldPart], initial: [String: String] = [:], submitLabel: String, onSubmit: @escaping (String) async -> Bool) {
        self.parts = parts
        self.submitLabel = submitLabel
        self.onSubmit = onSubmit
        _values = State(initialValue: initial)
    }

    var body: some View {
        let value = StructuredValue.json(parts, values: values)
        VStack(alignment: .leading, spacing: Metrics.s) {
            ForEach(parts) { part in
                TextField(part.optional ? part.label : "\(part.label) (needed)", text: binding(part))
                    .font(Typography.body)
                    .keyboardType(part.kind == "year" ? .numberPad : .default)
                    .padding(Metrics.s)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.inputRadius))
                    .accessibilityLabel(part.label)
            }
            Button(isSending ? "Sending…" : submitLabel) {
                guard let value else { return }
                isSending = true
                Task {
                    if await onSubmit(value) { values = [:] }
                    isSending = false
                }
            }
            .buttonStyle(ChipStyle(isSelected: value != nil))
            .disabled(value == nil || isSending)
        }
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
