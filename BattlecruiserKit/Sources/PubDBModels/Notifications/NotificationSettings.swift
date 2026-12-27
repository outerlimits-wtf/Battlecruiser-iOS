import Foundation

/// Which kinds push to the phone. The inbox shows everything regardless.
public struct NotificationSettings: Codable, Hashable, Sendable {
    public var likes: Bool
    public var follows: Bool
    /// Reviews, photos and Guinness prices from people you follow.
    public var following: Bool
    /// A pub on your hit list closing down.
    public var savedPubs: Bool

    public init(likes: Bool = true, follows: Bool = true, following: Bool = true, savedPubs: Bool = true) {
        self.likes = likes
        self.follows = follows
        self.following = following
        self.savedPubs = savedPubs
    }

    private enum CodingKeys: String, CodingKey {
        case likes, follows, following, savedPubs
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        likes = try container.decodeIfPresent(Bool.self, forKey: .likes) ?? true
        follows = try container.decodeIfPresent(Bool.self, forKey: .follows) ?? true
        following = try container.decodeIfPresent(Bool.self, forKey: .following) ?? true
        savedPubs = try container.decodeIfPresent(Bool.self, forKey: .savedPubs) ?? true
    }
}

/// `{ "settings": { … } }`, as the server wraps them.
public struct NotificationSettingsEnvelope: Decodable, Hashable, Sendable {
    public let settings: NotificationSettings
}
