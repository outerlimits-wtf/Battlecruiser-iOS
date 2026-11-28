import SwiftUI
import DesignSystem

/// One preview on the Social tab: a heading with "See all", a few rows, on a card.
struct SocialSection<Content: View, Destination: View>: View {
    let title: String
    @ViewBuilder let destination: () -> Destination
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(destination: destination) {
                HStack {
                    Text(title)
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer()
                    Text("See all")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.beer)
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.inkFaint)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Metrics.l)
                .padding(.vertical, Metrics.m)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(title), see all")
            content()
        }
        .padding(.bottom, Metrics.s)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
    }
}
