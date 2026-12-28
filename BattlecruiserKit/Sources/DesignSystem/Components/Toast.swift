import SwiftUI

/// A subtle, understated confirmation pill that slides down from the top and
/// clears automatically after a few seconds — used to thank contributors and
/// show any XP earned without interrupting their flow.
public struct ToastMessage: Equatable, Sendable {
    public enum Tone: Sendable {
        case good
        case bad
    }

    public var text: String
    public var badge: String?
    public var tone: Tone

    public init(_ text: String, badge: String? = nil, tone: Tone = .good) {
        self.text = text
        self.badge = badge
        self.tone = tone
    }
}

extension View {
    /// Shows `message` as a subtle floating pill at the top while non-nil.
    public func toast(_ message: Binding<ToastMessage?>) -> some View {
        modifier(ToastModifier(message: message))
    }
}

private struct ToastModifier: ViewModifier {
    @Binding var message: ToastMessage?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if let message {
                HStack(spacing: Metrics.s) {
                    Image(systemName: message.tone == .good ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(message.tone == .good ? Palette.good : Palette.bad)

                    Text(message.text)
                        .font(Typography.secondary.weight(.medium))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)

                    if let badge = message.badge, !badge.isEmpty {
                        Text(badge)
                            .font(Typography.micro.weight(.semibold).monospacedDigit())
                            .foregroundStyle(Palette.beer)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(Palette.beerSoft, in: Capsule())
                            .fixedSize()
                    }
                }
                .padding(.horizontal, Metrics.m + 2)
                .padding(.vertical, Metrics.s + 2)
                .background(.regularMaterial, in: Capsule())
                .overlay(Capsule().stroke(Palette.surfaceSunken, lineWidth: 1))
                .elevation(.float)
                .padding(.horizontal, Metrics.l)
                .padding(.top, Metrics.m)
                .allowsHitTesting(false)
                .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                .task(id: message.text) {
                    UIAccessibility.post(notification: .announcement, argument: message.text)
                    try? await Task.sleep(for: .seconds(3.5))
                    if self.message?.text == message.text {
                        self.message = nil
                    }
                }
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: message)
    }
}
