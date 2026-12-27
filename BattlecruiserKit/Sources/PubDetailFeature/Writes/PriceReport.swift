import SwiftUI
import DesignSystem

/// Inline £ input and Report button inside `GuinnessCard`, checked against
/// `/meta`'s bounds before sending (the server checks again).
struct PriceReport: View {
    let min: Int
    let max: Int
    /// The price field takes a paid date (S23): show the When row.
    var datable = false
    var maxDays = PaidDate.fallbackMaxDays
    let onSubmit: (String, String?) -> Void

    @State private var input = ""
    @State private var error: String?
    @State private var paidOn = Date.now

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.s) {
            HStack(spacing: Metrics.s) {
                Text("£").foregroundStyle(Palette.inkMuted)
                TextField("Price of a Guinness, e.g. 5.60", text: $input)
                    .keyboardType(.decimalPad)
                Button("Report", action: report).buttonStyle(ChipStyle(isSelected: true))
            }
            .padding(Metrics.s)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.inputRadius))
            if datable {
                WhenRow(date: $paidOn, maxDays: maxDays)
            }
            if let error {
                Text(error).font(Typography.secondary).foregroundStyle(Palette.bad)
            }
        }
    }

    private func report() {
        guard let pence = GuinnessPrice.pence(from: input), (min...max).contains(pence) else {
            error = GuinnessPrice.outOfRange(input, min: min, max: max)
            return
        }
        error = nil
        onSubmit(String(pence), datable ? PaidDate.observedOn(paidOn, now: .now) : nil)
        input = ""
        paidOn = .now
    }
}
