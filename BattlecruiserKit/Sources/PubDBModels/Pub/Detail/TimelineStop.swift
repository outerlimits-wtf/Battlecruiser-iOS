import Foundation

/// One name on the pub's line, newest first, starting on the current one.
public struct TimelineStop: Decodable, Hashable, Sendable {
    public let name: String
    public let fromLabel: String?
    public let untilLabel: String?
    /// The span ready to draw (S7): "1988–1997", "since 1997", "until 1988",
    /// "from 1988"; nil when neither end is known or from an older server.
    public let spanLabel: String?
    public let owner: String?
    public let isCurrent: Bool
    public let attribution: Attribution?
    /// The `previous_name` contribution a drinker's stop came from (S6); nil
    /// for the current name and for stops read off OSM.
    public let contributionId: Int?
    /// Whether the signed-in person may delete that contribution (S6).
    public let canRemove: Bool?
    /// For a stop read off OSM, which can't be deleted: the value to send as a
    /// `previous_name_removed` contribution to hide it (S6).
    public let hideValue: String?

    /// How a stop comes off the line, if it can: the server says which, so
    /// stops are never matched to contributions on the device.
    public enum Removal: Hashable, Sendable {
        /// `DELETE …/contributions/{id}`: a drinker's stop you may take back.
        case delete(contributionID: Int)
        /// Post `value` as `previous_name_removed`: an OSM stop, hidden.
        case hide(value: String)
    }

    public var removal: Removal? {
        guard !isCurrent else { return nil }
        if let contributionId, canRemove == true { return .delete(contributionID: contributionId) }
        if let hideValue, !hideValue.isEmpty { return .hide(value: hideValue) }
        return nil
    }
}
