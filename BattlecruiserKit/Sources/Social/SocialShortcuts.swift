import SwiftUI
import DesignSystem

struct SocialShortcuts: View {
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        let layout = size.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: Metrics.s))
            : AnyLayout(HStackLayout(spacing: Metrics.s))
        layout {
            shortcut("Leaderboard", icon: "trophy", route: .leaderboard)
                .accessibilityHint("Shows the top contributors")
            shortcut("Boards", icon: "list.number", route: .boards)
                .accessibilityHint("Lists the pub rankings")
        }
    }

    private func shortcut(_ title: String, icon: String, route: SocialRoute) -> some View {
        NavigationLink(value: route) {
            Label(title, systemImage: icon)
                .font(Typography.secondary.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .padding(.vertical, Metrics.s)
                .frame(maxWidth: .infinity, minHeight: Metrics.minTap)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
