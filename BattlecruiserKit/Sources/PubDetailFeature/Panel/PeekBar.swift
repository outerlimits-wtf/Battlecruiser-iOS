import SwiftUI
import DesignSystem
import PubDBModels

/// What the panel shows with the sheet down at peek: a small version of the
/// pub's list row (photo, name, score, type, price, whether it's open), so
/// a glance at the minimised sheet says which pub is open and a bit about it.
/// From a map pin before the summary arrives, the name alone.
struct PeekBar: View {
    let summary: PubSummary?
    let name: String
    /// The photo is drawn over the bar, shrinking into place (U32).
    var hidesPhoto = false

    /// Where the photo sits in the bar, from its top-leading corner.
    static let photoOrigin = CGPoint(x: Metrics.l, y: topPadding)
    static let topPadding: CGFloat = 26

    var body: some View {
        Group {
            if let summary {
                PubCard(summary, isCompact: true, hidesPhoto: hidesPhoto)
            } else {
                Text(name)
                    .font(Typography.rowTitle)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
            }
        }
        // Just under the grabber, and clear of the close button on the right.
        .padding(.top, Self.topPadding)
        .padding(.leading, Metrics.l)
        .padding(.trailing, 60)
        .frame(maxWidth: .infinity, minHeight: SheetDetent.peekHeight, alignment: .topLeading)
        .background(Palette.surface)
    }
}
