import SwiftUI
import DesignSystem
import PubDBModels

/// The panel's first photo, drawn over it as the sheet goes down to peek:
/// continuously interpolates from the gallery strip's first slot into the peek
/// bar's thumbnail so the photo visibly becomes the thumbnail with zero
/// double-image artefact in either direction (U32).
struct ShrinkingPhoto: View {
    let photo: Photo?
    let name: String
    let emoji: String
    let rect: CGRect
    let progress: CGFloat

    init(photo: Photo?, name: String, emoji: String, frame: CGRect, progress: CGFloat) {
        self.photo = photo
        self.name = name
        self.emoji = emoji
        self.rect = frame
        self.progress = progress
    }

    var body: some View {
        PubPhoto(photo, name: name, emoji: emoji)
            .frame(width: rect.width, height: rect.height)
            .clipShape(RoundedRectangle(cornerRadius: progress * Metrics.thumbRadius))
            .offset(x: rect.minX, y: rect.minY)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Interpolates between the strip's first photo slot (`progress == 0`) and
    /// `PeekBar.photoFrame` (`progress == 1`).
    static func frame(progress: CGFloat, slotWidth: CGFloat) -> CGRect {
        let t = min(1, max(0, progress))
        let start = CGRect(x: 0, y: 0, width: slotWidth, height: GalleryStrip.height)
        let end = PeekBar.photoFrame
        return CGRect(
            x: start.minX + (end.minX - start.minX) * t,
            y: start.minY + (end.minY - start.minY) * t,
            width: start.width + (end.width - start.width) * t,
            height: start.height + (end.height - start.height) * t
        )
    }
}
