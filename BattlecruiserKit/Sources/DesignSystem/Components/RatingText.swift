import SwiftUI

/// A pub's rating as the web draws it: the score, an amber star, then how many
/// reviews, "8.4 ★ (11)". The star's colour is decoration only; VoiceOver
/// hears "Rated 8.4, 11 reviews".
public enum RatingText {
    /// The score alone: the server's `ratingLabel` (S7), else to one decimal
    /// place, "8.4", for a response from an older server.
    static func score(_ rating: Double, label: String? = nil) -> String {
        label ?? rating.formatted(.number.precision(.fractionLength(1)))
    }

    public static func text(_ rating: Double, label: String? = nil, reviewCount: Int) -> Text {
        let score = score(rating, label: label)
        let spoken = "Rated \(score), \(reviewCount) \(reviewCount == 1 ? "review" : "reviews")"
        return (
            Text(score + " ")
            + Text("★").foregroundStyle(Palette.beerBright)
            + Text(" (\(reviewCount))")
        )
        .accessibilityLabel(spoken)
    }
}
