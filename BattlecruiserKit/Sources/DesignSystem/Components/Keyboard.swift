import UIKit

/// Closing the keyboard from wherever the person tapped next, such as a pin
/// on the map or a result row, which aren't the text field's own view.
@MainActor
public enum Keyboard {
    public static func dismiss() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
