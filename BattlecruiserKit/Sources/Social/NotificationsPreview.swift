import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// Shown on Social ONLY when there are unread notifications.
struct NotificationsPreview: View {
    let model: NotificationsModel

    var body: some View {
        if model.unread > 0, let entry = NotificationDigest.banner(model.inbox.value?.notifications ?? []) {
            NavigationLink(value: SocialRoute.notifications) {
                VStack(alignment: .leading, spacing: Metrics.s) {
                    HStack(alignment: .firstTextBaseline) {
                        Label("\(model.unread) unread", systemImage: "bell.fill")
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                        Spacer()
                        HStack(spacing: 3) {
                            Text("All notifications")
                            Image(systemName: "chevron.right").font(.caption2.weight(.semibold))
                        }
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(Palette.beer)
                    }
                    Text(entry.others > 0 ? "\(entry.newest.text) · and \(entry.others) more" : entry.newest.text)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Metrics.l)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Palette.surfaceSunken, lineWidth: 1)
                )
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
