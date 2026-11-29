import Foundation

/// Contributions, reviews and reports.
extension Endpoint {
    private struct ContributionBody: Encodable, Sendable {
        let field: String
        let value: String
        /// "2026-11-27", the day it was seen (S23); left out when nil.
        let observedOn: String?
    }

    private struct ReviewBody: Encodable, Sendable {
        let rating: Int
        let body: String?
    }

    /// Both keys always go, `body` as `null` to clear the words: a missing key
    /// would leave them as they were.
    private struct ReviewChangeBody: Encodable, Sendable {
        let rating: Int
        let body: String?

        func encode(to encoder: any Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(rating, forKey: .rating)
            try container.encode(body, forKey: .body)
        }

        private enum CodingKeys: String, CodingKey { case rating, body }
    }

    private struct ReportBody: Encodable, Sendable {
        let type: String
        let id: String
        let reason: String
        let note: String?
    }

    /// Sends `at` and the location like `GET /pubs/{id}`, because the `201`
    /// carries the updated pub as that GET would draw it (S12).
    /// `observedOn` dates a `datable` field's report (S23): "2026-11-27".
    static func contribute(to pubID: String, field: String, value: String, observedOn: String? = nil, near location: Coordinate? = nil) -> Endpoint {
        Endpoint(method: .post, path: ["pubs", pubID, "contributions"], query: QueryItems.location(location),
                 body: .json(ContributionBody(field: field, value: value, observedOn: observedOn)))
    }

    static func removeContribution(_ id: Int, from pubID: String) -> Endpoint {
        Endpoint(method: .delete, path: ["pubs", pubID, "contributions", String(id)], sendsClock: false)
    }

    /// `at` and the location, as for a contribution.
    static func review(_ pubID: String, rating: Int, body: String?, near location: Coordinate? = nil) -> Endpoint {
        Endpoint(method: .post, path: ["pubs", pubID, "reviews"], query: QueryItems.location(location),
                 body: .json(ReviewBody(rating: rating, body: body)))
    }

    /// S28: your own review, reworded or rescored. `at` and the location, as
    /// for a new one, because the `200` carries the pub too.
    static func editReview(_ id: Int, on pubID: String, rating: Int, body: String?, near location: Coordinate? = nil) -> Endpoint {
        Endpoint(method: .patch, path: ["pubs", pubID, "reviews", String(id)], query: QueryItems.location(location),
                 body: .json(ReviewChangeBody(rating: rating, body: body)))
    }

    static func removeReview(_ id: Int, from pubID: String) -> Endpoint {
        Endpoint(method: .delete, path: ["pubs", pubID, "reviews", String(id)], sendsClock: false)
    }

    static func report(type: String, id: String, reason: String, note: String?) -> Endpoint {
        Endpoint(method: .post, path: ["reports"],
                 body: .json(ReportBody(type: type, id: id, reason: reason, note: note)), sendsClock: false)
    }
}

extension Endpoint {
    static func uploadPhoto(to pubID: String, image: MultipartForm.File, kind: String, caption: String?) -> Endpoint {
        var form = MultipartForm()
        form.add("photo", file: image)
        form.add("kind", value: kind)
        if let caption, !caption.isEmpty { form.add("caption", value: caption) }
        return Endpoint(method: .post, path: ["pubs", pubID, "photos"], body: .multipart(form), sendsClock: false)
    }
}

extension Endpoint {
    static func like(_ reviewID: Int, on pubID: String, _ on: Bool) -> Endpoint {
        Endpoint(method: on ? .put : .delete, path: ["pubs", pubID, "reviews", String(reviewID), "like"], sendsClock: false)
    }
}
