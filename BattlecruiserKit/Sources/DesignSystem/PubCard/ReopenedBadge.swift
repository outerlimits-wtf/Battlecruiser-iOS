import SwiftUI
import PubDBModels

/// "Reopened Nov 2026" on a pub that has come back (U33, the server's S32):
/// a small green capsule with an arrow, so it reads without the colour.
public struct ReopenedBadge: View {
    private let reopened: Reopened

    public init(_ reopened: Reopened) {
        self.reopened = reopened
    }

    public var body: some View {
        Label(reopened.label, systemImage: "arrow.counterclockwise")
            .font(Typography.secondary.weight(.semibold))
            .foregroundStyle(Palette.good)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(Palette.goodSoft, in: Capsule())
            .lineLimit(1)
            .fixedSize()
    }
}
