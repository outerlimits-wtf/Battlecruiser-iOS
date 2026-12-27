import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// Only opening the inbox marks notifications as read.
struct NotificationsPreview: View {
    let model: NotificationsModel

    var body: some View {
        if let entry = NotificationDigest.banner(model.inbox.value?.notifications ?? []) {
            NavigationLink(value: SocialRoute.notifications) {
                VStack(alignment: .leading, spacing: Metrics.xs) {
                    Label(model.unread > 0 ? "Notifications (\(model.unread) unread)" : "Notifications",
                          systemImage: "bell.fill")
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(Palette.beer)
                    Text(entry.others > 0 ? "\(entry.newest.text) · and \(entry.others) more" : entry.newest.text)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Metrics.m)
                .background(Palette.beerSoft, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint("Opens all notifications")
        }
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
