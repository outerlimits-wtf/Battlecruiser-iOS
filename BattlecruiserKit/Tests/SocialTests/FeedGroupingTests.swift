import Foundation
import Testing
import PubDBModels
@testable import Social

/// Consecutive fact edits by the same person on the same pub collapse into one
/// compact row, while reviews and Guinness price reports stay prominent.
struct FeedGroupingTests {
    @Test func consecutiveEditsOnSamePubCollapse() throws {
        let entries = try [
            entry(id: 1, kind: "review", pubID: "p1", actor: "@abby", rating: 8, body: "Great garden"),
            entry(id: 2, kind: "contribution", pubID: "p2", actor: "@otter", field: "Guinness price", value: "£6.50"),
            entry(id: 3, kind: "contribution", pubID: "p3", actor: "@goatloaf", field: "Pinball", value: "Pinball: no"),
            entry(id: 4, kind: "contribution", pubID: "p3", actor: "@goatloaf", field: "Kitchen", value: "Kitchen: yes"),
            entry(id: 5, kind: "contribution", pubID: "p3", actor: "@goatloaf", field: "Garden", value: "Garden: yes"),
            entry(id: 6, kind: "contribution", pubID: "p4", actor: "@goatloaf", field: "Garden", value: "Garden: yes"),
        ]

        let grouped = FeedItem.group(entries)

        #expect(grouped.count == 4)
        if case .review(let r) = grouped[0] { #expect(r.entryID == 1) } else { Issue.record("Expected review") }
        if case .guinness(let g) = grouped[1] { #expect(g.entryID == 2) } else { Issue.record("Expected guinness") }
        if case .details(let d) = grouped[2] { #expect(d.map(\.entryID) == [3, 4, 5]) } else { Issue.record("Expected 3 grouped details") }
        if case .details(let single) = grouped[3] { #expect(single.map(\.entryID) == [6]) } else { Issue.record("Expected 1 detail") }
    }

    private func entry(
        id: Int,
        kind: String,
        pubID: String,
        actor: String,
        field: String? = nil,
        value: String? = nil,
        rating: Int? = nil,
        body: String? = nil
    ) throws -> FeedEntry {
        var obj: [String: Any] = [
            "kind": kind,
            "id": id,
            "pub": [
                "id": pubID,
                "name": "Pub \(pubID)",
                "amenityLabel": "Pub",
                "symbol": ["key": "pub", "type": "emoji", "emoji": "🍺"],
            ],
            "agoLabel": "1h",
            "attribution": ["kind": "user", "label": actor, "username": String(actor.dropFirst())],
        ]
        if let field { obj["fieldLabel"] = field }
        if let value { obj["displayValue"] = value }
        if let rating { obj["rating"] = rating }
        if let body { obj["body"] = body }
        let data = try JSONSerialization.data(withJSONObject: obj)
        return try JSONDecoder().decode(FeedEntry.self, from: data)
    }
}
