import Foundation

/// `meta.filters`: the choices the rating and Guinness filter chips offer (S8).
public struct FilterChoices: Decodable, Hashable, Sendable {
    /// For `minRating`: `value` 6, `label` "6+".
    public let ratingSteps: [RatingStep]
    /// For `maxGuinnessPrice`: `pence` 500, `label` "£5.00".
    public let guinnessSteps: [GuinnessStep]

    public init(ratingSteps: [RatingStep], guinnessSteps: [GuinnessStep]) {
        self.ratingSteps = ratingSteps
        self.guinnessSteps = guinnessSteps
    }

    public struct RatingStep: Decodable, Hashable, Sendable {
        public let value: Int
        public let label: String

        public init(value: Int, label: String) {
            self.value = value
            self.label = label
        }
    }

    public struct GuinnessStep: Decodable, Hashable, Sendable {
        public let pence: Int
        public let label: String

        public init(pence: Int, label: String) {
            self.pence = pence
            self.label = label
        }
    }
}
