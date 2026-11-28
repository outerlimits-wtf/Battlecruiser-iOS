import Testing
@testable import DesignSystem

/// U13: the pint is drawn as the app's logo; other emoji stay emoji.
struct PintLogoTests {
    @Test func thePintLogoIsBundled() {
        #expect(BrandImage.pintLogo.size.width > 0)
        #expect(BrandImage.pintInline.size.width == 16)
    }

    @Test func onlyThePintBecomesTheLogo() {
        #expect(Emoji.isPint("🍺"))
        #expect(!Emoji.isPint("🍸"))
        #expect(!Emoji.isPint("🍻"))
    }

    @Test func theServersPubSymbolHasBundledArtwork() {
        #expect(BrandImage.artwork(forSymbol: "amenity.pub") != nil)
        #expect(BrandImage.artwork(forSymbol: "amenity.bar") == nil)
    }
}
