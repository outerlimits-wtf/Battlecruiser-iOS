import SwiftUI
import Account
import DesignSystem
import PubDBClient
import PubDBModels

/// One pub in full, in the bottom sheet over the map, laid out as the web's
/// panel: photos, name and status, actions, then Overview, Reviews and About.
///
/// The map stays usable behind it, so tapping another pin switches pubs
/// without closing anything. Draws from the summary straight away and fills
/// in the rest when the detail arrives.
public struct PubDetailPanel: View {
    let model: PubDetailModel
    let context: PanelContext
    private let onClose: () -> Void
    private let onSelectPub: (PubSummary) -> Void
    @State var tab: PanelTab = .overview
    @State var toast: ToastMessage?
    @State var isAddingPhoto = false
    @State var reporting: ReportTarget?
    @State var removingPhoto: Photo?
    @State var signInPrompt: SignInPrompt?
    /// The review the quote asked for, brought into view on the Reviews tab.
    @State var focusReview: Int?
    /// Fix mode: the Fix panel in place of the tabs.
    @State var isFixing = false
    /// At peek only a strip shows: the name goes there, over the photos.
    @Environment(\.sheetIsCollapsed) private var isCollapsed
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        model: PubDetailModel,
        context: PanelContext,
        onClose: @escaping () -> Void,
        onSelectPub: @escaping (PubSummary) -> Void
    ) {
        self.model = model
        self.context = context
        self.onClose = onClose
        self.onSelectPub = onSelectPub
    }

    /// Half → peek shrinks the photo into the peek bar's thumbnail (U32),
    /// unless Reduce Motion is on, when the bar just fades in as before.
    private var morphsPhoto: Bool { !reduceMotion && model.summary != nil }

    public var body: some View {
        ScrollViewReader { scroller in
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
                if let summary = model.summary {
                    GalleryStrip(
                        photos: model.detail?.photos ?? summary.photo.map { [$0] } ?? [],
                        name: summary.name,
                        emoji: summary.amenity.symbol.emoji,
                        onAdd: (context.session.isSignedIn || context.session.offersSignIn) ? {
                            requireSignIn("Add a photo", "Sign in to add a photo of \(summary.name).") {
                                isAddingPhoto = true
                            }
                        } : nil,
                        onReport: context.session.isSignedIn ? { photo in
                            reporting = photo.id.map { ReportTarget(type: "photo", id: $0) }
                        } : nil,
                        onRemove: (context.session.user?.admin == true && isFixing) ? { photo in
                            removingPhoto = photo
                        } : nil
                    )
                    VStack(alignment: .leading, spacing: Metrics.l) {
                        if let savedAt = model.showingCachedFrom {
                            FreshnessLabel(fetchedAt: savedAt)
                        }
                        PanelHeader(summary: summary, city: model.detail?.city, kindNote: kindNote(summary))
                        ActionsRow(
                            summary: summary,
                            context: context,
                            isFixing: model.detail != nil ? $isFixing : nil,
                            requireSignIn: requireSignIn
                        )
                        // Above the tabs, so it shows whichever tab is open;
                        // not while fixing, where it only pushes the fields down.
                        if let quote = summary.quote, !isFixing {
                            QuoteCard(
                                quote: quote,
                                review: model.detail?.reviews.first { $0.id == quote.reviewId },
                                reviewCount: summary.reviewCount,
                                maxRating: context.meta?.limits.maxRating ?? 10,
                                onOpenReview: { openReviews(at: $0) },
                                onOpenReviews: { openReviews(at: nil) }
                            )
                        }
                    }
                    .padding(Metrics.l)
                    if isFixing, let detail = model.detail, let writer = factWriter(detail.id) {
                        PanelStatus(model: model)
                        FixPanel(
                            layout: FixLayout(fields: context.meta?.contributableFields ?? [], editable: detail.editable),
                            detail: detail,
                            meta: context.meta,
                            writer: writer
                        )
                        .padding(Metrics.l)
                    } else {
                        Section {
                            PanelStatus(model: model)
                            tabContent(summary)
                                .padding(Metrics.l)
                                .contentShape(Rectangle())
                                .simultaneousGesture(tabSwipeGesture)
                        } header: {
                            PanelTabBar(selection: $tab, reviewCount: model.detail?.reviews.count ?? summary.reviewCount)
                        }
                    }
                } else if let name = model.placeholderName {
                    // Chosen from a map pin: the name now, the rest on arrival.
                    Text(name)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .padding(Metrics.l)
                        .padding(.top, Metrics.xl)
                    PanelStatus(model: model)
                }
            }
            .padding(.bottom, 120)
        }
        .sheetScrollable()
        .onChange(of: focusReview) { _, id in
            guard let id else { return }
            Task {
                try? await Task.sleep(for: .milliseconds(150))
                withAnimation { scroller.scrollTo(ReviewsTab.anchor(id), anchor: .top) }
            }
        }
        }
        .overlay(alignment: .top) {
            if isCollapsed, let name = model.summary?.name ?? model.placeholderName {
                PeekBar(summary: model.summary, name: name, hidesPhoto: morphsPhoto)
                    // Over the strip at once, so only the shrinking photo moves.
                    .transition(morphsPhoto ? .identity : .opacity)
            }
        }
        .overlay(alignment: .topLeading) {
            if morphsPhoto, let summary = model.summary {
                ShrinkingPhoto(
                    photo: model.detail?.photos.first ?? summary.photo,
                    name: summary.name,
                    emoji: summary.amenity.symbol.emoji,
                    isCollapsed: isCollapsed
                )
            }
        }
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onClose).padding(.top, Metrics.s)
        }
        .toast($toast)
        .sheet(isPresented: $isAddingPhoto) {
            if let id = model.selectedID {
                PhotoUploadSheet(pubID: id, context: context) { message in
                    toast = ToastMessage(message)
                    model.refresh()
                }
            }
        }
        .sheet(item: $reporting) { ReportSheet(target: $0, context: context) }
        .confirmationDialog(
            "Remove this photo?",
            isPresented: Binding(
                get: { removingPhoto != nil },
                set: { if !$0 { removingPhoto = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let photo = removingPhoto, let pubID = model.selectedID {
                Button("Remove photo", role: .destructive) {
                    removingPhoto = nil
                    removePhoto(photo, from: pubID)
                }
            }
        } message: {
            Text(removingPhoto?.id != nil
                 ? "This permanently deletes the uploaded photo."
                 : "This hides the photo from this pub.")
        }
        .sheet(item: $signInPrompt) { prompt in
            SignInPromptSheet(prompt: prompt, session: context.session)
        }
        .onChange(of: model.selectedID) {
            tab = .overview
            focusReview = nil
            isFixing = false
        }
        .onChange(of: context.session.isSignedIn) { _, signedIn in
            if !signedIn { isFixing = false }
        }
    }

    @ViewBuilder
    private func tabContent(_ summary: PubSummary) -> some View {
        VStack(alignment: .leading, spacing: Metrics.xl) {
            switch tab {
            case .overview:
                OverviewTab(
                    summary: summary,
                    detail: model.detail,
                    nearby: model.similar,
                    onSelectPub: onSelectPub,
                    writer: factWriter(summary.id),
                    offersSignIn: context.session.offersSignIn,
                    requireSignIn: requireSignIn,
                    sendFact: { key, value, observedOn in
                        factWriter(summary.id)?.send(key, value, observedOn: observedOn)
                    },
                    onEditHours: (context.session.isSignedIn || context.session.offersSignIn) && model.detail != nil ? {
                        requireSignIn("Update opening hours", "Sign in to edit opening hours for \(summary.name).") {
                            isFixing = true
                        }
                    } : nil,
                    onOpenReviews: { openReviews(at: nil) },
                    priceBounds: priceBounds,
                    priceDatable: priceField?.datable ?? false,
                    maxObservedDays: context.meta?.limits.maxObservedDays ?? PaidDate.fallbackMaxDays
                )
            case .reviews:
                if let detail = model.detail {
                    ReviewsTab(pubID: detail.id, reviews: detail.reviews, context: context, focusID: focusReview, onChanged: changed, requireSignIn: requireSignIn)
                        .id(detail.id)
                }
            case .about:
                if let detail = model.detail {
                    AboutTab(detail: detail, onRemove: context.session.isSignedIn ? { removeFact($0, from: detail.id) } : nil)
                }
            }
        }
    }

    /// Runs `action` straight away when signed in, or asks the visitor to sign
    /// in first and runs `action` once they return.
    private func requireSignIn(_ title: String, _ message: String, then action: @escaping () -> Void) {
        if context.session.isSignedIn {
            action()
        } else if context.session.offersSignIn {
            signInPrompt = SignInPrompt(title: title, message: message, onSignedIn: action)
        }
    }

    /// The Reviews tab, brought into view at one review or at the top.
    private func openReviews(at id: Int?) {
        focusReview = id
        tab = .reviews
    }

    /// Horizontal swipe switches Overview ↔ Reviews ↔ About without stealing vertical scroll.
    private var tabSwipeGesture: some Gesture {
        DragGesture(minimumDistance: 36, coordinateSpace: .local)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard abs(dx) > 60, abs(dx) > abs(dy) * 1.6 else { return }
                let tabs = PanelTab.allCases
                guard let current = tabs.firstIndex(of: tab) else { return }
                let next = dx < 0 ? tabs.index(after: current) : tabs.index(before: current)
                guard tabs.indices.contains(next) else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                    tab = tabs[next]
                }
            }
    }

    private func kindNote(_ summary: PubSummary) -> String? {
        guard let kind = summary.amenity.kind else { return nil }
        return context.meta?.venueKinds.first { $0.key == kind }?.note
    }
}

