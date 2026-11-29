import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// Change the handle. The server decides what's allowed and says why not.
struct HandleEditor: View {
    let session: SessionModel
    @State private var handle: String
    @Environment(\.dismiss) private var dismiss
    /// The server's (`meta.limits.username`, S13); the checks it makes on save.
    private let rules: Limits.UsernameRules?

    /// Before `/meta` loads: the limits as published on 2026-11-29.
    static let fallbackLength = 2...22

    private var length: ClosedRange<Int> {
        rules.map { $0.min...max($0.min, $0.max) } ?? Self.fallbackLength
    }

    init(session: SessionModel, current: String, rules: Limits.UsernameRules? = nil) {
        self.session = session
        self.rules = rules
        _handle = State(initialValue: current)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            Text("Your handle").font(Typography.title).foregroundStyle(Palette.ink)
            HStack(spacing: 2) {
                Text("@").foregroundStyle(Palette.inkMuted)
                TextField("handle", text: $handle)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: handle) { _, value in
                        if value.count > length.upperBound { handle = String(value.prefix(length.upperBound)) }
                    }
                Button {
                    Task {
                        if let rolled = await session.randomHandle() { handle = rolled }
                    }
                } label: {
                    Text("🎲").font(.title3)
                }
                .buttonStyle(.plain)
                .disabled(session.isWorking)
                .accessibilityLabel("Random handle")
                .accessibilityHint("Fills in a free, pub-shaped handle. Save to keep it.")
            }
            .font(.body)
            .padding(Metrics.m)
            .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: Metrics.inputRadius))
            Text("Lowercase, numbers and underscores. It goes on everything you add. Stuck? Roll the 🎲.")
                .font(Typography.secondary)
                .foregroundStyle(Palette.inkMuted)
            if let message = session.message {
                Text(message).font(Typography.secondary).foregroundStyle(Palette.bad)
            }
            HStack {
                Button("Cancel") { dismiss() }.buttonStyle(ChipStyle())
                Spacer()
                Button(session.isWorking ? "Saving…" : "Save") {
                    Task {
                        if await session.rename(to: handle) { dismiss() }
                    }
                }
                .buttonStyle(ChipStyle(isSelected: true))
                .disabled(session.isWorking || handle.count < length.lowerBound)
            }
        }
        .padding(Metrics.xl)
        .presentationDetents([.medium])
    }
}
