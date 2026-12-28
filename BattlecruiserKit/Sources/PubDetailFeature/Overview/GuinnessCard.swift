import SwiftUI
import DesignSystem
import PubDBModels

/// How fresh the latest Guinness price report is, driving the colour of `agoLabel`.
enum GuinnessFreshness: Equatable {
    /// Reported within the last month (≤ 1 calendar month ago) — shown in green.
    case fresh
    /// Between 1 and 8 months ago — neutral muted ink.
    case normal
    /// Older than 8 calendar months — shown in orange.
    case stale

    static func of(updatedAt: String, now: Date = .now, calendar: Calendar = .current) -> GuinnessFreshness {
        guard let date = PriceGraph.date(updatedAt) else { return .normal }
        if let oneMonthAgo = calendar.date(byAdding: .month, value: -1, to: now), date >= oneMonthAgo {
            return .fresh
        }
        if let eightMonthsAgo = calendar.date(byAdding: .month, value: -8, to: now), date < eightMonthsAgo {
            return .stale
        }
        return .normal
    }
}

/// "PRICE OF A GUINNESS": shows the latest reported price (never greyed out),
/// colours the relative age green within a month or orange past 8 months,
/// expands to the price history graph when there are ≥ 2 reports, and offers a
/// quick inline "+ Update" / "+ Add" price flow (prompting sign-in if needed).
struct GuinnessCard: View {
    let pubName: String
    let guinness: Guinness?
    let history: PriceHistory?
    let priceBounds: ClosedRange<Int>
    var priceDatable = false
    var maxObservedDays = PaidDate.fallbackMaxDays
    var canReport = false
    var requireSignIn: (String, String, @escaping () -> Void) -> Void = { _, _, action in action() }
    var sendPrice: (String, String?) -> Void = { _, _ in }

    @State private var isExpanded = false
    @State private var isReporting = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let guinness {
            pricedCard(guinness)
        } else if canReport {
            emptyCard
        }
    }

    private func pricedCard(_ guinness: Guinness) -> some View {
        let freshness = GuinnessFreshness.of(updatedAt: guinness.updatedAt)
        return VStack(alignment: .leading, spacing: Metrics.m) {
            HStack(spacing: Metrics.s) {
                priceLead(guinness, freshness: freshness)
                    .layoutPriority(1)
                Spacer(minLength: Metrics.xs)
                if canReport {
                    Button {
                        toggleReport(
                            title: "Update Guinness price",
                            message: "Sign in to report what you paid for a pint of Guinness at \(pubName)."
                        )
                    } label: {
                        Label(isReporting ? "Cancel" : "Update", systemImage: isReporting ? "xmark" : "plus")
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(isReporting ? Palette.inkMuted : Palette.beer)
                            .lineLimit(1)
                            .fixedSize()
                            .padding(.horizontal, Metrics.s + 2)
                            .padding(.vertical, 6)
                            .background(
                                isReporting ? Palette.surface : Palette.beerSoft,
                                in: Capsule()
                            )
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .accessibilityLabel(isReporting ? "Cancel price update" : "Update the price of a Guinness")
                }
                if canExpand {
                    Button(action: toggleGraph) {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(Palette.inkMuted)
                            .frame(width: 28, height: 28)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .accessibilityLabel(isExpanded ? "Hide price history" : "Show price history")
                }
            }
            if isReporting {
                PriceReport(
                    min: priceBounds.lowerBound,
                    max: priceBounds.upperBound,
                    datable: priceDatable,
                    maxDays: maxObservedDays,
                    onSubmit: { pence, observedOn in
                        sendPrice(pence, observedOn)
                        isReporting = false
                    }
                )
            }
            if isExpanded, let history {
                PriceGraph(history: history)
            }
        }
        .padding(Metrics.l)
        .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
    }

    @ViewBuilder
    private func priceLead(_ guinness: Guinness, freshness: GuinnessFreshness) -> some View {
        let content = HStack(spacing: Metrics.m) {
            Image(uiImage: BrandImage.guinness)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 32)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                SectionHeader("Price of a Guinness")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                HStack(alignment: .firstTextBaseline, spacing: Metrics.s) {
                    Text(guinness.formatted)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                    Text(guinness.agoLabel)
                        .font(freshness == .normal ? Typography.secondary : Typography.secondary.weight(.semibold))
                        .foregroundStyle(freshnessColor(freshness))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }
        }
        if canExpand {
            Button(action: toggleGraph) {
                content.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shows every price reported")
        } else {
            content
        }
    }

    private var emptyCard: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            Button {
                toggleReport(
                    title: "Add a Guinness price",
                    message: "Sign in to share what a pint of Guinness costs at \(pubName)."
                )
            } label: {
                HStack(spacing: Metrics.m) {
                    Image(uiImage: BrandImage.guinness)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 28)
                        .accessibilityHidden(true)
                    Text("Add the price of a Guinness")
                        .font(Typography.body.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                    Spacer(minLength: Metrics.s)
                    Label(isReporting ? "Cancel" : "Add", systemImage: isReporting ? "xmark" : "plus")
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(isReporting ? Palette.inkMuted : Palette.beer)
                        .padding(.horizontal, Metrics.s + 2)
                        .padding(.vertical, 6)
                        .background(
                            isReporting ? Palette.surface : Palette.beerSoft,
                            in: Capsule()
                        )
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isReporting {
                PriceReport(
                    min: priceBounds.lowerBound,
                    max: priceBounds.upperBound,
                    datable: priceDatable,
                    maxDays: maxObservedDays,
                    onSubmit: { pence, observedOn in
                        sendPrice(pence, observedOn)
                        isReporting = false
                    }
                )
            }
        }
        .padding(.horizontal, Metrics.l)
        .padding(.vertical, Metrics.m)
        .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
    }

    private var canExpand: Bool {
        (history?.points.count ?? 0) >= 2
    }

    private func toggleGraph() {
        if reduceMotion {
            isExpanded.toggle()
        } else {
            withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
        }
    }

    private func toggleReport(title: String, message: String) {
        if isReporting {
            isReporting = false
            return
        }
        requireSignIn(title, message) {
            if reduceMotion {
                isReporting = true
            } else {
                withAnimation(.easeInOut(duration: 0.2)) { isReporting = true }
            }
        }
    }

    private func freshnessColor(_ freshness: GuinnessFreshness) -> Color {
        switch freshness {
        case .fresh: Palette.good
        case .normal: Palette.inkMuted
        case .stale: Palette.warn
        }
    }
}
