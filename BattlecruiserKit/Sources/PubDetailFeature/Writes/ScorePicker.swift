import SwiftUI
import DesignSystem

/// The row of scores on the review form. They share the width, so all ten fit
/// on a 375 pt phone without scrolling (B7); at accessibility sizes they wrap
/// into rows of five.
struct ScorePicker: View {
    let range: ClosedRange<Int>
    @Binding var rating: Int?

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Metrics.s), count: 5), spacing: Metrics.s) {
                scores
            }
        } else {
            HStack(spacing: 4) { scores }
        }
    }

    private var scores: some View {
        ForEach(range, id: \.self) { score in
            Button { rating = score } label: {
                ZStack {
                    Circle().fill(rating == score ? Palette.beer : Palette.surfaceSunken)
                    Text("\(score)")
                        .font(Typography.body.weight(.semibold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                        .padding(2)
                        .foregroundStyle(rating == score ? Palette.onBeer : Palette.ink)
                }
                // At most 36 across; smaller when the row is tight.
                .frame(maxWidth: 36, maxHeight: 36)
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: .infinity, minHeight: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Self.spoken(score, max: range.upperBound))
            .accessibilityAddTraits(rating == score ? .isSelected : [])
        }
    }

    static func spoken(_ score: Int, max: Int) -> String {
        let base = "\(score) out of \(max)"
        guard let word = ScoreWord.word(for: score) else { return base }
        return "\(base), \(word)"
    }
}
