import Foundation
import Testing
import PubDBClient
import PubDBModels
@testable import PubsFeature

/// The list loads page after page as it is scrolled (B10, S34).
@MainActor
struct PubsModelPagingTests {
    private let balham = BoundingBox(west: -0.165, south: 51.42, east: -0.125, north: 51.45)

    private func ids(_ range: Range<Int>) -> [String] { range.map { "p\($0)" } }

    private func makeModel(_ source: FakePubSource) -> PubsModel {
        let model = PubsModel(source: source, debounce: .zero, sleep: { _ in }, now: { Date(timeIntervalSince1970: 0) })
        model.pageSize = 3
        return model
    }

    @Test func scrollingLoadsTheNextPagesUntilTheEnd() async {
        let source = FakePubSource()
        source.scriptPages { offset in
            PubFixtures.page(self.ids(offset..<min(offset + 3, 7)), matched: 7, offset: offset)
        }
        let model = makeModel(source)
        model.areaChanged(to: balham)
        await model.loadTask?.value
        #expect(model.pubs.count == 3)
        #expect(model.hasMore)

        model.loadMore()
        model.loadMore() // a second call while one runs does nothing
        await model.moreTask?.value
        model.loadMore()
        await model.moreTask?.value

        #expect(model.pubs.map(\.id) == ids(0..<7))
        #expect(!model.hasMore && !model.isCut)
        #expect(source.requests.map(\.offset) == [0, 3, 6])
        #expect(source.requests.allSatisfy { $0.area == balham })
    }

    @Test func aServerThatIgnoresOffsetStopsThePagingCut() async {
        let source = FakePubSource()
        source.scriptPages { _ in PubFixtures.page(self.ids(0..<3), matched: 7, offset: 0) }
        let model = makeModel(source)
        model.areaChanged(to: balham)
        await model.loadTask?.value

        model.loadMore()
        await model.moreTask?.value

        #expect(model.pubs.count == 3)
        #expect(!model.hasMore)
        #expect(model.isCut)
    }

    @Test func aServerThatSaysItIgnoredOffsetAddsNothing() async {
        let source = FakePubSource()
        // An old server's "next page": the first again, reshuffled at the edge.
        let reshuffled = PubFixtures.page(ids(1..<4), matched: 7, offset: 3, ignoringOffset: true)
        source.scriptPages { offset in
            offset == 0 ? PubFixtures.page(self.ids(0..<3), matched: 7, offset: 0) : reshuffled
        }
        let model = makeModel(source)
        model.areaChanged(to: balham)
        await model.loadTask?.value

        model.loadMore()
        await model.moreTask?.value

        #expect(model.pubs.count == 3)
        #expect(model.isCut)
    }

    @Test func aRefreshKeepsAsManyAsWereLoaded() async {
        let source = FakePubSource()
        source.scriptPages { offset in
            PubFixtures.page(self.ids(offset..<min(offset + 3, 7)), matched: 7, offset: offset)
        }
        let model = makeModel(source)
        model.areaChanged(to: balham)
        await model.loadTask?.value
        model.loadMore()
        await model.moreTask?.value

        model.refresh()
        await model.loadTask?.value

        #expect(source.requests.last?.offset == 0)
        #expect(source.requests.last?.limit == 6)
    }
}
