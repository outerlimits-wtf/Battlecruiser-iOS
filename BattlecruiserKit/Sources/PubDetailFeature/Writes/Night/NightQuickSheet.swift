import SwiftUI
import DesignSystem
import PubDBModels

/// Compact sheet opened from the Opening Hours card's "Been in recently?" CTA.
/// Lets drinkers report last orders, kicked-out time, or garden close in one tap
/// ("Just now") or pick a specific night and time.
struct NightQuickSheet: View {
    let pubName: String
    let fields: [ContributableField]
    let weekdays: [Weekday]
    let session: NightSession?
    let onSend: (String, String) -> Void

    @State private var pickingField: ContributableField?
    @State private var gardenTime = "22:00"
    @State private var isPickingGarden = false
    @Environment(\.dismiss) private var dismiss

    private var lastOrdersField: ContributableField? {
        fields.first { $0.key == "last_orders" }
    }
    private var kickedOutField: ContributableField? {
        fields.first { $0.key == "kicked_out" }
    }
    private var gardenCloseField: ContributableField? {
        fields.first { $0.key == "garden_closes" }
    }

    var body: some View {
        NavigationStack {
            List {
                if session != nil {
                    Section {
                        if let field = lastOrdersField {
                            quickRow(
                                icon: "bell",
                                title: "Last orders",
                                subtitle: "When the bell went",
                                onJustNow: {
                                    Haptics.medium()
                                    onSend(field.key, NightReport.justNow())
                                    dismiss()
                                },
                                onPick: { pickingField = field }
                            )
                        }
                        if let field = kickedOutField {
                            quickRow(
                                icon: "door.left.hand.open",
                                title: "Kicked out",
                                subtitle: "When they actually shut the doors",
                                onJustNow: {
                                    Haptics.medium()
                                    onSend(field.key, NightReport.justNow())
                                    dismiss()
                                },
                                onPick: { pickingField = field }
                            )
                        }
                        if let field = gardenCloseField {
                            quickRow(
                                icon: "leaf",
                                title: "Garden close",
                                subtitle: "When the beer garden shuts",
                                onJustNow: {
                                    Haptics.medium()
                                    onSend(field.key, currentTimeString())
                                    dismiss()
                                },
                                onPick: {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        isPickingGarden.toggle()
                                    }
                                }
                            )
                            if isPickingGarden {
                                VStack(alignment: .leading, spacing: Metrics.s) {
                                    TimeStepPicker(label: "Garden closes at", time: $gardenTime)
                                    Button("Save garden close") {
                                        Haptics.medium()
                                        onSend(field.key, gardenTime)
                                        dismiss()
                                    }
                                    .buttonStyle(ChipStyle(isSelected: true))
                                }
                                .padding(.vertical, Metrics.xs)
                            }
                        }
                    } header: {
                        if let session {
                            Text("Tonight · \(session.long)")
                        }
                    } footer: {
                        Text("Tap “Just now” if you're there, or tap a row to pick another night or time.")
                    }
                }
            }
            .navigationTitle("Share a time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $pickingField) { field in
                NightFormSheet(
                    field: field,
                    weekdays: weekdays,
                    session: session,
                    send: { value in
                        onSend(field.key, value)
                        dismiss()
                    }
                )
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func quickRow(
        icon: String,
        title: String,
        subtitle: String,
        onJustNow: @escaping () -> Void,
        onPick: @escaping () -> Void
    ) -> some View {
        HStack(spacing: Metrics.m) {
            Button(action: onPick) {
                HStack(spacing: Metrics.m) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Palette.inkMuted)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(Typography.body.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                        Text(subtitle)
                            .font(Typography.micro)
                            .foregroundStyle(Palette.inkMuted)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer(minLength: Metrics.s)

            Button("Just now", action: onJustNow)
                .font(Typography.secondary.weight(.semibold))
                .foregroundStyle(Palette.beer)
                .padding(.horizontal, Metrics.m)
                .padding(.vertical, 6)
                .background(Palette.beerSoft, in: Capsule())
                .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }

    private func currentTimeString() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_GB")
        formatter.timeZone = TimeZone(identifier: "Europe/London")
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: .now)
    }
}
