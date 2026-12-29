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

    private var hasRichContent: Bool {
        pub.reopened != nil || pub.rating != nil || pub.quote != nil
    }

    private var photoWidth: CGFloat { isCompact ? Self.compactPhotoSize : 80 }
    private var photoHeight: CGFloat {
        if isCompact { return Self.compactPhotoSize }
        return hasRichContent ? 98 : 80
    }

    /// The compact card's photo, a square this many points across.
    public static let compactPhotoSize: CGFloat = 52

    public var body: some View {
        HStack(alignment: .top, spacing: Metrics.m) {
            PubPhoto(pub.photo, name: pub.name, emoji: pub.amenity.symbol.emoji, size: .thumbnail)
                .frame(width: photoWidth, height: photoHeight)
                .clipShape(RoundedRectangle(cornerRadius: isCompact ? Metrics.thumbRadius : 12))
                .overlay(alignment: .bottomTrailing) {
                    if isVisited, !isCompact {
                        Image(systemName: "checkmark")
                            .font(.system(size: 7.5, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 15, height: 15)
                            .background(Color.black.opacity(0.62), in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: 1))
                            .padding(5)
                            .accessibilityLabel("Been here")
                    }
                }
                .opacity(hidesPhoto ? 0 : 1)

            if isCompact {
                compactBody
            } else {
                fullBody
            }
            Spacer(minLength: 0)
        }
        .padding(isCompact ? 0 : Metrics.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isSelected ? Palette.beerSoft : .clear)
        .overlay(alignment: .bottom) {
            if !isCompact {
                Rectangle()
                    .fill(Palette.surfaceSunken)
                    .frame(height: 1)
                    .padding(.leading, photoWidth + Metrics.m * 2)
            }
        }
        .opacity(pub.status.serving ? 1 : 0.65)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var compactBody: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: Metrics.s) {
                Text(pub.name)
                    .font(Typography.rowTitle)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                if isVisited {
                    Image(systemName: "checkmark")
                        .font(Typography.secondary.weight(.bold))
                        .foregroundStyle(Palette.good.opacity(0.7))
                        .accessibilityLabel("Been here")
                }
                Spacer(minLength: Metrics.xs)
                if let guinness = pub.guinness {
                    HStack(spacing: 3) {
                        Image(uiImage: BrandImage.guinness)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 11)
                        Text(guinness.formatted)
                            .font(.system(size: 11.5, weight: .semibold).monospacedDigit())
                            .foregroundStyle(Palette.inkMuted)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Palette.surfaceSunken, in: Capsule())
                    .fixedSize()
                }
            }

            if let meta = metaLine {
                Text(meta)
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkMuted)
                    .lineLimit(1)
            }

            HStack(spacing: Metrics.s) {
                if !pub.status.serving {
                    Text(PubCardLines.status(pub.status))
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkFaint)
                        .lineLimit(1)
                } else {
                    HoursPill(pub.open)
                        .font(Typography.secondary)
                        .lineLimit(1)
                }
                if let rating = pub.rating {
                    RatingText.text(rating, label: pub.ratingLabel, reviewCount: pub.reviewCount)
                        .font(Typography.secondary)
                        .lineLimit(1)
                }
            }
        }
    }

    private var fullBody: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let reopened = pub.reopened {
                ReopenedBadge(reopened)
            }

            // Line 1: Name + monochrome grey Guinness price pill
            HStack(alignment: .firstTextBaseline, spacing: Metrics.s) {
                Text(pub.name)
                    .font(Typography.rowTitle)
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Spacer(minLength: Metrics.xs)
                if let guinness = pub.guinness {
                    HStack(spacing: 3.5) {
                        Image(uiImage: BrandImage.guinness)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 12)
                        Text(guinness.formatted)
                            .font(.system(size: 11.5, weight: .regular).monospacedDigit())
                            .foregroundStyle(Palette.inkMuted)
                    }
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Palette.surfaceSunken, in: Capsule())
                    .accessibilityLabel("Guinness \(guinness.formatted)")
                }
            }

            // Line 2: Operator · Area · Distance (no plain "Pub")
            if let meta = metaLine {
                Text(meta)
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkMuted)
                    .lineLimit(1)
            }

            // Line 3: Closing time (same size as meta line above)
            closingRow

            // Line 4: Star rating + Quote on the SAME line, SAME system font
            if let reviewLine = ratingAndQuoteText {
                reviewLine
                    .font(Typography.secondary)
                    .lineLimit(1)
            }

            // Line 5: Quiz/Karaoke tonight first, then rarer features over Garden/Kitchen,
            // showing up to 4 pills plus a "+N" overflow pill.
            let tags = bottomTags
            if !tags.isEmpty {
                let visible = Array(tags.prefix(4))
                let overflow = tags.count - visible.count
                HStack(spacing: 5) {
                    ForEach(visible) { tag in
                        Text(tag.label)
                            .font(Typography.micro.weight(tag.isTonight ? .semibold : .regular))
                            .foregroundStyle(tag.isTonight ? Palette.beer : Palette.inkMuted)
                            .lineLimit(1)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2.5)
                            .background(
                                tag.isTonight ? Palette.beerSoft : Palette.surfaceSunken,
                                in: RoundedRectangle(cornerRadius: 5)
                            )
                    }
                    if overflow > 0 {
                        Text("+\(overflow)")
                            .font(Typography.micro.weight(.medium))
                            .foregroundStyle(Palette.inkFaint)
                            .lineLimit(1)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2.5)
                            .background(Palette.surfaceSunken.opacity(0.75), in: RoundedRectangle(cornerRadius: 5))
                            .fixedSize()
                    }
                }
                .padding(.top, 1)
            }
        }
    }

    private var metaLine: String? {
        let parts = [pub.brand, pub.area, pub.distance?.label].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: PubCardLines.separator)
    }

    @ViewBuilder
    private var closingRow: some View {
        if !pub.status.serving {
            Text(PubCardLines.status(pub.status))
                .font(Typography.secondary)
                .foregroundStyle(Palette.inkFaint)
                .lineLimit(1)
        } else {
            let dotColor: Color = switch pub.open.state {
            case .open: pub.open.closingSoon ? Palette.warn : Palette.good
            case .closed, .unknown: Palette.inkFaint
            }
            HStack(spacing: 5) {
                Circle()
                    .fill(dotColor)
                    .frame(width: 6, height: 6)
                Text(pub.open.label)
                    .font(Typography.secondary.weight(.medium))
                    .foregroundStyle(pub.open.state == .open ? dotColor : Palette.inkMuted)
                if let tonight = pub.tonight?.label {
                    Text(PubCardLines.separator + tonight)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                }
            }
            .lineLimit(1)
        }
    }

    private var ratingAndQuoteText: Text? {
        var result: Text?
        if let rating = pub.rating {
            let label = pub.ratingLabel ?? String(format: "%.1f", rating)
            var t = Text("★ ").foregroundStyle(Palette.beerBright)
                + Text(label).fontWeight(.semibold).foregroundStyle(Palette.ink)
            if pub.reviewCount > 0 {
                t = t + Text(" (\(pub.reviewCount))").foregroundStyle(Palette.inkFaint)
            }
            result = t
        }
        if let quote = pub.quote {
            let quoteText = Text("“\(quote.text)”").foregroundStyle(Palette.inkMuted)
            if let existing = result {
                result = existing + Text(PubCardLines.separator).foregroundStyle(Palette.inkFaint) + quoteText
            } else {
                result = quoteText
            }
        }
        return result
    }

    private struct CardTag: Identifiable, Hashable {
        let id: String
        let label: String
        let isTonight: Bool
    }

    /// Lower number = rarer / more interesting feature shown first on listings.
    /// Super-common features like Garden and Kitchen are pushed to the end.
    private static let featurePriority: [String: Int] = [
        "pinball": 1,
        "comedy": 2,
        "karaoke": 3,
        "quiz_night": 4,
        "live_music": 5,
        "pool": 6,
        "darts": 7,
        "board_games": 8,
        "fireplace": 9,
        "craft_beer": 12,
        "real_ale": 13,
        "live_sports": 14,
        "dog_friendly": 15,
        "food": 20,
        "kitchen": 21,
        "garden": 22,
    ]

    private var bottomTags: [CardTag] {
        var tags: [CardTag] = []
        if pub.quizTonight == true {
            tags.append(CardTag(id: "quiz_tonight", label: "Quiz tonight", isTonight: true))
        }
        if pub.karaokeTonight == true {
            tags.append(CardTag(id: "karaoke_tonight", label: "Karaoke tonight", isTonight: true))
        }
        if pub.amenity.kind != "pub" {
            tags.append(CardTag(id: "amenity_\(pub.amenity.kind)", label: pub.amenity.label, isTonight: false))
        }

        let sortedFeatures = pub.features
            .filter { feature in
                if feature.key == "quiz_night" && pub.quizTonight == true { return false }
                if feature.key == "karaoke" && pub.karaokeTonight == true { return false }
                return true
            }
            .sorted { lhs, rhs in
                let p1 = Self.featurePriority[lhs.key] ?? 11
                let p2 = Self.featurePriority[rhs.key] ?? 11
                return p1 < p2
            }

        var insertedListed = false
        for feature in sortedFeatures {
            let priority = Self.featurePriority[feature.key] ?? 11
            if pub.listed && !insertedListed && priority > 10 {
                tags.append(CardTag(id: "listed", label: "Listed", isTonight: false))
                insertedListed = true
            }
            tags.append(CardTag(id: feature.key, label: feature.label, isTonight: false))
        }
        if pub.listed && !insertedListed {
            tags.append(CardTag(id: "listed", label: "Listed", isTonight: false))
        }
        return tags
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
