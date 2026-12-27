import Observation
import UIKit

/// Which icon the app has, and changing it. iOS keeps the choice, so nothing
/// is stored here.
@Observable
final class AppIconModel {
    private(set) var current: AppIcon
    private(set) var failed = false
    private var isChanging = false
    @ObservationIgnored private let apply: (String?) async throws -> Void

    init(currentName: String?, apply: @escaping (String?) async throws -> Void) {
        current = AppIcon(alternateName: currentName)
        self.apply = apply
    }

    /// The phone's own icon.
    convenience init() {
        self.init(currentName: UIApplication.shared.alternateIconName) {
            try await UIApplication.shared.setAlternateIconName($0)
        }
    }

    /// Does nothing for the icon already in use: iOS would show its alert again.
    func choose(_ icon: AppIcon) async {
        guard icon != current, !isChanging else { return }
        isChanging = true
        defer { isChanging = false }
        failed = false
        do {
            try await apply(icon.alternateName)
            current = icon
        } catch {
            failed = true
        }
    }
}
