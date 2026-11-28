import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

/// "RATED AT LEAST".
struct RatingFilterPanel: View {
    @Binding var query: PubQuery
    let steps: [FilterChoices.RatingStep]

    var body: some View {
        SectionHeader("Rated at least")
        ChipFlow {
            ForEach(steps, id: \.value) { step in
                Button { query.minRating = step.value } label: {
                    Text("\(step.label) ") + Text(Image(systemName: "star.fill")).foregroundStyle(Palette.beerBright)
                }
                .buttonStyle(ChipStyle(isSelected: query.minRating == step.value))
                .accessibilityLabel("\(step.value) or more")
            }
            Button("Any") { query.minRating = nil }
                .buttonStyle(ChipStyle(isSelected: query.minRating == nil))
        }
    }
}
