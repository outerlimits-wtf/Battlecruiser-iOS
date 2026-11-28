import Testing
@testable import PubDetailFeature

struct ScoreWordTests {
    @Test func everyScoreOnTheScaleHasAWord() {
        #expect((1...10).allSatisfy { ScoreWord.word(for: $0) != nil })
        #expect(ScoreWord.word(for: 5) == "Meh")
        #expect(ScoreWord.word(for: 10) == "Le epic")
    }

    @Test func scoresOffTheScaleHaveNone() {
        #expect(ScoreWord.word(for: 0) == nil)
        #expect(ScoreWord.word(for: 11) == nil)
    }
}
