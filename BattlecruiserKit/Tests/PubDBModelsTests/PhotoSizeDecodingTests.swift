import Foundation
import Testing
@testable import PubDBModels

/// S26: a photo may carry its size, so a layout can keep its space before it loads.
struct PhotoSizeDecodingTests {
    private func photo(_ extra: String) throws -> Photo {
        let json = #"{ "url": "https://example.com/a.jpg", "thumbUrl": "https://example.com/a-t.jpg"\#(extra) }"#
        return try JSONDecoder().decode(Photo.self, from: Data(json.utf8))
    }

    @Test func aSizeGivesTheAspectRatio() throws {
        let wide = try photo(#", "width": 1200, "height": 600"#)
        #expect(wide.aspectRatio == 2)
    }

    @Test func noSizeFromAnOlderServerIsNoAspect() throws {
        #expect(try photo("").aspectRatio == nil)
    }

    @Test func aZeroOrMalformedSizeIsIgnoredNotFatal() throws {
        #expect(try photo(#", "width": 0, "height": 600"#).aspectRatio == nil)
        #expect(try photo(#", "width": "wide", "height": 600"#).aspectRatio == nil)
    }
}
