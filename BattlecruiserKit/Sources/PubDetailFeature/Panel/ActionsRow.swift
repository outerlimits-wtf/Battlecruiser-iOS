import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBClient
import PubDBModels

/// Directions, then Save, Been here and Fix: the web's round buttons. Signed
/// out, they stay visible and ask the visitor to sign in on tap.
struct ActionsRow: View {
    let summary: PubSummary
    let context: PanelContext
    /// Fix mode, on while correcting the pub; nil while detail is still loading.
    var isFixing: Binding<Bool>? = nil
    /// Runs `action` immediately when signed in, or prompts sign-in first.
    var requireSignIn: (String, String, @escaping () -> Void) -> Void
    @State private var isShowingDirections = false

    private var showsAccountActions: Bool {
        context.session.isSignedIn || context.session.offersSignIn
    }

    var body: some View {
        HStack(spacing: Metrics.m) {
            ActionButton(title: "Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill", isPrimary: true) {
                Haptics.tap()
                isShowingDirections = true
            }
            if showsAccountActions {
                mark(.watchlist, on: "Saved", off: "Save", image: "bookmark",
                     promptTitle: "Save this pub",
                     promptMessage: "Sign in to save \(summary.name) to your hit list.")
                mark(.visited, on: "Been here", off: "Been here", image: "checkmark.circle",
                     promptTitle: "Tick off this pub",
                     promptMessage: "Sign in to keep track of pubs you've been to.")
            }
            if let isFixing, showsAccountActions {
                ActionButton(
                    title: isFixing.wrappedValue ? "Done" : "Fix",
                    systemImage: isFixing.wrappedValue ? "checkmark" : "wrench.and.screwdriver",
                    isOn: isFixing.wrappedValue
                ) {
                    requireSignIn("Update this pub", "Sign in to fix hours, features and details for \(summary.name).") {
                        Haptics.tap()
                        isFixing.wrappedValue.toggle()
                    }
                }
                .accessibilityHint(isFixing.wrappedValue ? "Back to the pub's tabs" : "Correct what we have on this pub")
            }
            Spacer()
        }
        .sheet(isPresented: $isShowingDirections) {
            GetThereSheet(
                name: summary.name,
                links: DirectionsLink.all(name: summary.name, latitude: summary.lat, longitude: summary.lon)
            )
        }
    }

    private func mark(
        _ list: SavedList,
        on: String,
        off: String,
        image: String,
        promptTitle: String,
        promptMessage: String
    ) -> some View {
        let isOn = context.session.isSignedIn && context.marks.contains(summary.id, on: list)
        return ActionButton(title: isOn ? on : off, systemImage: isOn ? image + ".fill" : image, isOn: isOn) {
            requireSignIn(promptTitle, promptMessage) {
                if isOn { Haptics.tap() } else { Haptics.medium() }
                Task { await context.marks.toggle(summary.id, on: list) }
            }
        }
    }
}
