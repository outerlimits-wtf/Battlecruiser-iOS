import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// One review: who, the score in beer, when, and what they said.
struct ReviewRow: View {
    let review: Review
    let pubID: String
    let context: PanelContext
    /// Opens your own review in the composer; nil on anyone else's.
    var onEdit: (() -> Void)? = nil
    /// Deletes your own review, once confirmed; nil on anyone else's.
    var onDelete: (() -> Void)? = nil
    var onRequireSignIn: ((String, String, @escaping () -> Void) -> Void)? = nil

    let onChanged: (WriteResult) -> Void

    @State private var composing = false
    @State private var draft = ""
    @State private var removing: Reply?
    @State private var busy = false
    @State private var failure: String?
    @State private var confirmsDelete = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            words
            HStack(alignment: .center, spacing: Metrics.l) {
                LikeButton(review: review, pubID: pubID, context: context, onRequireSignIn: onRequireSignIn)
                Button {
                    if context.session.isSignedIn {
                        composing.toggle()
                    } else {
                        onRequireSignIn?("Reply", "Sign in to reply to this review.") { composing = true }
                    }
                } label: {
                    Text("Reply")
                        .font(Typography.secondary.weight(.medium))
                        .foregroundStyle(Palette.inkMuted)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
                .accessibilityHint("Reply to \(review.attribution.label)’s review")
                Spacer(minLength: 0)
                if let onEdit {
                    Button { onEdit() } label: {
                        Text("Edit")
                            .font(Typography.secondary.weight(.medium))
                            .foregroundStyle(Palette.inkMuted)
                            .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Edit my review")
                }
                if onDelete != nil {
                    Menu {
                        Button("Delete my review", systemImage: "trash", role: .destructive) {
                            confirmsDelete = true
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.inkMuted)
                            .frame(width: 28, height: 28)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("More options")
                }
            }
            if !review.replies.isEmpty || (composing && context.session.isSignedIn) || failure != nil {
                thread
                    .disabled(busy)
            }
        }
        .padding(Metrics.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Palette.surfaceSunken, lineWidth: 1)
        )
        .shadow(color: colorScheme == .light ? .black.opacity(0.03) : .clear, radius: 6, y: 2)
        .confirmationDialog("Delete your review?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete my review", role: .destructive) { onDelete?() }
        } message: {
            Text("Its score, words and likes go for good.")
        }
    }

    private var thread: some View {
        VStack(alignment: .leading, spacing: Metrics.s) {
            ForEach(review.replies) { reply in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Avatar(url: reply.avatarUrl.flatMap(URL.init(string:)), name: reply.attribution.label, size: .xs)
                            .accessibilityHidden(true)
                        Text(reply.attribution.label)
                            .font(Typography.secondary.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                        Text(reply.whenLabel)
                            .font(Typography.micro)
                            .foregroundStyle(Palette.inkFaint)
                        Spacer(minLength: 0)
                        if reply.canRemove == true {
                            Button("Delete", role: .destructive) { removing = reply }
                                .font(Typography.micro)
                                .accessibilityLabel("Delete reply by \(reply.attribution.label)")
                        }
                    }
                    Text(reply.text)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Metrics.m)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 12))
                .accessibilityElement(children: .contain)
            }
            if composing && context.session.isSignedIn {
                HStack(spacing: Metrics.s) {
                    TextField("Write a reply…", text: $draft, axis: .vertical)
                        .font(Typography.secondary)
                        .padding(.horizontal, Metrics.m)
                        .padding(.vertical, 8)
                        .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 10))
                    Button("Send") { write() }
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(trimmed.isEmpty ? Palette.inkFaint : Palette.beer)
                        .buttonStyle(.plain)
                        .disabled(trimmed.isEmpty)
                }
            }
            if let failure { Text(failure).font(Typography.secondary).foregroundStyle(Palette.bad) }
        }
        .confirmationDialog("Delete this reply?", isPresented: Binding(
            get: { removing != nil }, set: { if !$0 { removing = nil } }
        ), titleVisibility: .visible, presenting: removing) { reply in
            Button("Delete reply", role: .destructive) { write(deleting: reply) }
        }
    }

    private var trimmed: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func write(deleting reply: Reply? = nil) {
        guard !busy else { return }
        busy = true
        failure = nil
        Task {
            defer { busy = false }
            do {
                let result: WriteResult
                if let reply {
                    result = try await context.writer.deleteReply(
                        reply.id, on: review.id, pubID: pubID, near: context.location
                    )
                } else {
                    result = try await context.writer.postReply(
                        reviewID: review.id, on: pubID, body: trimmed, near: context.location
                    )
                    draft = ""
                    composing = false
                }
                onChanged(result)
            } catch {
                failure = error.localizedDescription
            }
        }
    }

    /// Who, date, score pill on the right, and what they said.
    private var words: some View {
        VStack(alignment: .leading, spacing: Metrics.s) {
            HStack(alignment: .center, spacing: Metrics.s) {
                author
                Text(dateLine)
                    .font(Typography.micro)
                    .foregroundStyle(Palette.inkFaint)
                    .lineLimit(1)
                Spacer(minLength: Metrics.xs)
                HStack(spacing: 3) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(Palette.beerBright)
                    Text(review.ratingLabel ?? "\(review.rating)/10")
                        .font(Typography.secondary.weight(.semibold).monospacedDigit())
                        .foregroundStyle(Palette.ink)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Palette.surfaceSunken, in: Capsule())
            }
            if let text = review.text {
                Text(text)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
        .accessibilityActions {
            if let open = openProfile {
                Button("Show \(review.attribution.label)'s profile", action: open)
            }
            if let onEdit {
                Button("Edit my review", action: onEdit)
            }
            if onDelete != nil {
                Button("Delete my review") { confirmsDelete = true }
            }
        }
    }

    /// Picture and handle: tap them for the reviewer's profile, when they
    /// are a person and the panel can show one.
    @ViewBuilder
    private var author: some View {
        let label = HStack(spacing: Metrics.s) {
            Avatar(url: review.avatarURL, name: review.attribution.label, size: .xs)
            Text(review.attribution.label)
                .font(Typography.body.weight(.semibold))
                .foregroundStyle(Palette.ink)
        }
        if let open = openProfile {
            Button(action: open) { label.contentShape(Rectangle()) }
                .buttonStyle(.plain)
        } else {
            label
        }
    }

    /// "2 days ago · edited 2h ago" once changed.
    private var dateLine: String {
        review.editedLabel.map { "\(review.whenLabel) · \($0)" } ?? review.whenLabel
    }

    private var openProfile: (() -> Void)? {
        guard let link = ProfileLink(review.attribution), let open = context.onOpenProfile else { return nil }
        return { open(link) }
    }

    /// "Rated 5 out of 10 by @goatloaf, 11 Sept 2026. How u kicking me in at 10"
    private var spokenLabel: String {
        let heading = "Rated \(review.rating) out of 10 by \(review.attribution.label), \(dateLine.replacingOccurrences(of: " · ", with: ", "))."
        return review.text.map { "\(heading) \($0)" } ?? heading
    }
}
