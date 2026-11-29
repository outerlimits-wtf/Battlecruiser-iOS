import Foundation

/// One drinker's review: a score out of 10 and, usually, a few words.
public struct Review: Decodable, Hashable, Sendable, Identifiable {
    public let id: Int
    /// 1–10. Reviews from before August 2026, rated out of 5, were deleted.
    public let rating: Int
    /// "8/10", on the scale in `/meta` (S7). Nil from an older server.
    public let ratingLabel: String?
    /// What they wrote; nil or empty when they only gave a score.
    public let body: String?
    public let createdAt: String
    /// Ready to show, e.g. "11 Sept 2026".
    public let createdAtLabel: String
    /// "2 days ago", the date once over a month old (S31). Nil from an older
    /// server; draw `whenLabel`.
    public let agoLabel: String?
    /// Who wrote it, e.g. "@goatloaf".
    public let attribution: Attribution
    /// The writer's picture, if they have one.
    public let avatarUrl: String?
    /// Whether the signed-in person may delete it: their own review only (S30).
    public let canRemove: Bool?
    /// Whether the signed-in person may change it: their own review (S28).
    /// Nil from a server older than S28.
    public let canEdit: Bool?
    /// When it was last changed, nil until it is (S28).
    public let editedAt: String?
    /// Ready to show, e.g. "edited 2h ago"; nil until it is edited.
    public let editedLabel: String?
    /// How many accounts like it, and whether the signed-in person does.
    public let likes: Int?
    public let likedByMe: Bool?

    /// When it was written, as a list shows it: how long ago, else the date.
    public var whenLabel: String { agoLabel ?? createdAtLabel }

    public var avatarURL: URL? { avatarUrl.flatMap(URL.init(string:)) }

    /// The text to show, or nil when there is none worth showing.
    public var text: String? {
        guard let trimmed = body?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return trimmed
    }
}
