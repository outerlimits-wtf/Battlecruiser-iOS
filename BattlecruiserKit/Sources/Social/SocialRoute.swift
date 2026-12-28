import PubDBModels

/// A page the Social tab pushes. Every push in the tab's stack is a value
/// (this, or `ProfileLink`): a `NavigationLink(destination:)` beside value
/// links made SwiftUI push the page again over a profile opened from it.
enum SocialRoute: Hashable {
    case notifications
    case boards
    case leaderboard
    case coverageLeaderboard(String?)
    case board(BoardInfo)
}
