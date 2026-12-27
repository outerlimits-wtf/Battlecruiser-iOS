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
    var onEditHours: (() -> Void)? = nil
    var onOpenReviews: () -> Void = {}
    let priceBounds: ClosedRange<Int>
    /// The price form's When row (S23): whether the field takes a date, and how far back.
    var priceDatable = false
    var maxObservedDays = PaidDate.fallbackMaxDays

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.xl) {
            if let detail {
                TonightFacts(tonight: detail.weekTable.first(where: \.isTonight), gardenCloses: detail.gardenCloses, gardenClosesLabel: detail.gardenClosesLabel)
                WhatsThere(features: detail.features, quizNightDay: detail.quizNightDay, karaokeNightDay: detail.karaokeNightDay)
                if writer != nil || offersSignIn {
                    FeatureAnswers(features: detail.features) { key, value in
                        requireSignIn("Answer what's here", "Sign in to share what \(summary.name) has.") {
                            sendFact(key, value, nil)
                        }
                    }
                }
            }
            if let guinness = summary.guinness {
                GuinnessCard(guinness: guinness, history: detail?.priceHistory)
            }
            if let writer {
                PriceReport(
                    title: summary.guinness == nil ? "Add the price of a Guinness" : "Report the price you paid",
                    min: priceBounds.lowerBound,
                    max: priceBounds.upperBound,
                    datable: priceDatable,
                    maxDays: maxObservedDays,
                    writer: writer
                )
            }
            if let detail {
                WeekTable(rows: detail.weekTable, onEditHours: onEditHours)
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
    }
}
