import Foundation
import Testing
@testable import DesignSystem

/// U18: photos load through a cache big enough to keep them.
struct PhotoCacheTests {
    @Test func installingMakesTheSharedCacheBigEnoughForPhotos() {
        PhotoCache.install()
        #expect(URLCache.shared.memoryCapacity == PhotoCache.memoryCapacity)
        #expect(URLCache.shared.diskCapacity == PhotoCache.diskCapacity)
        // Responses over 5% of the disk cache aren't stored; a large photo must fit.
        #expect(PhotoCache.diskCapacity / 20 > 2 * 1024 * 1024)
    }
}
