import SwiftUI
import DesignSystem
import PubDBModels

/// The Overview tab, in the web's order: tonight, what's there, the price of
/// a Guinness, opening hours, contact, and the pubs nearby.
struct OverviewTab: View {
    let summary: PubSummary
    let detail: PubDetail?
    let nearby: [PubSummary]
    let onSelectPub: (PubSummary) -> Void
    /// Signed in: answering features and reporting prices.
    let writer: FactWriter?
    var offersSignIn = false
    var requireSignIn: (String, String, @escaping () -> Void) -> Void = { _, _, action in action() }
    var sendFact: (String, String, String?) -> Void = { _, _, _ in }
    var onReportNight: (() -> Void)? = nil
    var onEditHours: (() -> Void)? = nil
    var onOpenReviews: () -> Void = {}
    let priceBounds: ClosedRange<Int>
    /// The price form's When row (S23): whether the field takes a date, and how far back.
    var priceDatable = false
    var maxObservedDays = PaidDate.fallbackMaxDays

    @State private var optimisticFeatures: [String: FeatureValue] = [:]
    @State private var answerTick = 0

    private func mergedFeatures(_ features: [FeatureAnswer]) -> [FeatureAnswer] {
        guard !optimisticFeatures.isEmpty else { return features }
        return features.map { feature in
            if let override = optimisticFeatures[feature.key] {
                return feature.withValue(override)
            }
            return feature
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.xl) {
            if let detail {
                let features = mergedFeatures(detail.features)
                TonightFacts(tonight: detail.weekTable.first(where: \.isTonight), gardenCloses: detail.gardenCloses, gardenClosesLabel: detail.gardenClosesLabel)
                WhatsThere(features: features, quizNightDay: detail.quizNightDay, karaokeNightDay: detail.karaokeNightDay)
                if writer != nil || offersSignIn {
                    FeatureAnswers(features: features) { key, value in
                        requireSignIn("Answer what's here", "Sign in to share what \(summary.name) has.") {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                optimisticFeatures[key] = (value == "yes" ? .yes : .no)
                            }
                            answerTick += 1
                            sendFact(key, value, nil)
                        }
                    }
                    .sensoryFeedback(.selection, trigger: answerTick)
                }
            }
            GuinnessCard(
                pubName: summary.name,
                guinness: summary.guinness,
                history: detail?.priceHistory,
                priceBounds: priceBounds,
                priceDatable: priceDatable,
                maxObservedDays: maxObservedDays,
                canReport: writer != nil || offersSignIn,
                requireSignIn: requireSignIn,
                sendPrice: { pence, observedOn in
                    sendFact("guinness_price", pence, observedOn)
                }
            )
            if let detail {
                WeekTable(
                    rows: detail.weekTable,
                    quizNightDay: detail.quizNightDay,
                    karaokeNightDay: detail.karaokeNightDay,
                    onReportNight: onReportNight,
                    onEditHours: onEditHours
                )
            }
            ReviewCalloutCard(
                pubName: summary.name,
                ratingLabel: summary.ratingLabel,
                reviewCount: detail?.reviews.count ?? summary.reviewCount,
                onOpenReviews: onOpenReviews
            )
            if let detail {
                ContactPills(contact: detail.contact)
            }
            NearbyStrip(pubs: nearby, onSelect: onSelectPub)
        }
        .onChange(of: summary.id) {
            optimisticFeatures.removeAll()
        }
        .onChange(of: detail?.features) { _, latest in
            guard let latest else { return }
            // Drop any optimistic entry the server has now confirmed.
            for feature in latest where optimisticFeatures[feature.key] == feature.value {
                optimisticFeatures.removeValue(forKey: feature.key)
            }
        }
    }
}
