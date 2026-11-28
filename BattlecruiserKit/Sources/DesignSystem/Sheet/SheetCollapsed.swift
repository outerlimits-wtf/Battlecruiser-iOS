import SwiftUI

public extension EnvironmentValues {
    /// True while the bottom sheet rests at peek and no finger is moving it:
    /// only `SheetDetent.peekHeight` of the content shows. Content can then
    /// put what identifies it (a pub's name) into that strip.
    @Entry var sheetIsCollapsed: Bool = false
}
