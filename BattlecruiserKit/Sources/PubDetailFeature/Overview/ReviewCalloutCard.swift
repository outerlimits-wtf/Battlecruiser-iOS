import SwiftUI
import DesignSystem

/// A compact "Rate or review" card on Overview that opens the full Reviews tab.
struct ReviewCalloutCard: View {
    let pubName: String
    let ratingLabel: String?
    let reviewCount: Int
    let onOpenReviews: () -> Void

    var body: some View {
        Button(action: onOpenReviews) {
            HStack(spacing: Metrics.m) {
                Image(systemName: "star.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Palette.beer)
                    .frame(width: 36, height: 36)
                    .background(Palette.beerSoft, in: Circle())
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rate or review")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    Text(subtitle)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                }
                Spacer(minLength: Metrics.s)
                Image(systemName: "chevron.right")
                    .font(Typography.secondary.weight(.semibold))
                    .foregroundStyle(Palette.inkFaint)
            }
            .padding(Metrics.l)
            .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rate or review \(pubName). \(subtitle)")
        .accessibilityHint("Opens the reviews tab")
    }

    private var subtitle: String {
        guard reviewCount > 0 else {
            return "Be the first to rate this pub"
        }
        let countText = "\(reviewCount) \(reviewCount == 1 ? "review" : "reviews")"
        if let ratingLabel {
            return "\(ratingLabel) · \(countText) — add yours"
        }
        return "\(countText) — add yours"
    }
}
