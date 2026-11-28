import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// One review: who, the score in beer, when, and what they said.
struct ReviewRow: View {
    let review: Review
    let pubID: String
    let context: PanelContext
    /// Opens your own review in the composer; nil on anyone else's.
    var onEdit: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            words
            HStack(spacing: Metrics.m) {
                LikeButton(review: review, pubID: pubID, context: context)
                if let onEdit {
                    Button("Edit", systemImage: "pencil", action: onEdit)
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(Palette.inkMuted)
                        .buttonStyle(.plain)
                        .accessibilityLabel("Edit my review")
                }
            }
        }
    }

    /// Who, the score, when and what they said: one element for VoiceOver.
    private var words: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: Metrics.s) {
                author
                Text(review.ratingLabel ?? "\(review.rating)/10")
                    .font(Typography.body.weight(.semibold))
                    .foregroundStyle(Palette.beer)
                Text(dateLine)
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkFaint)
            }
            if let text = review.text {
                Text(text)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
        .accessibilityActions {
            if let open = openProfile {
                Button("Show \(review.attribution.label)'s profile", action: open)
            }
            if let onEdit {
                Button("Edit my review", action: onEdit)
            }
        }
    }

    /// Picture and handle: tap them for the reviewer's profile, when they
    /// are a person and the panel can show one.
    @ViewBuilder
    private var author: some View {
        let label = HStack(spacing: Metrics.s) {
            Avatar(url: review.avatarURL, name: review.attribution.label, size: .xs)
            Text(review.attribution.label)
                .font(Typography.body.weight(.semibold))
                .foregroundStyle(Palette.ink)
        }
        if let open = openProfile {
            Button(action: open) { label.contentShape(Rectangle()) }
                .buttonStyle(.plain)
        } else {
            label
        }
    }

    /// "11 Sept 2026 · edited 2h ago" once changed.
    private var dateLine: String {
        review.editedLabel.map { "\(review.createdAtLabel) · \($0)" } ?? review.createdAtLabel
    }

    private var openProfile: (() -> Void)? {
        guard let link = ProfileLink(review.attribution), let open = context.onOpenProfile else { return nil }
        return { open(link) }
    }

    /// "Rated 5 out of 10 by @goatloaf, 11 Sept 2026. How u kicking me in at 10"
    private var spokenLabel: String {
        let heading = "Rated \(review.rating) out of 10 by \(review.attribution.label), \(dateLine.replacingOccurrences(of: " · ", with: ", "))."
        return review.text.map { "\(heading) \($0)" } ?? heading
    }
}
