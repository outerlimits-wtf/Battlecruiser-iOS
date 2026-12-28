import Foundation
import PubDBModels

/// One visual item in the Activity feed: a review, a Guinness price report, or
/// one or more consecutive pub-detail edits by the same person on the same pub.
enum FeedItem: Identifiable, Hashable {
    case review(FeedEntry)
    case guinness(FeedEntry)
    case details([FeedEntry])

    var id: String {
        switch self {
        case .review(let entry), .guinness(let entry):
            entry.id
        case .details(let entries):
            "details/\(entries.first?.id ?? "")"
        }
    }

    static func isGuinnessPrice(_ entry: FeedEntry) -> Bool {
        !entry.isReview && (entry.fieldLabel?.localizedCaseInsensitiveContains("guinness") == true)
    }

    /// Collapses consecutive non-review, non-Guinness edits by the same author
    /// on the same pub into a single compact expandable row.
    static func group(_ entries: [FeedEntry]) -> [FeedItem] {
        var result: [FeedItem] = []
        var pendingDetails: [FeedEntry] = []

        func flushPending() {
            guard !pendingDetails.isEmpty else { return }
            result.append(.details(pendingDetails))
            pendingDetails = []
        }

        for entry in entries {
            if entry.isReview {
                flushPending()
                result.append(.review(entry))
            } else if isGuinnessPrice(entry) {
                flushPending()
                result.append(.guinness(entry))
            } else if let last = pendingDetails.last,
                      last.pub.id == entry.pub.id,
                      last.attribution.label == entry.attribution.label {
                pendingDetails.append(entry)
            } else {
                flushPending()
                pendingDetails = [entry]
            }
        }
        flushPending()
        return result
    }
}
