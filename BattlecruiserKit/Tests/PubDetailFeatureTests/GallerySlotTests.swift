import CoreGraphics
import Testing
@testable import PubDetailFeature

/// U26/U12: a photo's space in the panel's strip is fixed before it loads.
struct GallerySlotTests {
    private let strip: CGFloat = 402

    @Test func aPhotoIsAsWideAsItsShapeAtTheStripsHeight() {
        #expect(GalleryStrip.slotWidth(aspect: 1.5, stripWidth: strip) == GalleryStrip.height * 1.5)
    }

    @Test func withoutASizeItAssumesFourByThree() {
        let width = GalleryStrip.slotWidth(aspect: nil, stripWidth: strip)
        #expect(width == GalleryStrip.height * 4 / 3)
    }

    @Test func aTallPhotoStillTakesAThirdAndAPanoramaStopsAtTheEdge() {
        #expect(GalleryStrip.slotWidth(aspect: 0.3, stripWidth: strip) == strip / 3)
        #expect(GalleryStrip.slotWidth(aspect: 5, stripWidth: strip) == strip)
    }
}
