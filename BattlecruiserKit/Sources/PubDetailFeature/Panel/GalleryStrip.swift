import SwiftUI
import DesignSystem
import PubDBModels

/// The web's photo strip at the top of the panel: a sideways carousel, each
/// photo full height with its credit, or the placeholder when there are none.
///
/// Each photo's space is set before it loads, so nothing jumps when it
/// arrives: as wide as its shape makes it at the strip's height (from the
/// server's `width`/`height`, else 4:3), between a third of the strip and all
/// of it. The photo fills that space, cropped rather than stretched or left
/// with backdrop around it.
struct GalleryStrip: View {
    let photos: [Photo]
    let name: String
    let emoji: String
    /// Signed in: the "+ Add a photo" tile at the end.
    var onAdd: (() -> Void)? = nil
    /// Signed in: Report on photos people uploaded.
    var onReport: ((Photo) -> Void)? = nil
    /// Admin: remove any photo (deletes uploads, hides scraped photos).
    var onRemove: ((Photo) -> Void)? = nil

    static let height: CGFloat = 192
    /// The shape assumed for a photo whose size the server doesn't send.
    static let fallbackAspect: Double = 4.0 / 3.0

    /// How wide a photo's space is in a strip `stripWidth` wide.
    static func slotWidth(aspect: Double?, stripWidth: CGFloat) -> CGFloat {
        let natural = height * CGFloat(aspect ?? fallbackAspect)
        return min(max(natural, stripWidth / 3), stripWidth)
    }

    var body: some View {
        GeometryReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    if photos.isEmpty {
                        PubPhoto(nil, name: name, emoji: emoji)
                            .frame(width: proxy.size.width * (onAdd == nil ? 1 : 0.7), height: Self.height)
                    } else {
                        ForEach(Array(photos.enumerated()), id: \.offset) { _, photo in
                            PubPhoto(photo, name: name, emoji: emoji)
                                .frame(width: Self.slotWidth(aspect: photo.aspectRatio, stripWidth: proxy.size.width), height: Self.height)
                                .clipped()
                                .overlay(alignment: .bottomLeading) {
                                    PhotoCredit(photo, onPhoto: true).padding(Metrics.s)
                                }
                                .overlay(alignment: .topLeading) {
                                    if let onRemove {
                                        Button { onRemove(photo) } label: {
                                            Label("Remove", systemImage: "trash")
                                                .font(Typography.secondary.weight(.semibold))
                                                .foregroundStyle(Palette.onPhoto)
                                                .padding(.horizontal, Metrics.s + 2)
                                                .padding(.vertical, 5)
                                                .background(.black.opacity(0.6), in: Capsule())
                                        }
                                        .buttonStyle(.plain)
                                        .padding(Metrics.s)
                                        .accessibilityLabel("Remove photo")
                                    } else if let onReport, photo.id != nil {
                                        Button("Report") { onReport(photo) }
                                            .font(Typography.secondary.weight(.semibold))
                                            .foregroundStyle(Palette.onPhoto)
                                            .padding(.horizontal, Metrics.s)
                                            .padding(.vertical, 4)
                                            .background(.black.opacity(0.5), in: Capsule())
                                            .padding(Metrics.s)
                                    }
                                }
                                .accessibilityElement(children: .contain)
                                .accessibilityLabel(photo.caption ?? "Photo of \(name)")
                        }
                    }
                    if let onAdd {
                        Button(action: onAdd) {
                            Label("Add a photo", systemImage: "plus")
                                .font(Typography.body.weight(.semibold))
                                .foregroundStyle(Palette.inkMuted)
                                .frame(width: proxy.size.width * 0.4, height: Self.height)
                                .background(Palette.surfaceSunken)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
        }
        .frame(height: Self.height)
        .background(Palette.surfaceSunken)
    }
}
