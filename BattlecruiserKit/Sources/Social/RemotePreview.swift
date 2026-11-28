import SwiftUI
import AppEnvironment
import DesignSystem

/// A Social tab preview's rows for a `RemoteValue`: a spinner, a one-line
/// error, or the rows. Loads once on appear; the tab's pull refreshes it.
struct RemotePreview<Value: Sendable, Content: View>: View {
    let remote: RemoteValue<Value>
    let failure: String
    @ViewBuilder let content: (Value) -> Content

    var body: some View {
        Group {
            if let value = remote.value {
                content(value)
            } else if remote.state.error != nil {
                PreviewNote(text: failure)
            } else {
                ProgressView().frame(maxWidth: .infinity).padding(Metrics.m)
            }
        }
        .task { if remote.value == nil { await remote.load() } }
    }
}

/// A line of muted text inside a preview card: empty, or couldn't load.
struct PreviewNote: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typography.secondary)
            .foregroundStyle(Palette.inkMuted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Metrics.l)
            .padding(.bottom, Metrics.s)
    }
}
