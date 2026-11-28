import Foundation

/// The server writes times past midnight on the night's own clock ("26:00" for
/// 2am), on purpose, so a night sorts in order. People read clock times, so the
/// screen shows "02:00". Any `HH:MM` in the text with an hour of 24 or more is
/// wrapped; everything else is left as sent. Asked for by the user on 2026-11-27.
public nonisolated enum ClockLabel {
    public static func wrapped(_ text: String) -> String {
        guard let regex = try? NSRegularExpression(pattern: #"\b(\d{2}):(\d{2})\b"#) else { return text }
        let ns = text as NSString
        var result = text
        for match in regex.matches(in: text, range: NSRange(location: 0, length: ns.length)).reversed() {
            guard let hour = Int(ns.substring(with: match.range(at: 1))), hour >= 24 else { continue }
            let minute = ns.substring(with: match.range(at: 2))
            let clock = String(format: "%02d:%@", hour % 24, minute)
            result = (result as NSString).replacingCharacters(in: match.range, with: clock)
        }
        return result
    }

    public static func wrapped(_ text: String?) -> String? {
        text.map { wrapped($0) }
    }
}
