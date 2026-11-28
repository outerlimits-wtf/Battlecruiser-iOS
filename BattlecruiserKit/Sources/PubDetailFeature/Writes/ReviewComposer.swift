import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// "Going out as @you": a score on the server's scale and a few words.
/// Given one of your reviews, it opens filled in and saves the change (S28).
struct ReviewComposer: View {
    let pubID: String
    let context: PanelContext
    /// The review being changed; nil for a new one.
    let editing: Review?
    let onPosted: (WriteResult) -> Void
    /// Shown as Cancel when editing.
    let onCancel: (() -> Void)?

    @State private var rating: Int?
    @State private var text: String
    @State private var isPosting = false
    @State private var error: String?

    init(
        pubID: String,
        context: PanelContext,
        editing: Review? = nil,
        onPosted: @escaping (WriteResult) -> Void,
        onCancel: (() -> Void)? = nil
    ) {
        self.pubID = pubID
        self.context = context
        self.editing = editing
        self.onPosted = onPosted
        self.onCancel = onCancel
        _rating = State(initialValue: editing?.rating)
        _text = State(initialValue: editing?.text ?? "")
    }

    private var actionTitle: String {
        if editing != nil { return isPosting ? "Saving…" : "Save" }
        return isPosting ? "Posting…" : "Post"
    }

    var body: some View {
        let limits = context.meta?.limits
        VStack(alignment: .leading, spacing: Metrics.s) {
            Text(editing == nil
                 ? "Going out as **\(context.session.user?.label ?? "Anonymous")**"
                 : "Editing your review")
                .font(Typography.secondary)
                .foregroundStyle(Palette.inkMuted)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach((limits?.minRating ?? 1)...(limits?.maxRating ?? 10), id: \.self) { score in
                        Button("\(score)") { rating = score }
                            .font(Typography.body.weight(.semibold))
                            .frame(width: 32, height: 32)
                            .foregroundStyle(rating == score ? Palette.onBeer : Palette.ink)
                            .background(rating == score ? Palette.beer : Palette.surfaceSunken, in: Circle())
                            .accessibilityLabel(spokenScore(score, max: limits?.maxRating ?? 10))
                            .accessibilityAddTraits(rating == score ? .isSelected : [])
                    }
                }
            }
            Text(rating.flatMap(ScoreWord.word(for:)) ?? "Pick a score")
                .font(Typography.secondary.weight(.semibold))
                .foregroundStyle(rating == nil ? Palette.inkMuted : Palette.ink)
                .accessibilityHidden(true)
            TextField("Great pint, shocking carpet…", text: $text, axis: .vertical)
                .lineLimit(3...6)
                .padding(Metrics.m)
                .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: Metrics.inputRadius))
                .onChange(of: text) { _, value in
                    let max = limits?.maxReviewBody ?? 2000
                    if value.count > max { text = String(value.prefix(max)) }
                }
            if let error {
                Text(error).font(Typography.secondary).foregroundStyle(Palette.bad)
            }
            HStack(spacing: Metrics.s) {
                Button(actionTitle, action: post)
                    .buttonStyle(ChipStyle(isSelected: true))
                    .disabled(isPosting)
                if let onCancel {
                    Button("Cancel", action: onCancel)
                        .buttonStyle(ChipStyle())
                        .disabled(isPosting)
                }
            }
        }
        .padding(Metrics.l)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
        .overlay(RoundedRectangle(cornerRadius: Metrics.cardRadius).stroke(Palette.surfaceSunken))
    }

    private func spokenScore(_ score: Int, max: Int) -> String {
        let base = "\(score) out of \(max)"
        guard let word = ScoreWord.word(for: score) else { return base }
        return "\(base), \(word)"
    }

    private func post() {
        guard let rating else {
            let limits = context.meta?.limits
            error = "Pick a rating from \(limits?.minRating ?? 1) to \(limits?.maxRating ?? 10)."
            return
        }
        isPosting = true
        error = nil
        let body = text.trimmingCharacters(in: .whitespacesAndNewlines)
        Task {
            defer { isPosting = false }
            do {
                let words = body.isEmpty ? nil : body
                let result: WriteResult
                if let editing {
                    result = try await context.writer.changeReview(editing.id, on: pubID, rating: rating, body: words, near: context.location)
                } else {
                    result = try await context.writer.postReview(pubID, rating: rating, body: words, near: context.location)
                }
                self.rating = nil
                text = ""
                onPosted(result)
            } catch {
                self.error = PubDBError.wrapping(error)?.userMessage
            }
        }
    }
}
