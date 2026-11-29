import SwiftUI
import DesignSystem
import PubDBModels

/// The panel's first photo, drawn over it as the sheet goes down to peek: it
/// starts where the photo strip's first photo is and shrinks into the peek
/// bar's thumbnail, so the photo visibly becomes the thumbnail rather than
/// the panel fading into another layout (U32). Going back up, it grows from
/// the thumbnail and fades into the strip.
///
/// Invisible while the panel is open (the strip itself shows), so it never
/// covers the strip or takes its swipes.
struct ShrinkingPhoto: View {
    let photo: Photo?
    let name: String
    let emoji: String
    /// The sheet is at peek: the photo is the thumbnail.
    let isCollapsed: Bool

    var body: some View {
        GeometryReader { proxy in
            let frame = Self.frame(isCollapsed: isCollapsed, aspect: photo?.aspectRatio, width: proxy.size.width)
            PubPhoto(photo, name: name, emoji: emoji)
                .frame(width: frame.width, height: frame.height)
                .clipShape(RoundedRectangle(cornerRadius: isCollapsed ? Metrics.thumbRadius : 0))
                .offset(x: frame.minX, y: frame.minY)
                // Shown at once on the way down (it starts exactly over the
                // strip's photo); faded on the way up, into the strip.
                .animation(isCollapsed ? nil : .easeOut(duration: 0.3)) {
                    $0.opacity(isCollapsed ? 1 : 0)
                }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Where the photo is: the strip's first slot when open, the peek bar's
    /// thumbnail when collapsed.
    static func frame(isCollapsed: Bool, aspect: Double?, width: CGFloat) -> CGRect {
        if isCollapsed {
            let size = PubCard.compactPhotoSize
            return CGRect(origin: PeekBar.photoOrigin, size: CGSize(width: size, height: size))
        }
        return CGRect(x: 0, y: 0, width: GalleryStrip.slotWidth(aspect: aspect, stripWidth: width), height: GalleryStrip.height)
    }
}
