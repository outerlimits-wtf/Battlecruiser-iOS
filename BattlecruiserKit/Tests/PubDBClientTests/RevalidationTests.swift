import Foundation
import Testing
import ResponseCache
@testable import PubDBClient

/// `/pubs/{id}` and `/meta` ask "has it changed?" against the copy saved on
/// disk, per request and per account (S9).
final class RevalidationTests {
    private struct Body: Decodable, Equatable, Sendable { let n: Int }

    private final class Tokens: TokenProvider, @unchecked Sendable {
        var token: String?
        init(_ token: String?) { self.token = token }
        func accessToken() async -> String? { token }
        func refreshedAccessToken() async -> String? { nil }
    }

    private let directory = FileManager.default.temporaryDirectory
        .appending(path: "RevalidationTests-\(UUID().uuidString)", directoryHint: .isDirectory)
    private lazy var cache = ResponseCache(directory: directory)
    private let json = ["Content-Type": "application/json"]
    private let endpoint = Endpoint(path: ["pubs", "node/1"], cacheKey: "pub-node/1", revalidates: true)

    deinit { try? FileManager.default.removeItem(at: directory) }

    private func client(_ transport: ScriptedTransport, tokens: Tokens? = nil) -> PubDBClient {
        PubDBClient(baseURL: URL(string: "https://pubdb.test/api/v1")!, transport: transport, now: { .now }, cache: cache, tokens: tokens)
    }

    @Test func a304AnswersWithTheSavedCopy() async throws {
        let transport = ScriptedTransport([
            .init(status: 200, body: #"{ "n": 1 }"#, headers: json.merging(["ETag": #"W/"a""#]) { $1 }),
            .init(status: 304),
        ])
        let client = client(transport)

        let first: Body = try await client.send(endpoint)
        let second: Body = try await client.send(endpoint)

        #expect(first == Body(n: 1) && second == Body(n: 1))
        #expect(transport.requests[0].value(forHTTPHeaderField: "If-None-Match") == nil)
        #expect(transport.requests[1].value(forHTTPHeaderField: "If-None-Match") == #"W/"a""#)
    }

    @Test func anotherAccountAsksInFull() async throws {
        let transport = ScriptedTransport([
            .init(status: 200, body: #"{ "n": 1 }"#, headers: json.merging(["ETag": #"W/"a""#]) { $1 }),
            .init(status: 200, body: #"{ "n": 2 }"#, headers: json.merging(["ETag": #"W/"b""#]) { $1 }),
        ])
        let tokens = Tokens("alice")
        let client = client(transport, tokens: tokens)

        let _: Body = try await client.send(endpoint)
        tokens.token = nil
        let second: Body = try await client.send(endpoint)

        #expect(transport.requests[1].value(forHTTPHeaderField: "If-None-Match") == nil)
        #expect(second == Body(n: 2))
    }

    @Test func anEndpointThatDoesntRevalidateNeverAsks() async throws {
        let transport = ScriptedTransport([
            .init(status: 200, body: #"{ "n": 1 }"#, headers: json.merging(["ETag": #"W/"a""#]) { $1 }),
            .init(status: 200, body: #"{ "n": 1 }"#, headers: json),
        ])
        let client = client(transport)
        let plain = Endpoint(path: ["pubs"], cacheKey: "list")

        let _: Body = try await client.send(plain)
        let _: Body = try await client.send(plain)

        #expect(transport.requests[1].value(forHTTPHeaderField: "If-None-Match") == nil)
    }
}
