import Foundation

/// The last `ETag` seen for each request, so the next one can ask "has this
/// changed?" with `If-None-Match`. In memory only: a fresh launch fetches in full.
actor ETagStore {
    private var tags: [String: String] = [:]

    func tag(for key: String) -> String? {
        tags[key]
    }

    func remember(_ tag: String?, for key: String) {
        tags[key] = tag
    }

    /// For a saved copy: the tag it came with, and the request and account it
    /// answered, so it is only revalidated for that same request and person.
    private var saved: [String: (request: String, tag: String)] = [:]

    func savedTag(for cacheKey: String, request: String) -> String? {
        guard let entry = saved[cacheKey], entry.request == request else { return nil }
        return entry.tag
    }

    func rememberSaved(_ tag: String?, for cacheKey: String, request: String) {
        saved[cacheKey] = tag.map { (request, $0) }
    }
}
