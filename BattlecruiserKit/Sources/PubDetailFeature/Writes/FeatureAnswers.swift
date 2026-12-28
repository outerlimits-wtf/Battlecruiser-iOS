import SwiftUI
import DesignSystem
import PubDBModels

/// Under "What's there", as the web: "n not here" (with "Actually yes") and
/// "n to answer" (Yes / No), each folded away until tapped. Signed out, tapping
/// an answer prompts sign-in.
struct FeatureAnswers: View {
    let features: [FeatureAnswer]
    let onAnswer: (String, String) -> Void

    @State private var showsNo = false
    @State private var showsUnknown = false

    var body: some View {
        let no = features.filter { $0.value == .no }
        let unknown = features.filter { $0.value == .unknown }
        if !unknown.isEmpty || !no.isEmpty {
            VStack(alignment: .leading, spacing: Metrics.m) {
                HStack(spacing: Metrics.s) {
                    if !unknown.isEmpty {
                        fold("\(unknown.count) to answer", isOpen: $showsUnknown, muted: false)
                    }
                    if !no.isEmpty {
                        fold("\(no.count) not here", isOpen: $showsNo, muted: true)
                    }
                }
                if showsUnknown && !unknown.isEmpty {
                    VStack(alignment: .leading, spacing: Metrics.s) {
                        Text("Nobody has said either way. Go on, it's one tap.")
                            .font(Typography.secondary)
                            .foregroundStyle(Palette.inkMuted)
                        ForEach(unknown) { feature in
                            row("\(feature.label)?", feature) {
                                Button("Yes") { onAnswer(feature.key, "yes") }.buttonStyle(ChipStyle())
                                Button("No") { onAnswer(feature.key, "no") }.buttonStyle(ChipStyle())
                            }
                        }
                    }
                }
                if showsNo && !no.isEmpty {
                    VStack(alignment: .leading, spacing: Metrics.s) {
                        ForEach(no) { feature in
                            row("No \(feature.label.lowercased())", feature) {
                                Button("Actually yes") { onAnswer(feature.key, "yes") }.buttonStyle(ChipStyle())
                            }
                        }
                    }
                }
            }
        }
    }

    private func fold(_ title: String, isOpen: Binding<Bool>, muted: Bool) -> some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut(duration: 0.16)) {
                isOpen.wrappedValue.toggle()
            }
        } label: {
            Text("\(title) \(isOpen.wrappedValue ? "▴" : "▾")")
                .font(Typography.pill)
                .foregroundStyle(muted ? Palette.inkFaint : Palette.ink)
                .padding(.horizontal, Metrics.m)
                .padding(.vertical, 7)
                .background(Palette.surfaceSunken.opacity(muted ? 0.65 : 1), in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func row(_ title: String, _ feature: FeatureAnswer, @ViewBuilder actions: () -> some View) -> some View {
        HStack(spacing: Metrics.s) {
            SymbolGlyph(feature.symbol, size: 15)
            Text(title).font(Typography.body).foregroundStyle(Palette.ink)
            Spacer()
            actions()
        }
    }
}
