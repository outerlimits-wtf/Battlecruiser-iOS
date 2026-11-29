import Foundation

/// The server's limits, so inputs and uploads are checked against what it will accept.
public struct Limits: Decodable, Hashable, Sendable {
    public let maxLimit: Int
    public let defaultLimit: Int
    public let maxReviewBody: Int
    public let maxAuthor: Int
    /// The rating scale. Never hard-code it: it has changed once.
    public let minRating: Int
    public let maxRating: Int
    public let maxUploadBytes: Int
    public let minPhotoSide: Int
    /// Shrink photos to this long side before uploading.
    public let clientMaxSide: Int
    public let maxCaption: Int
    public let dailyPhotoLimit: Int
    /// Shown on the upload screen, e.g. "CC BY-SA 4.0".
    public let photoLicense: String
    /// The longest note a report takes (S13). Nil from an older server.
    public let maxReportNote: Int?
    /// The largest profile picture the server takes (S13).
    public let maxAvatarBytes: Int?
    /// How many days back a dated write (`observedOn`) may go (S23); nil from an older server.
    public let maxObservedDays: Int?
    /// What a handle may be (S13).
    public let username: UsernameRules?
    /// Page sizes for the paged lists (S13).
    public let feed: PageSize?
    public let boards: PageSize?
    public let notifications: PageSize?

    public struct UsernameRules: Decodable, Hashable, Sendable {
        public let min: Int
        public let max: Int
        /// Checked by the server after it tidies the handle (lowercase, spaces to `_`).
        public let pattern: String
    }

    public struct PageSize: Decodable, Hashable, Sendable {
        public let defaultLimit: Int
        public let maxLimit: Int
    }
}
