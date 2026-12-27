import Testing
@testable import Me

/// I2: the app icon picker.
@MainActor
struct AppIconTests {
    private struct Refused: Error {}

    @Test func everyIconHasArtwork() {
        for icon in AppIcon.allCases {
            #expect(icon.preview.size.width > 0, "\(icon)")
        }
    }

    @Test func onlyBowOnIsTheDefault() {
        #expect(AppIcon.allCases.filter { $0.alternateName == nil } == [.bowOn])
        #expect(Set(AppIcon.allCases.map(\.alternateName)).count == AppIcon.allCases.count)
    }

    @Test func theNameiOSKeepsFindsTheIcon() {
        for icon in AppIcon.allCases {
            #expect(AppIcon(alternateName: icon.alternateName) == icon)
        }
        #expect(AppIcon(alternateName: "AppIcon-Dropped") == .bowOn)
    }

    @Test func choosingAnIconAppliesIt() async {
        var applied: [String?] = []
        let model = AppIconModel(currentName: nil) { applied.append($0) }
        await model.choose(.broadside)
        await model.choose(.bowOn)
        #expect(applied == ["AppIcon-Broadside", nil])
        #expect(model.current == .bowOn)
    }

    @Test func choosingTheCurrentIconDoesNothing() async {
        var calls = 0
        let model = AppIconModel(currentName: "AppIcon-Sketch") { _ in calls += 1 }
        await model.choose(.sketch)
        #expect(calls == 0)
        #expect(model.current == .sketch)
    }

    @Test func aRefusalKeepsTheOldIconAndSaysSo() async {
        let model = AppIconModel(currentName: nil) { _ in throw Refused() }
        await model.choose(.sketch)
        #expect(model.current == .bowOn)
        #expect(model.failed)
    }
}
