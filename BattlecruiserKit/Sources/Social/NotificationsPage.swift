import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// The inbox: likes on your reviews, new followers, and what people you
/// follow posted. Marked read once shown. A tap opens the pub, or for a
/// follow, their profile.
struct NotificationsPage: View {
    let model: NotificationsModel
    let onOpenPub: (PubLink) -> Void

    var body: some View {
        ScrollView {
            if let inbox = model.inbox.value {
                if inbox.notifications.isEmpty {
                    StateView(.empty(emoji: "🔔", title: "Nothing yet",
                                     body: "Likes on your reviews, new followers and what the people you follow post land here."))
                } else {
                    LazyVStack(spacing: 0) {
                        ForEach(inbox.notifications) { notification in
                            row(notification)
                                .overlay(alignment: .bottom) {
                                    Rectangle().fill(Palette.surfaceSunken).frame(height: 1)
                                }
                        }
                    }
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Palette.surfaceSunken, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(Metrics.l)
                }
            } else if let error = model.inbox.error {
                StateView(.error(message: error.userMessage, retry: { Task { await model.load() } }))
            } else {
                StateView(.loading())
            }
        }
        .background(Palette.canvas)
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await model.load()
            await model.markAllRead()
        }
        .refreshable { await model.load() }
    }

    private func row(_ notification: AppNotification) -> some View {
        NotificationLink(notification: notification, onOpenPub: onOpenPub) {
            NotificationRow(notification: notification)
        }
    }
}
