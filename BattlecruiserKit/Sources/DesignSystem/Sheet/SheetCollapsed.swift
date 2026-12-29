import SwiftUI

public extension EnvironmentValues {
    /// Distance from the screen edge to just above the floating tab bar, including its gaps.
    @Entry var floatingBarClearance: CGFloat = 0

    /// Follows the sheet's displayed position, including each frame of a snap.
    /// Zero at half and above, one at peek.
    @Entry var collapseProgress: CGFloat = 0

    /// True while the bottom sheet rests at peek and no finger is moving it:
    /// only `SheetDetent.peekHeight` of the content shows. Content can then
    /// put what identifies it (a pub's name) into that strip.
    @Entry var sheetIsCollapsed: Bool = false
}
