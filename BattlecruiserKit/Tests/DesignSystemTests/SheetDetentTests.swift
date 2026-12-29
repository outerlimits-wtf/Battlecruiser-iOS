import CoreGraphics
import Testing
@testable import DesignSystem

/// The same rules as the web's `lib/sheet.test.ts`.
@MainActor
struct SheetDetentTests {
    private let height: CGFloat = 700

    @Test func offsetsGrowFromFullToPeek() {
        #expect(SheetDetent.full.offset(in: height) == 0)
        #expect(SheetDetent.half.offset(in: height) == 322)
        #expect(SheetDetent.peek.offset(in: height) == height - SheetDetent.peekHeight)
    }

    @Test func peekShowsMoreWhenTheSheetRunsUnderTheTabBar() {
        let peek = SheetDetent.peekHeight + 83
        let lowest = height - peek
        #expect(SheetDetent.peek.offset(in: height, peek: peek) == lowest)
        #expect(SheetDetent.half.offset(in: height, peek: peek) == 322)
        #expect(SheetDetent.snap(offset: lowest, velocity: 900, height: height, peek: peek) == .peek)
        #expect(SheetDetent.snap(offset: lowest - 20, velocity: 0, height: height, peek: peek) == .peek)
    }

    @Test func aGentleReleaseSettlesOnTheNearest() {
        #expect(SheetDetent.snap(offset: 40, velocity: 0, height: height) == .full)
        #expect(SheetDetent.snap(offset: 300, velocity: 0, height: height) == .half)
        #expect(SheetDetent.snap(offset: 600, velocity: 0, height: height) == .peek)
    }

    @Test(arguments: [CGFloat(700), 285])
    func collapseFollowsTheDisplayedOffsetInEitherDirection(height: CGFloat) {
        let peek = SheetDetent.peekHeight + 74
        let half = SheetDetent.half.offset(in: height, peek: peek)
        let end = SheetDetent.peek.offset(in: height, peek: peek)
        #expect(0 < half && half < end)
        #expect(SheetDetent.collapseProgress(at: 0, height: height, peek: peek) == 0)
        #expect(SheetDetent.collapseProgress(at: half, height: height, peek: peek) == 0)
        #expect(SheetDetent.collapseProgress(at: (half + end) / 2, height: height, peek: peek) == 0.5)
        #expect(SheetDetent.collapseProgress(at: end, height: height, peek: peek) == 1)
        #expect(SheetDetent.collapseProgress(at: end + 20, height: height, peek: peek) == 1)
    }

    @Test func collapseIsDefinedBeforeTheFirstLayout() {
        #expect(SheetDetent.collapseProgress(at: 0, height: 0, peek: 170) == 0)
    }

    @Test func aFlickGoesOneStepTheWayItWasGoingEvenIfItBarelyMoved() {
        #expect(SheetDetent.snap(offset: 330, velocity: 900, height: height) == .peek)
        #expect(SheetDetent.snap(offset: 315, velocity: -900, height: height) == .full)
        #expect(SheetDetent.snap(offset: 0, velocity: 900, height: height) == .half)
    }

    @Test func flickingPastTheEndsStaysAtTheEnds() {
        #expect(SheetDetent.snap(offset: height - SheetDetent.peekHeight, velocity: 900, height: height) == .peek)
        #expect(SheetDetent.snap(offset: 0, velocity: -900, height: height) == .full)
    }

    @Test func tappingTheGrabberCyclesUpThenDown() {
        #expect(SheetDetent.peek.next == .half)
        #expect(SheetDetent.half.next == .full)
        #expect(SheetDetent.full.next == .peek)
    }
}
