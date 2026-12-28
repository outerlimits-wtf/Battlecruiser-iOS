import SwiftUI
import DesignSystem
import PubDBModels

/// The heart, as the web's: flips on tap and back if the server says no,
/// without reloading the pub. Signed out, tapping prompts sign-in. On your own
/// review it is only the count, and nothing at zero.
struct LikeButton: View {
    let review: Review
    let pubID: String
    let context: PanelContext
    var onRequireSignIn: ((String, String, @escaping () -> Void) -> Void)? = nil

    @State private var liked: Bool?
    @State private var likes: Int?
    @State private var isBusy = false

    var body: some View {
        let count = likes ?? review.likes ?? 0
        let isLiked = liked ?? review.likedByMe ?? false
        if canLike {
            Button(action: handleTap) {
                HStack(spacing: 4) {
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                    if count > 0 {
                        Text("\(count)")
                    }
                }
                .font(Typography.secondary.weight(isLiked ? .semibold : .regular))
                .foregroundStyle(isLiked ? Palette.ink : Palette.inkMuted)
                .padding(.vertical, 4)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isBusy)
            .accessibilityLabel(isLiked ? "Unlike, \(count) likes" : "Like, \(count) likes")
        } else if count > 0 {
            HStack(spacing: 4) {
                Image(systemName: "heart")
                Text("\(count)")
            }
            .font(Typography.secondary)
            .foregroundStyle(Palette.inkFaint)
            .accessibilityLabel("\(count) likes")
        }
    }

    /// Signed in and not your own review, or signed out where sign-in is offered.
    private var canLike: Bool {
        if let me = context.session.user?.label {
            return review.attribution.label != me
        }
        return context.session.offersSignIn && onRequireSignIn != nil
    }

    private func handleTap() {
        if context.session.isSignedIn {
            toggle()
        } else {
            onRequireSignIn?("Like this review", "Sign in to like reviews from other drinkers.") {
                toggle()
            }
        }
    }

    private func toggle() {
        let wasLiked = liked ?? review.likedByMe ?? false
        let count = likes ?? review.likes ?? 0
        if wasLiked { Haptics.tap() } else { Haptics.medium() }
        liked = !wasLiked
        likes = count + (wasLiked ? -1 : 1)
        isBusy = true
        Task {
            defer { isBusy = false }
            do {
                let change = try await context.writer.like(review.id, on: pubID, !wasLiked)
                liked = change.liked
                likes = change.likes
            } catch {
                liked = wasLiked
                likes = count
            }
        }
    }
}
