import AuthenticationServices
import SwiftUI
import AppEnvironment
import Auth
import DesignSystem

/// Why a signed-out visitor was asked to sign in, and what to run once they do.
package struct SignInPrompt: Identifiable {
    package let id = UUID()
    let title: String
    let message: String
    let onSignedIn: (() -> Void)?

    package init(title: String, message: String, onSignedIn: (() -> Void)? = nil) {
        self.title = title
        self.message = message
        self.onSignedIn = onSignedIn
    }
}

/// Shown when a signed-out user taps an edit, save, photo, price or review
/// action: explains why and opens WorkOS sign-in right from the pub sheet.
package struct SignInPromptSheet: View {
    let prompt: SignInPrompt
    let session: SessionModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession

    package init(prompt: SignInPrompt, session: SessionModel) {
        self.prompt = prompt
        self.session = session
    }

    package var body: some View {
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
                Button(action: signIn) {
                    HStack(spacing: Metrics.s) {
                        if session.isWorking {
                            ProgressView().tint(Palette.onInk)
                        }
                        Text(session.isWorking ? "Signing in…" : "🔑 Sign in")
                            .font(Typography.rowTitle)
                    }
                    .foregroundStyle(Palette.onInk)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Metrics.m + 2)
                    .background(Palette.ink, in: RoundedRectangle(cornerRadius: Metrics.cardRadius))
                }
                .buttonStyle(.plain)
                .disabled(session.isWorking)
                .accessibilityHint("Opens the sign-in page")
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

    private func signIn() {
        Task {
            await session.signIn { url, scheme in
                do {
                    return try await webAuthenticationSession.authenticate(
                        using: url,
                        callbackURLScheme: scheme,
                        preferredBrowserSession: .shared
                    )
                } catch let error as ASWebAuthenticationSessionError where error.code == .canceledLogin {
                    throw AuthError.cancelled
                }
            }
        }
    }
}
