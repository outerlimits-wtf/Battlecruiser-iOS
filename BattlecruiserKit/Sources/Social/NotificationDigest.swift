import PubDBModels

/// The inbox folded for the Social tab's preview (U16a): likes on the same
/// review, or posts on the same pub by people you follow, become one entry,
/// newest first. The full inbox still lists every one.
enum NotificationDigest {
    static func banner(_ notifications: [AppNotification]) -> Entry? {
        entries(notifications, limit: 1).first
    }

    struct Entry: Identifiable, Hashable {
        /// The newest of the group, whose sentence is shown.
        let newest: AppNotification
        /// How many more the group holds.
        let others: Int
        /// Whether any of them is unread.
        let hasUnread: Bool

        var id: Int { newest.id }
    }

    static func entries(_ notifications: [AppNotification], limit: Int = 3) -> [Entry] {
        var order: [String] = []
        var groups: [String: [AppNotification]] = [:]
        for notification in notifications {
            let key = groupKey(notification)
            if groups[key] == nil { order.append(key) }
            groups[key, default: []].append(notification)
        }
        return order.prefix(limit).compactMap { key in
            guard let members = groups[key], let newest = members.first else { return nil }
            return Entry(newest: newest, others: members.count - 1, hasUnread: members.contains { !$0.read })
        }
    }

    /// Same type about the same thing. Follows are never folded: each is a person.
    private static func groupKey(_ notification: AppNotification) -> String {
        switch notification.type {
        case "review_liked":
            "\(notification.type)/review/\(notification.reviewId.map(String.init) ?? "\(notification.id)")"
        case "following_review", "following_photo", "following_price":
            "\(notification.type)/pub/\(notification.pub?.id ?? "\(notification.id)")"
        default:
            "single/\(notification.id)"
        }
    }
}
