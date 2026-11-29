import Testing
@testable import PubDBModels

/// S24, live: the server calls `brand` the Operator, with its own kind.
struct OperatorFieldTests {
    @Test func theBrandFieldIsTheOperator() throws {
        let meta = try Fixture.decode(Meta.self, from: "meta-1129")
        let brand = try #require(meta.contributableFields.first { $0.key == "brand" })
        #expect(brand.label == "Operator")
        #expect(brand.kind == .operator)
        let previous = try #require(meta.contributableFields.first { $0.key == "previous_name" })
        #expect(previous.parts.first { $0.key == "owner" }?.label == "Operator")
    }
}
