import SwiftUI
import DesignSystem

/// "App icon": every icon, with the one in use marked.
struct AppIconPage: View {
    @State private var model = AppIconModel()
    @Environment(\.dynamicTypeSize) private var typeSize

    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: Metrics.l, alignment: .top),
            count: typeSize.isAccessibilitySize ? 1 : 3
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Metrics.l) {
                Text("Pick the beer mat for your Home Screen.")
                    .font(Typography.body)
                    .foregroundStyle(Palette.inkMuted)
                if model.failed {
                    Text("That didn't work. Try again.")
                        .font(Typography.body)
                        .foregroundStyle(Palette.bad)
                }
                LazyVGrid(columns: columns, spacing: Metrics.xl) {
                    ForEach(AppIcon.allCases) { icon in
                        AppIconTile(icon: icon, isCurrent: icon == model.current) {
                            Task { await model.choose(icon) }
                        }
                    }
                }
            }
            .padding(Metrics.l)
        }
        .background(Palette.canvas)
        .navigationTitle("App icon")
    }
}

/// One icon to tap: the artwork, its name, and a tick on the one in use.
private struct AppIconTile: View {
    let icon: AppIcon
    let isCurrent: Bool
    let choose: () -> Void

    /// About the shape iOS gives icons.
    private let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)

    var body: some View {
        Button(action: choose) {
            VStack(spacing: Metrics.s) {
                Image(uiImage: icon.preview)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 100)
                    .clipShape(shape)
                    .padding(Metrics.xs)
                    .overlay {
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .strokeBorder(isCurrent ? Palette.beer : .clear, lineWidth: 3)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        if isCurrent {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Palette.onBeer, Palette.beer)
                        }
                    }
                Text(icon.title)
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(icon.title). \(icon.spokenDescription)")
        .accessibilityHint(isCurrent ? "" : "Changes the app's icon")
        .accessibilityAddTraits(isCurrent ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview {
    NavigationStack { AppIconPage() }
}
