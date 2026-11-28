import SwiftUI
import DesignSystem

/// What the panel shows with the sheet down at peek: the pub's name on a
/// plain strip, under the sheet's grabber, so the minimised sheet still
/// says which pub is open.
struct PeekBar: View {
    let name: String

    var body: some View {
        Text(name)
            .font(Typography.rowTitle)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .accessibilityAddTraits(.isHeader)
            // On the list header's line: under the grabber's 36 points, and
            // clear of the close button on the right.
            .padding(.top, 36)
            .padding(.leading, Metrics.l)
            .padding(.trailing, 64)
            .frame(maxWidth: .infinity, minHeight: SheetDetent.peekHeight, alignment: .topLeading)
            .background(Palette.surface)
    }
}
