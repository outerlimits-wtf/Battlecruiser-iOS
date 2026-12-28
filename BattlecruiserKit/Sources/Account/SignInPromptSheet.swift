import SwiftUI
import AppEnvironment
import DesignSystem

/// Why a signed-out visitor was asked to sign in, and what to run once they do.
public struct SignInPrompt: Identifiable {
    public let id = UUID()
    public let title: String
    public let message: String
    public let onSignedIn: (() -> Void)?

    public init(title: String, message: String, onSignedIn: (() -> Void)? = nil) {
        self.title = title
        self.message = message
        self.onSignedIn = onSignedIn
    }
}

/// Shown when a signed-out visitor taps an action that needs an account (follow,
/// save, edit, photo, price, review): explains why and opens WorkOS sign-in right
/// where they are.
public struct SignInPromptSheet: View {
    private let prompt: SignInPrompt
    private let session: SessionModel
    @Environment(\.dismiss) private var dismiss

    public init(prompt: SignInPrompt, session: SessionModel) {
        self.prompt = prompt
        self.session = session
    }

    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Metrics.l) {
                VStack(alignment: .leading, spacing: Metrics.s) {
                    Text(prompt.title)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                    Text(prompt.message)
                        .font(Typography.body)
                        .foregroundStyle(Palette.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let message = session.message {
                    Text(message)
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.bad)
                }
                SignInButton(session: session)
                Text("Reading is free. Adding needs a name.")
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkFaint)
                Spacer(minLength: 0)
            }
            .padding(Metrics.l)
            .background(Palette.canvas)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Not now") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .onChange(of: session.isSignedIn) { _, signedIn in
            guard signedIn else { return }
            dismiss()
            prompt.onSignedIn?()
        }
    }
}
