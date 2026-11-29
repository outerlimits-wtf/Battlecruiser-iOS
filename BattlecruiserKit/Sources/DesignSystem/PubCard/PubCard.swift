import SwiftUI
import PubDBModels

/// One pub in a list, as the web's `PubCard`: photo, name, what it is and what
/// it costs, whether it's open, and what it has. Shut pubs fade back.
public struct PubCard: View {
    private let pub: PubSummary
    private let isSelected: Bool
    private let isVisited: Bool
    private let isCompact: Bool
    private let hidesPhoto: Bool

    /// - Parameter isVisited: On the person's Been here list: a tick by the name.
    /// - Parameter isCompact: The small version, for a glance (the pub at the
    ///   sheet's peek): a smaller photo and one line each for the name, the
    ///   summary and whether it's open; no quote, features, padding or divider.
    /// - Parameter hidesPhoto: Leave the photo's space empty, for a photo drawn
    ///   over it (the panel's photo shrinking into the peek bar, U32).
    public init(_ pub: PubSummary, isSelected: Bool = false, isVisited: Bool = false, isCompact: Bool = false, hidesPhoto: Bool = false) {
        self.pub = pub
        self.hidesPhoto = hidesPhoto
        self.isSelected = isSelected
        self.isVisited = isVisited
        self.isCompact = isCompact
    }

    private var photoSize: CGFloat { isCompact ? Self.compactPhotoSize : 72 }

    /// The compact card's photo, a square this many points across.
    public static let compactPhotoSize: CGFloat = 52

    public var body: some View {
        HStack(alignment: .top, spacing: Metrics.m) {
            PubPhoto(pub.photo, name: pub.name, emoji: pub.amenity.symbol.emoji, size: .thumbnail)
                .frame(width: photoSize, height: photoSize)
                .clipShape(RoundedRectangle(cornerRadius: Metrics.thumbRadius))
                .opacity(hidesPhoto ? 0 : 1)
            VStack(alignment: .leading, spacing: isCompact ? 1 : 3) {
                HStack(spacing: 4) {
                    nameLine
                        .lineLimit(1)
                    if isVisited {
                        Image(systemName: "checkmark")
                            .font(Typography.secondary.weight(.bold))
                            .foregroundStyle(Palette.good.opacity(0.7))
                            .accessibilityLabel("Been here")
                    }
                }
                if !isCompact, let reopened = pub.reopened {
                    ReopenedBadge(reopened)
                }
                summaryLine
                    .font(isCompact ? Typography.secondary : Typography.body)
                    .foregroundStyle(Palette.inkMuted)
                    .lineLimit(isCompact ? 1 : 2)
                openLine
                if !isCompact, let quote = pub.quote {
                    Text("“\(quote.text)”")
                        .font(Typography.secondary.italic())
                        .foregroundStyle(Palette.inkMuted)
                        .lineLimit(1)
                }
                if !isCompact, let features = PubCardLines.features(pub) {
                    Text(features)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkFaint)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 0 : Metrics.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isSelected ? Palette.beerSoft : .clear)
        .overlay(alignment: .bottom) {
            if !isCompact {
                Rectangle().fill(Palette.surfaceSunken).frame(height: 1)
            }
        }
        .opacity(PubCardLines.isShut(pub) ? 0.6 : 1)
        .saturation(PubCardLines.isShut(pub) ? 0 : 1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// The name, then the operator (when known) a touch smaller and lighter.
    private var nameLine: Text {
        let name = Text(pub.name).font(Typography.rowTitle).foregroundStyle(Palette.ink)
        guard let brand = pub.brand else { return name }
        return name + Text("  " + brand).font(Typography.body).foregroundStyle(Palette.inkMuted)
    }

    private var summaryLine: Text {
        var line = Text(PubCardLines.summary(pub))
        if let rating = pub.rating {
            line = RatingText.text(rating, label: pub.ratingLabel, reviewCount: pub.reviewCount) + Text(PubCardLines.separator) + line
        }
        guard let guinness = pub.guinness else { return line }
        return line + Text(PubCardLines.separator) + GuinnessText.text(guinness.formatted)
    }

    @ViewBuilder
    private var openLine: some View {
        if !pub.status.serving {
            Text(PubCardLines.status(pub.status))
                .font(Typography.body)
                .foregroundStyle(Palette.inkFaint)
        } else {
            HStack(spacing: 0) {
                HoursPill(pub.open)
                if let extras = PubCardLines.extras(pub) {
                    Text(PubCardLines.separator + extras)
                        .font(Typography.body)
                        .foregroundStyle(Palette.inkMuted)
                }
            }
            .lineLimit(1)
        }
    }
}
