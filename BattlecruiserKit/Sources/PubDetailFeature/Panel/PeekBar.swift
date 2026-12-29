import SwiftUI
import DesignSystem
import PubDBModels

/// Keep the scroll view alive, including its gallery position. The open title
/// fades completely before any of the compact text comes in, in either direction.
struct PeekTransition: ViewModifier {
    let summary: PubSummary?
    let placeholderName: String?
    let photo: Photo?
    let canAddPhoto: Bool
    @Environment(\.collapseProgress) private var progress
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let openOpacity = max(0, 1 - progress / 0.4)
        let peekOpacity = min(1, max(0, (progress - 0.4) / 0.5))
        content
            .opacity(openOpacity)
            .allowsHitTesting(progress == 0)
            .accessibilityHidden(progress >= 0.4)
            .overlay(alignment: .topLeading) {
                if let name = summary?.name ?? placeholderName {
                    GeometryReader { proxy in
                        let width = proxy.size.width
                        let slot = photo == nil
                            ? width * (canAddPhoto ? 0.7 : 1)
                            : GalleryStrip.slotWidth(aspect: photo?.aspectRatio, stripWidth: width)
                        let frame = ShrinkingPhoto.frame(progress: progress, slotWidth: slot)
                        let morph = !reduceMotion && summary != nil
                        if morph, let summary {
                            // Cover the entire original slot from the first moving
                            // frame. The rest of the strip fades with the header.
                            Palette.surface
                                .frame(width: slot, height: GalleryStrip.height)
                                .opacity(progress > 0 ? 1 : 0)
                            ShrinkingPhoto(photo: photo, name: name, emoji: summary.amenity.symbol.emoji,
                                           frame: frame, progress: progress)
                                .opacity(progress > 0 ? 1 : 0)
                        }
                        PeekBar(summary: summary, name: name, hidesPhoto: morph)
                            .offset(x: morph ? frame.maxX - PeekBar.photoFrame.maxX : 0)
                            .opacity(peekOpacity)
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(progress < 0.4)
                }
            }
    }
}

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
    static let photoFrame = CGRect(x: Metrics.l, y: topPadding,
                                  width: PubCard.compactPhotoSize, height: PubCard.compactPhotoSize)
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
    }
}
