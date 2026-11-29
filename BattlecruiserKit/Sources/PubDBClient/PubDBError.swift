import Foundation
import PubDBModels

/// Everything that can go wrong talking to PubDB. Cancellation is not one of
/// these: a cancelled request throws `CancellationError`, which callers ignore.
public enum PubDBError: Error, Equatable, Sendable {
    /// No usable connection: offline, timed out, DNS, TLS.
    case transport(URLError)
    /// The server answered with its structured error body.
    case server(status: Int, APIErrorDetail)
    /// `429 rate_limited`: too many requests. Wait `retryAfter` seconds when
    /// the server says how long (it usually does).
    case rateLimited(retryAfter: TimeInterval?, APIErrorDetail?)
    /// A non-2xx status without a readable error body.
    case http(status: Int)
    /// A response that is not JSON. Unknown paths come back as the web app's
    /// HTML with a 200, so a wrong URL looks like this rather than a 404.
    case unexpectedContent(status: Int, contentType: String?)
    /// JSON the models could not decode. Carries the decoder's description.
    case decoding(String)

    /// True when the device has no usable connection, so the UI can say "offline"
    /// and keep showing what it already has.
    public var isOffline: Bool {
        guard case .transport(let error) = self else { return false }
        switch error.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
             .internationalRoamingOff, .timedOut, .cannotFindHost, .cannotConnectToHost,
             .dnsLookupFailed:
            return true
        default:
            return false
        }
    }

    /// A short line to show the user. The server's own message is written for
    /// people (docs/backend/03-api-reference.md), so it is used when there is one.
    public var userMessage: String {
        switch self {
        case .server(_, let detail):
            detail.message
        case .rateLimited(let retryAfter, let detail):
            // The server's own line already says "give it a minute"; add the
            // wait only when it is longer (the photo limit's is hours).
            if let message = detail?.message {
                (retryAfter ?? 0) > 60 ? message + " " + Self.waitLine(retryAfter) : message
            } else {
                "That's a lot of requests. " + Self.waitLine(retryAfter)
            }
        case .transport where isOffline:
            "You're offline. Showing what was loaded last."
        case .transport, .http, .unexpectedContent, .decoding:
            "Couldn't reach PubDB just now. Try again in a moment."
        }
    }

    /// When to try again, from `Retry-After` (the photo limit's is hours).
    static func waitLine(_ seconds: TimeInterval?) -> String {
        guard let seconds, seconds > 60 else { return "Give it a minute." }
        let minutes = Int((seconds / 60).rounded(.up))
        if minutes < 90 { return "Try again in \(minutes) minutes." }
        let hours = Int((seconds / 3600).rounded(.up))
        return "Try again in \(hours) hours."
    }
}
