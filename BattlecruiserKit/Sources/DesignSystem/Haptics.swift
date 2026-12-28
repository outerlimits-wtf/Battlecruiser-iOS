import UIKit

/// Tactile feedback across Battlecruiser, tuned by action weight:
/// - `tap`: light crisp click (tabs, pills, folds)
/// - `select`: subtle detent tick (segmented controls, filter choices, Yes/No)
/// - `medium`: solid thud (Save, Been here, Like, Follow, Show pubs)
/// - `success`: celebratory double-tap (review posted, price saved, photo uploaded)
/// - `warning`: destructive nudge (delete review/photo)
@MainActor
public enum Haptics {
    private static let light = UIImpactFeedbackGenerator(style: .light)
    private static let mediumGen = UIImpactFeedbackGenerator(style: .medium)
    private static let selection = UISelectionFeedbackGenerator()
    private static let notification = UINotificationFeedbackGenerator()

    public static func tap() {
        light.impactOccurred(intensity: 0.7)
    }

    public static func select() {
        selection.selectionChanged()
    }

    public static func medium() {
        mediumGen.impactOccurred(intensity: 0.85)
    }

    public static func success() {
        notification.notificationOccurred(.success)
    }

    public static func warning() {
        notification.notificationOccurred(.warning)
    }
}
