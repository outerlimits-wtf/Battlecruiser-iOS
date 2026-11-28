import SwiftUI
import UIKit

/// An emoji, with the pint (🍺) drawn as the app's own pint logo instead (U13).
/// Everything else, levels included, stays the emoji it is.
public struct EmojiGlyph: View {
    private let emoji: String
    @ScaledMetric private var size: CGFloat

    /// `size` is the glyph's height at the default text size; it scales with
    /// Dynamic Type like `style`.
    public init(_ emoji: String, size: CGFloat, relativeTo style: Font.TextStyle = .body) {
        self.emoji = emoji
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
    }

    public var body: some View {
        Group {
            if Emoji.isPint(emoji) {
                Image(uiImage: BrandImage.pintLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            } else {
                Text(emoji).font(.system(size: size * 0.85))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Emoji in a line of text, with the pint drawn as the logo.
public enum Emoji {
    public static let pint = "🍺"

    public static func isPint(_ emoji: String) -> Bool {
        emoji == pint
    }

    /// The emoji as `Text`, to join with a label: `Emoji.text(e) + Text(" Pub")`.
    /// The logo is a fixed size, like the inline Guinness beside a price.
    public static func text(_ emoji: String) -> Text {
        isPint(emoji) ? Text(Image(uiImage: BrandImage.pintInline)).baselineOffset(-2) : Text(emoji)
    }

    /// "🍺 Pub" as a chip's label, the pint as the logo; read aloud as the label alone.
    public static func label(_ emoji: String, _ label: String) -> Text {
        text(emoji) + Text(" \(label)")
    }
}
