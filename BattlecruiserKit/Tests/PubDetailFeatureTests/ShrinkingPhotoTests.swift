import CoreGraphics
import Testing
@testable import PubDetailFeature

/// U32: the photo goes from the strip's first slot to the peek bar's thumbnail.
struct ShrinkingPhotoTests {
    @Test func openItIsTheStripsFirstPhoto() {
        let frame = ShrinkingPhoto.frame(isCollapsed: false, aspect: 4.0 / 3.0, width: 402)
        #expect(frame.origin == .zero)
        #expect(frame.height == GalleryStrip.height)
        #expect(frame.width == GalleryStrip.slotWidth(aspect: 4.0 / 3.0, stripWidth: 402))
    }

    @Test func atPeekItIsTheThumbnail() {
        let frame = ShrinkingPhoto.frame(isCollapsed: true, aspect: 4.0 / 3.0, width: 402)
        #expect(frame.origin == PeekBar.photoOrigin)
        #expect(frame.width == 52 && frame.height == 52)
    }
}
