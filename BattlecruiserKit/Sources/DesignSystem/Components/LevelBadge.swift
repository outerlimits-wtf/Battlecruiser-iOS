import SwiftUI
import PubDBModels

/// A level as a small pill: "🍺 Regular".
public struct LevelBadge: View {
    private let level: Level

    public init(_ level: Level) {
        self.level = level
    }

    public var body: some View {
        Text([level.emoji, level.name].compactMap { $0 }.joined(separator: " "))
            .font(Typography.secondary.weight(.semibold))
            .foregroundStyle(Palette.beer)
            .padding(.horizontal, Metrics.s + 2)
            .padding(.vertical, 3)
            .background(Palette.beer.opacity(0.11), in: Capsule())
            .overlay(Capsule().stroke(Palette.beer.opacity(0.28), lineWidth: 1))
            .accessibilityLabel("Level: \(level.name)")
    }
}
