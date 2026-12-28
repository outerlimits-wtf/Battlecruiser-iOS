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
    @State private var reporting: ReportTarget?
    /// Your review open in the composer, in place of its row.
    @State private var editingID: Int?

    /// The scroll id for a review.
    static func anchor(_ id: Int) -> String { "review-\(id)" }

    private var hasOwnReview: Bool {
        reviews.contains { $0.canEdit == true || $0.canRemove == true }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.l) {
            if context.session.isSignedIn {
                if !hasOwnReview {
                    ReviewComposer(pubID: pubID, context: context, onPosted: onChanged)
                }
            } else if context.session.offersSignIn {
                VStack(alignment: .leading, spacing: Metrics.s) {
                    Text("Rate or review this pub")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    Text("Score it out of \(context.meta?.limits.maxRating ?? 10) and leave a few words for the next drinker.")
                        .font(Typography.body)
                        .foregroundStyle(Palette.inkMuted)
                    Button("Write a review") {
                        requireSignIn("Write a review", "Sign in to rate and review this pub.") {}
                    }
                    .buttonStyle(ChipStyle(isSelected: true))
                    .padding(.top, 2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Metrics.l)
                .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
                .overlay(RoundedRectangle(cornerRadius: Metrics.cardRadius).stroke(Palette.surfaceSunken))
            }
            if reviews.isEmpty {
                Text("Not a word from anybody. Make of that what you will.")
                    .font(Typography.body)
                    .foregroundStyle(Palette.inkMuted)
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
                    .padding(Metrics.s)
                    .overlay(
                        RoundedRectangle(cornerRadius: Metrics.cardRadius)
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
