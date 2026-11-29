import Foundation
import Testing
import PubDBClient
import PubDBModels
@testable import PubsMap

@MainActor
struct PinsModelTests {
    private static let pin = Pin(
        id: "node/1", latitude: 51.5, longitude: -0.1, name: "The Test", area: nil,
        amenity: "pub", state: "open", rank: 5, emoji: "🍺", label: "Open till 23:00"
    )

    @Test func aNewBodyReplacesThePins() async {
        let source = FakePinsSource([.changed(PinCollection(pins: [Self.pin]))])
        let model = PinsModel(source: source)

        model.refresh()
        await model.loadTask?.value

        #expect(model.pins == [Self.pin])
        #expect(model.confirmedAt != nil)
    }

    @Test func a304KeepsTheSamePins() async {
        let source = FakePinsSource([.changed(PinCollection(pins: [Self.pin])), .unchanged])
        let model = PinsModel(source: source)

        model.refresh()
        await model.loadTask?.value
        model.refresh()
        await model.loadTask?.value

        #expect(model.pins == [Self.pin])
        #expect(source.calls == 2)
    }

    @Test func aFailureKeepsThePinsAndRecordsTheError() async {
        let source = FakePinsSource([.changed(PinCollection(pins: [Self.pin]))], thenFail: URLError(.notConnectedToInternet))
        let model = PinsModel(source: source)

        model.refresh()
        await model.loadTask?.value
        model.refresh()
        await model.loadTask?.value

        #expect(model.pins == [Self.pin])
        #expect(model.lastError?.isOffline == true)
        #expect(!model.isLoading)
    }

    @Test func sameFiltersDoNotRefetch() async {
        let source = FakePinsSource([])
        let model = PinsModel(source: source)

        model.queryChanged(PubQuery())
        await model.loadTask?.value

        #expect(source.calls == 0)
    }

    @Test func changingSortAloneDoesNotRefetchPins() async {
        let source = FakePinsSource([])
        let model = PinsModel(source: source)
        var sorted = PubQuery()
        sorted.sort = "price_asc"

        model.queryChanged(sorted)
        await model.loadTask?.value

        #expect(source.calls == 0)
    }

    @Test func newFiltersFetchWithThem() async {
        let source = FakePinsSource([.changed(PinCollection(pins: []))])
        let model = PinsModel(source: source)
        var bars = PubQuery()
        bars.amenity = "bar"

        model.queryChanged(bars)
        await model.loadTask?.value

        #expect(source.amenities == ["bar"])
    }

    /// Clearing a search goes back to a URL whose ETag is still known; the
    /// map holds the search's pins, so it must not accept a 304 for it.
    @Test func goingBackToAnEarlierQueryAsksInFull() async {
        let all = PinCollection(pins: [Self.pin])
        let searched = PinCollection(pins: [])
        let source = FakePinsSource([.changed(all), .changed(searched), .changed(all), .unchanged])
        let model = PinsModel(source: source)

        model.refresh()
        await model.loadTask?.value
        var search = PubQuery()
        search.search = "taproom"
        model.queryChanged(search)
        await model.loadTask?.value
        model.queryChanged(PubQuery())
        await model.loadTask?.value
        model.refresh()
        await model.loadTask?.value

        #expect(source.ifChanged == [false, false, false, true])
        #expect(model.pins == [Self.pin])
    }
}

private final class FakePinsSource: PinsSource, @unchecked Sendable {
    private let lock = NSLock()
    private var answers: [Conditional<PinCollection>]
    private let failure: (any Error)?
    private var recorded: [String] = []
    private var conditional: [Bool] = []

    init(_ answers: [Conditional<PinCollection>], thenFail failure: (any Error)? = nil) {
        self.answers = answers
        self.failure = failure
    }

    var calls: Int { lock.withLock { recorded.count } }
    var amenities: [String] { lock.withLock { recorded } }
    var ifChanged: [Bool] { lock.withLock { conditional } }

    func fetchPins(matching query: PubQuery, ifChanged: Bool) async throws -> Conditional<PinCollection> {
        let next: Conditional<PinCollection>? = lock.withLock {
            recorded.append(query.amenity ?? "both")
            conditional.append(ifChanged)
            return answers.isEmpty ? nil : answers.removeFirst()
        }
        if let next { return next }
        throw failure ?? CancellationError()
    }
}
