import Foundation
import PubDBClient
import PubDBModels

/// Sends one fact and reports back in the web's words: the server's message
/// for a refusal (a repeat is `409 duplicate_value`), nothing for a cancel.
struct FactWriter {
    let context: PanelContext
    let pubID: String
    let onChanged: (WriteResult) -> Void
    let onError: (String) -> Void

    /// `observedOn` dates it (S23): "2026-11-27"; nil for now.
    func send(_ field: String, _ value: String, observedOn: String? = nil) {
        Task { await submit(field, value, observedOn: observedOn) }
    }

    /// As `send`, saying whether it went, so a form knows to clear itself.
    @discardableResult
    func submit(_ field: String, _ value: String, observedOn: String? = nil) async -> Bool {
        await report {
            try await context.writer.addFact(to: pubID, field: field, value: value, observedOn: observedOn, near: context.location)
        }
    }

    /// Takes back one of your contributions.
    @discardableResult
    func remove(_ contributionID: Int) async -> Bool {
        await report { try await context.writer.deleteFact(contributionID, from: pubID) }
    }

    private func report(_ write: () async throws -> WriteResult) async -> Bool {
        do {
            onChanged(try await write())
            return true
        } catch {
            if let message = PubDBError.wrapping(error)?.userMessage { onError(message) }
            return false
        }
    }
}
