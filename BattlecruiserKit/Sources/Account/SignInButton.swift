import AuthenticationServices
import SwiftUI
import AppEnvironment
import Auth
import DesignSystem

/// A primary full-width button that starts the WorkOS sign-in flow right from
/// wherever the visitor is (Lists, an inline prompt sheet, etc.).
public struct SignInButton: View {
    private let session: SessionModel
    @Environment(\.webAuthenticationSession) private var webAuthenticationSession

    public init(session: SessionModel) {
        self.session = session
    }

    public var body: some View {
        Button {
            Task { await session.signIn(using: webAuthenticationSession) }
        } label: {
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
    }
}

extension SessionModel {
    /// Runs the WorkOS sign-in flow using SwiftUI's `WebAuthenticationSession`.
    func signIn(using webAuthenticationSession: WebAuthenticationSession) async {
        await signIn { url, scheme in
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
