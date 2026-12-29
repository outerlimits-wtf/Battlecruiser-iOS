import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

enum InlineFilterEditor: Equatable {
    case time
    case guinness
    case rating
}

/// Compact single-line strip of active filter pills inside the results sheet,
/// with tap-to-edit in place for time, Guinness price, and minimum rating.
struct ActiveFiltersBar: View {
    @Binding var query: PubQuery
    @Binding var editor: InlineFilterEditor?
    let meta: Meta?
    let onOpenAllFilters: () -> Void

    private static let dayShort = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private static let lateTimes: [(label: String, value: String)] = [
        ("11pm", "23:00"),
        ("Midnight", "00:00"),
        ("1am", "01:00"),
        ("2am", "02:00"),
        ("3am", "03:00"),
    ]

    var body: some View {
        if query.activeFilterCount > 0 || query.everywhere {
            VStack(alignment: .leading, spacing: Metrics.s) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Metrics.s) {
                        if query.everywhere {
                            pill(
                                "Everywhere",
                                leading: { Image(systemName: "globe.europe.africa").font(.system(size: 11, weight: .semibold)) },
                                selected: false,
                                onTap: { query.everywhere = false },
                                onClear: { query.everywhere = false }
                            )
                        }
                        if query.openNow {
                            pill(
                                "Open now",
                                leading: { Circle().fill(Palette.good).frame(width: 7, height: 7) },
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: { query.openNow = false }
                            )
                        }
                        if let label = timeLabel {
                            pill(
                                label,
                                leading: { Image(systemName: "clock").font(.system(size: 11, weight: .semibold)) },
                                selected: editor == .time,
                                onTap: { toggle(.time) },
                                onClear: {
                                    query.openOnDay = nil
                                    query.opensBefore = nil
                                    query.closesAfter = nil
                                    if editor == .time { editor = nil }
                                }
                            )
                        }
                        if let pence = query.maxGuinnessPence {
                            pill(
                                "≤ \(formatPence(pence))",
                                leading: {
                                    Image(uiImage: BrandImage.guinness)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 13)
                                },
                                selected: editor == .guinness,
                                onTap: { toggle(.guinness) },
                                onClear: {
                                    query.maxGuinnessPence = nil
                                    if editor == .guinness { editor = nil }
                                }
                            )
                        }
                        if let rating = query.minRating {
                            pill(
                                "\(rating)+",
                                leading: { Image(systemName: "star.fill").font(.system(size: 10)).foregroundStyle(Palette.beerBright) },
                                selected: editor == .rating,
                                onTap: { toggle(.rating) },
                                onClear: {
                                    query.minRating = nil
                                    if editor == .rating { editor = nil }
                                }
                            )
                        }
                        ForEach(query.excludedBrands.sorted(), id: \.self) { brand in
                            pill(
                                "No \(brand)",
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: { query.excludedBrands.remove(brand) }
                            )
                        }
                        ForEach(query.brands.sorted(), id: \.self) { brand in
                            pill(
                                "Only \(brand)",
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: { query.brands.remove(brand) }
                            )
                        }
                        if let venue = venueLabel {
                            pill(
                                venue,
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: {
                                    query.amenity = PubQuery.defaultAmenity
                                    query.kinds.removeAll()
                                }
                            )
                        }
                        if query.quizTonight {
                            pill(
                                "Quiz tonight",
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: { query.quizTonight = false }
                            )
                        }
                        if query.karaokeTonight {
                            pill(
                                "Karaoke tonight",
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: { query.karaokeTonight = false }
                            )
                        }
                        if !query.features.isEmpty || query.hasPhoto || query.listed {
                            let n = query.features.count + (query.hasPhoto ? 1 : 0) + (query.listed ? 1 : 0)
                            pill(
                                n == 1 ? "1 feature" : "\(n) features",
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: {
                                    query.features.removeAll()
                                    query.hasPhoto = false
                                    query.listed = false
                                }
                            )
                        }
                        if query.includeClosed {
                            pill(
                                "Inc. shut",
                                selected: false,
                                onTap: onOpenAllFilters,
                                onClear: { query.includeClosed = false }
                            )
                        }
                        Button("Clear") {
                            editor = nil
                            query.clearFilters()
                        }
                        .font(Typography.secondary.weight(.medium))
                        .foregroundStyle(Palette.inkMuted)
                        .buttonStyle(.plain)
                        .padding(.leading, Metrics.xs)
                    }
                    .padding(.horizontal, Metrics.l)
                }

                if let editor {
                    inlineCard(for: editor)
                        .padding(.horizontal, Metrics.l)
                }
            }
            .padding(.bottom, Metrics.s)
        }
    }

    private func toggle(_ target: InlineFilterEditor) {
        Haptics.tap()
        withAnimation(.easeInOut(duration: 0.18)) {
            editor = (editor == target) ? nil : target
        }
    }

    private func pill<Leading: View>(
        _ title: String,
        @ViewBuilder leading: () -> Leading,
        selected: Bool,
        onTap: @escaping () -> Void,
        onClear: @escaping () -> Void
    ) -> some View {
        HStack(spacing: 5) {
            Button(action: onTap) {
                HStack(spacing: 4) {
                    leading()
                    Text(title)
                        .font(Typography.secondary.weight(.medium))
                        .lineLimit(1)
                }
            }
            .buttonStyle(.plain)
            Button(action: onClear) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .padding(3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(title)")
        }
        .foregroundStyle(selected ? Palette.onInk : Palette.ink)
        .padding(.leading, 10)
        .padding(.trailing, 7)
        .padding(.vertical, 6)
        .background(selected ? Palette.ink : Palette.surfaceSunken, in: Capsule())
    }

    private func pill(
        _ title: String,
        selected: Bool,
        onTap: @escaping () -> Void,
        onClear: @escaping () -> Void
    ) -> some View {
        pill(title, leading: { EmptyView() }, selected: selected, onTap: onTap, onClear: onClear)
    }

    @ViewBuilder
    private func inlineCard(for target: InlineFilterEditor) -> some View {
        VStack(alignment: .leading, spacing: Metrics.s) {
            switch target {
            case .time:
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        segmentButton("Any", selected: query.closesAfter == nil) {
                            query.closesAfter = nil
                        }
                        ForEach(Self.lateTimes, id: \.value) { item in
                            segmentButton(item.label, selected: query.closesAfter == item.value) {
                                query.closesAfter = item.value
                            }
                        }
                    }
                }
            case .guinness:
                let steps = FilterOptions.choices(from: meta).guinnessSteps
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        segmentButton("Any", selected: query.maxGuinnessPence == nil) {
                            query.maxGuinnessPence = nil
                        }
                        ForEach(steps, id: \.pence) { step in
                            segmentButton(step.label, selected: query.maxGuinnessPence == step.pence) {
                                query.maxGuinnessPence = step.pence
                            }
                        }
                    }
                }
            case .rating:
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        segmentButton("Any", selected: query.minRating == nil) {
                            query.minRating = nil
                        }
                        ForEach([6, 7, 8, 9], id: \.self) { value in
                            segmentButton("\(value)+", selected: query.minRating == value) {
                                query.minRating = value
                            }
                        }
                    }
                }
            }
            HStack {
                Text("Results update as you tap")
                    .font(Typography.micro)
                    .foregroundStyle(Palette.inkFaint)
                Spacer()
                Button {
                    editor = nil
                    onOpenAllFilters()
                } label: {
                    HStack(spacing: 2) {
                        Text("All filters")
                        Image(systemName: "chevron.right").font(.system(size: 10, weight: .semibold))
                    }
                    .font(Typography.micro.weight(.semibold))
                    .foregroundStyle(Palette.beer)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Metrics.m)
        .background(Palette.canvas, in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Palette.surfaceSunken, lineWidth: 1)
        )
    }

    private func segmentButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.select()
            action()
        } label: {
            Text(title)
                .font(Typography.secondary.weight(selected ? .semibold : .medium).monospacedDigit())
                .foregroundStyle(selected ? Palette.onInk : Palette.ink)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(selected ? Palette.ink : Palette.surface, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var timeLabel: String? {
        let day = query.openOnDay.flatMap { Self.dayShort.indices.contains($0) ? Self.dayShort[$0] : nil }
        let time = query.closesAfter.map { raw in
            Self.lateTimes.first { $0.value == raw }?.label ?? raw
        }
        switch (day, time) {
        case let (d?, t?): return "\(d) · \(t)"
        case let (nil, t?): return t
        case let (d?, nil): return d
        case (nil, nil): return query.opensBefore.map { "By \($0)" }
        }
    }

    private var venueLabel: String? {
        if !query.kinds.isEmpty {
            return query.kinds.count == 1 ? (meta?.venueKinds.first { $0.key == query.kinds.first }?.label ?? "1 type") : "\(query.kinds.count) types"
        }
        if query.amenity == "bar" { return "Bars" }
        if query.amenity == nil { return "Pubs & bars" }
        return nil
    }

    private func formatPence(_ pence: Int) -> String {
        if pence % 100 == 0 { return "£\(pence / 100)" }
        return String(format: "£%d.%02d", pence / 100, pence % 100)
    }
}
