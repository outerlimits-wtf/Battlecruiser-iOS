import SwiftUI
import UIKit

/// The sheet's drag below full (B6): a pan that only starts when the finger
/// moves more up or down than sideways. A sideways swipe is left to what's
/// under it, so the pub's photo strip pages at half; a vertical one moves the
/// sheet and, once it starts, cancels the touch for the buttons under the
/// finger, so a swipe never opens a row (the fix a high-priority SwiftUI drag
/// gave, which also took every sideways swipe).
///
/// Translations are in the window, not the sheet: the sheet moves under the
/// finger, so in its own space the translation would shift with every move.
struct VerticalPan: UIGestureRecognizerRepresentable {
    /// Off at full, where the content scrolls and the pull takes over.
    var isEnabled: Bool
    var onChanged: (CGFloat) -> Void
    /// The vertical velocity in points a second; nil when the system took the
    /// touch away (settle where it is).
    var onEnded: (CGFloat?) -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator {
        Coordinator()
    }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.delegate = context.coordinator
        pan.maximumNumberOfTouches = 1
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        pan.isEnabled = isEnabled
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        switch pan.state {
        case .began, .changed:
            onChanged(pan.translation(in: nil).y)
        case .ended:
            onEnded(pan.velocity(in: nil).y)
        case .cancelled, .failed:
            onEnded(nil)
        default:
            break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            return Self.isVertical(pan.velocity(in: nil), translation: pan.translation(in: nil))
        }

        /// More up or down than sideways, by velocity, or by distance when
        /// the finger has all but stopped.
        static func isVertical(_ velocity: CGPoint, translation: CGPoint) -> Bool {
            if abs(velocity.x) + abs(velocity.y) > 1 {
                return abs(velocity.y) > abs(velocity.x)
            }
            return abs(translation.y) >= abs(translation.x)
        }
    }
}
