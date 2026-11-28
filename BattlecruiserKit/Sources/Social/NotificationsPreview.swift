import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// The newest few notifications, folded (`NotificationDigest`), on the Social
/// tab. Seeing them here doesn't mark them read; opening the inbox does.
struct NotificationsPreview: View {
    let model: NotificationsModel
    let onOpenPub: (PubLink) -> Void

    var body: some View {
        SocialSection(title: model.unread > 0 ? "Notifications (\(model.unread))" : "Notifications") {
            NotificationsPage(model: model, onOpenPub: onOpenPub)
        } content: {
            if let inbox = model.inbox.value {
                let entries = NotificationDigest.entries(inbox.notifications)
                if entries.isEmpty {
                    Text("Nothing yet. Likes on your reviews, new followers and what the people you follow post land here.")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                        .padding(.horizontal, Metrics.l)
                        .padding(.bottom, Metrics.s)
                } else {
                    ForEach(entries) { entry in
                        NotificationLink(notification: entry.newest, onOpenPub: onOpenPub) {
                            NotificationRow(notification: entry.newest, others: entry.others, isUnread: entry.hasUnread)
                        }
                    }
                }
            } else if model.inbox.error != nil {
                Text("Couldn't load your notifications.")
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkMuted)
                    .padding(.horizontal, Metrics.l)
                    .padding(.bottom, Metrics.s)
            } else {
                ProgressView().frame(maxWidth: .infinity).padding(Metrics.m)
            }
        }
        .task { await model.load() }
    }
}

/// Where a notification goes: their profile for a follow, else the pub.
struct NotificationLink<Label: View>: View {
    let notification: AppNotification
    let onOpenPub: (PubLink) -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        if notification.opensProfile, let actor = notification.actor {
            NavigationLink(value: ProfileLink(actor.username), label: label)
                .buttonStyle(.plain)
        } else if let pub = notification.pub {
            Button { onOpenPub(PubLink(id: pub.id, name: pub.name)) } label: { label() }
                .buttonStyle(.plain)
        } else {
            label()
        }
    }
}
