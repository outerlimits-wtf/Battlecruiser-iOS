import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// The Reviews tab: what drinkers said, newest first, the first three then
/// the rest on request; signed in, a review of your own, Edit and Delete on
/// yours and Report on everyone else's.
struct ReviewsTab: View {
    let pubID: String
    let reviews: [Review]
    let context: PanelContext
    /// A review to bring into view and light up, from a tap on the quote.
    let focusID: Int?
    let onChanged: (WriteResult) -> Void
    var requireSignIn: (String, String, @escaping () -> Void) -> Void = { _, _, action in action() }

    /// How many show before "Show more".
    static let collapsedCount = 3

    @State private var isExpanded = false
    @State private var isComposing = false
    @State private var reporting: ReportTarget?
    /// Your review open in the composer, in place of its row.
    @State private var editingID: Int?

    /// The scroll id for a review.
    static func anchor(_ id: Int) -> String { "review-\(id)" }

    private var hasOwnReview: Bool {
        reviews.contains { $0.canEdit == true || $0.canRemove == true }
    }

    private var averageLabel: String? {
        guard !reviews.isEmpty else { return nil }
        let avg = Double(reviews.map(\.rating).reduce(0, +)) / Double(reviews.count)
        return String(format: "%.1f", avg)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            summaryStrip
            if isComposing, context.session.isSignedIn, !hasOwnReview {
                ReviewComposer(
                    pubID: pubID,
                    context: context,
                    onPosted: { result in
                        isComposing = false
                        onChanged(result)
                    },
                    onCancel: { isComposing = false }
                )
            }
            if reviews.isEmpty {
                Text("Not a word from anybody. Make of that what you will.")
                    .font(Typography.body)
                    .foregroundStyle(Palette.inkMuted)
                    .padding(.vertical, Metrics.s)
            }
            ForEach(isExpanded ? reviews : Array(reviews.prefix(Self.collapsedCount))) { review in
                Group {
                    if review.id == editingID {
                        ReviewComposer(
                            pubID: pubID, context: context, editing: review,
                            onPosted: { result in
                                editingID = nil
                                onChanged(result)
                            },
                            onCancel: { editingID = nil }
                        )
                    } else {
                        ReviewRow(review: review, pubID: pubID, context: context,
                                  onEdit: review.canEdit == true ? { editingID = review.id } : nil,
                                  onDelete: review.canRemove == true ? { delete(review) } : nil,
                                  onRequireSignIn: requireSignIn, onChanged: onChanged)
                    }
                }
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(review.id == focusID ? Palette.beerBright : .clear, lineWidth: 2)
                    )
                    .id(Self.anchor(review.id))
                    .contextMenu { menu(for: review) }
            }
            if reviews.count > Self.collapsedCount && !isExpanded {
                Button("Show \(reviews.count - Self.collapsedCount) more") { isExpanded = true }
                    .buttonStyle(ChipStyle())
            }
        }
        .sheet(item: $reporting) { ReportSheet(target: $0, context: context) }
        .onChange(of: focusID, initial: true) { _, id in
            // Asked for one that is folded away: unfold, or there is nothing to show.
            if let id, let index = reviews.firstIndex(where: { $0.id == id }), index >= Self.collapsedCount {
                isExpanded = true
            }
        }
    }

    private var summaryStrip: some View {
        HStack(alignment: .center, spacing: Metrics.s) {
            if let avg = averageLabel {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.beerBright)
                    Text(avg)
                        .font(Typography.rowTitle.monospacedDigit())
                        .foregroundStyle(Palette.ink)
                    + Text("/\(context.meta?.limits.maxRating ?? 10)")
                        .font(Typography.secondary.monospacedDigit())
                        .foregroundStyle(Palette.inkMuted)
                    Text("average · \(reviews.count) \(reviews.count == 1 ? "review" : "reviews")")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                }
            } else {
                Text("No reviews yet")
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkMuted)
            }
            Spacer(minLength: Metrics.s)
            if !hasOwnReview && (context.session.isSignedIn || context.session.offersSignIn) && !isComposing {
                Button {
                    if context.session.isSignedIn {
                        withAnimation(.easeInOut(duration: 0.18)) { isComposing = true }
                    } else {
                        requireSignIn("Write a review", "Sign in to rate and review this pub.") {
                            isComposing = true
                        }
                    }
                } label: {
                    Label("Write a review", systemImage: "square.and.pencil")
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(Palette.beer)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Palette.surfaceSunken, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private func menu(for review: Review) -> some View {
        if review.canEdit == true, review.id != editingID {
            Button("Edit my review", systemImage: "pencil") { editingID = review.id }
        }
        if review.canRemove == true {
            Button("Delete my review", systemImage: "trash", role: .destructive) { delete(review) }
        } else if context.session.isSignedIn {
            Button("Report", systemImage: "flag") {
                reporting = ReportTarget(type: "review", id: String(review.id))
            }
        }
    }

    private func delete(_ review: Review) {
        Task {
            if let result = try? await context.writer.deleteReview(review.id, from: pubID) {
                onChanged(result)
            }
        }
    }
}
