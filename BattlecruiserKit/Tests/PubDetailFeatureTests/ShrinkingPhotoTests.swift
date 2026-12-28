import CoreGraphics
import Testing
@testable import PubDetailFeature

/// U32: the photo goes from the strip's first slot to the peek bar's thumbnail.
struct ShrinkingPhotoTests {
    @Test func openItIsTheStripsFirstPhoto() {
        let slot = GalleryStrip.slotWidth(aspect: 4.0 / 3.0, stripWidth: 402)
        let frame = ShrinkingPhoto.frame(progress: 0, slotWidth: slot)
        #expect(frame.origin == .zero)
        #expect(frame.height == GalleryStrip.height)
        #expect(frame.width == slot)
    }

    @Test func atPeekItIsTheThumbnail() {
        let slot = GalleryStrip.slotWidth(aspect: 4.0 / 3.0, stripWidth: 402)
        let frame = ShrinkingPhoto.frame(progress: 1, slotWidth: slot)
        #expect(frame == PeekBar.photoFrame)
    }

    @Test func halfwayInterpolatesSmoothly() {
        let slot = GalleryStrip.slotWidth(aspect: 4.0 / 3.0, stripWidth: 402)
        let mid = ShrinkingPhoto.frame(progress: 0.5, slotWidth: slot)
        #expect(mid.minX == PeekBar.photoFrame.minX * 0.5)
        #expect(mid.minY == PeekBar.photoFrame.minY * 0.5)
        #expect(mid.width == (slot + PeekBar.photoFrame.width) * 0.5)
        #expect(mid.height == (GalleryStrip.height + PeekBar.photoFrame.height) * 0.5)
    }
}
