import Foundation

/// The cache photos load through. `AsyncImage` uses `URLSession.shared`, and
/// so `URLCache.shared`, whose default (about 512 KB in memory, 10 MB on
/// disk) holds only a handful of pub photos: scrolling back or reopening a
/// pub fetched them again, which is slow far from where they're hosted (U18).
public enum PhotoCache {
    public static let memoryCapacity = 64 * 1024 * 1024
    public static let diskCapacity = 400 * 1024 * 1024

    /// Call once at launch, before anything loads.
    public static func install() {
        URLCache.shared = URLCache(memoryCapacity: memoryCapacity, diskCapacity: diskCapacity)
    }
}
