import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

/// Full-screen modal Filters sheet with grouped monochrome cards:
/// Still open at, Guinness, Minimum rating, Venue type, Features,
/// Operators (with quick Exclude Wetherspoon / Exclude Greene King + search),
/// and Include shut pubs.
struct FiltersSheet: View {
    @Binding var query: PubQuery
    let meta: Meta?
    let fetchBrands: @Sendable () async throws -> [Brand]
    @Environment(\.dismiss) private var dismiss

    @State private var draft: PubQuery
    @State private var allBrands: [Brand] = []
    @State private var operatorSearch = ""
    @State private var isBrowsingOperators = false

    private static let days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    private static let earlyTimes: [(label: String, value: String)] = [
        ("11am", "11:00"),
        ("Noon", "12:00"),
        ("2pm", "14:00"),
        ("5pm", "17:00"),
    ]
    private static let lateTimes: [(label: String, value: String)] = [
        ("11pm", "23:00"),
        ("Midnight", "00:00"),
        ("1am", "01:00"),
        ("2am", "02:00"),
        ("3am", "03:00"),
    ]

    init(query: Binding<PubQuery>, meta: Meta?, fetchBrands: @escaping @Sendable () async throws -> [Brand]) {
        self._query = query
        self.meta = meta
        self.fetchBrands = fetchBrands
        _draft = State(initialValue: query.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Metrics.m) {
                    stillOpenCard
                    pintAndRatingCard
                    venueAndFeaturesCard
                    operatorsCard
                    shutPubsCard
                }
                .padding(.horizontal, Metrics.l)
                .padding(.top, Metrics.s)
                .padding(.bottom, 100)
            }
            .background(Palette.canvas)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Palette.ink)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Reset") {
                        Haptics.tap()
                        draft.clearFilters()
                    }
                        .foregroundStyle(draft.activeFilterCount > 0 ? Palette.ink : Palette.inkFaint)
                        .disabled(draft.activeFilterCount == 0)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    Haptics.medium()
                    query = draft
                    dismiss()
                } label: {
                    Text("Show pubs")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.onBeer)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Palette.beer, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Metrics.l)
                .padding(.vertical, Metrics.m)
                .background(Palette.canvas.opacity(0.95))
            }
            .task {
                if allBrands.isEmpty {
                    allBrands = (try? await fetchBrands()) ?? []
                }
            }
            .sheet(isPresented: $isBrowsingOperators) {
                OperatorsBrowserSheet(
                    allBrands: allBrands,
                    included: $draft.brands,
                    excluded: $draft.excludedBrands
                )
            }
        }
    }

    // MARK: - Cards

    private var stillOpenCard: some View {
        card {
            VStack(alignment: .leading, spacing: Metrics.m) {
                HStack {
                    Label("Hours & late nights", systemImage: "clock")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    Spacer()
                    Menu {
                        Button("Tonight") {
                            Haptics.select()
                            draft.openOnDay = nil
                        }
                        Divider()
                        ForEach(Array(Self.days.enumerated()), id: \.offset) { index, day in
                            Button(day) {
                                Haptics.select()
                                draft.openOnDay = index
                            }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(draft.openOnDay.map { Self.days[$0] } ?? "Tonight")
                            Image(systemName: "chevron.down").font(.caption2.weight(.semibold))
                        }
                        .font(Typography.body.weight(.medium))
                        .foregroundStyle(Palette.ink)
                    }
                }

                Toggle(isOn: Binding(
                    get: { draft.openNow },
                    set: {
                        Haptics.select()
                        draft.openNow = $0
                    }
                )) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Palette.good)
                            .frame(width: 7, height: 7)
                        Text("Open now only")
                            .font(Typography.body.weight(.medium))
                            .foregroundStyle(Palette.ink)
                    }
                }
                .tint(Palette.beer)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Still open at")
                        .font(Typography.micro.weight(.semibold))
                        .foregroundStyle(Palette.inkMuted)
                    HStack(spacing: 5) {
                        choicePill("Any", selected: draft.closesAfter == nil, compact: true) {
                            draft.closesAfter = nil
                        }
                        ForEach(Self.lateTimes, id: \.value) { item in
                            choicePill(item.label, selected: draft.closesAfter == item.value, compact: true) {
                                draft.closesAfter = item.value
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Open by")
                        .font(Typography.micro.weight(.semibold))
                        .foregroundStyle(Palette.inkMuted)
                    HStack(spacing: 5) {
                        choicePill("Any", selected: draft.opensBefore == nil, compact: true) {
                            draft.opensBefore = nil
                        }
                        ForEach(Self.earlyTimes, id: \.value) { item in
                            choicePill(item.label, selected: draft.opensBefore == item.value, compact: true) {
                                draft.opensBefore = item.value
                            }
                        }
                    }
                }
            }
        }
    }

    private var pintAndRatingCard: some View {
        card {
            VStack(spacing: 0) {
                HStack {
                    HStack(spacing: 8) {
                        Image(uiImage: BrandImage.guinness)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 17)
                            .frame(width: 20, alignment: .center)
                        Text("Guinness")
                            .font(Typography.rowTitle)
                            .foregroundStyle(Palette.ink)
                    }
                    Spacer()
                    Menu {
                        Button("Any") { draft.maxGuinnessPence = nil }
                        ForEach(FilterOptions.choices(from: meta).guinnessSteps, id: \.pence) { step in
                            Button("\(step.label) or less") { draft.maxGuinnessPence = step.pence }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(draft.maxGuinnessPence.map { formatPence($0) + " or less" } ?? "Any")
                            Image(systemName: "chevron.down").font(.caption2.weight(.semibold))
                        }
                        .font(Typography.body.weight(draft.maxGuinnessPence != nil ? .medium : .regular))
                        .foregroundStyle(draft.maxGuinnessPence != nil ? Palette.ink : Palette.inkMuted)
                    }
                }
                .padding(.bottom, Metrics.m)

                Divider().overlay(Palette.surfaceSunken)

                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Palette.beerBright)
                            .frame(width: 20, alignment: .center)
                        Text("Minimum rating")
                            .font(Typography.rowTitle)
                            .foregroundStyle(Palette.ink)
                    }
                    Spacer()
                    Menu {
                        Button("Any") { draft.minRating = nil }
                        ForEach([6, 7, 8, 9], id: \.self) { value in
                            Button("\(value)+ out of 10") { draft.minRating = value }
                        }
                    } label: {
                        HStack(spacing: 3) {
                            Text(draft.minRating.map { "\($0)+" } ?? "Any")
                            Image(systemName: "chevron.down").font(.caption2.weight(.semibold))
                        }
                        .font(Typography.body.weight(draft.minRating != nil ? .medium : .regular))
                        .foregroundStyle(draft.minRating != nil ? Palette.ink : Palette.inkMuted)
                    }
                }
                .padding(.top, Metrics.m)
            }
        }
    }

    private var venueAndFeaturesCard: some View {
        card {
            VStack(alignment: .leading, spacing: Metrics.m) {
                VStack(alignment: .leading, spacing: Metrics.s) {
                    Text("Venue type")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            choicePill("Pubs", selected: draft.kinds.isEmpty && draft.amenity == "pub") {
                                draft.kinds.removeAll()
                                draft.amenity = "pub"
                            }
                            choicePill("Bars", selected: draft.kinds.isEmpty && draft.amenity == "bar") {
                                draft.kinds.removeAll()
                                draft.amenity = "bar"
                            }
                            choicePill("All", selected: draft.kinds.isEmpty && draft.amenity == nil) {
                                draft.kinds.removeAll()
                                draft.amenity = nil
                            }
                            if let kinds = meta?.venueKinds {
                                ForEach(kinds.filter { $0.key != "pub" && $0.key != "bar" }, id: \.key) { kind in
                                    let on = draft.kinds.contains(kind.key)
                                    choicePill(kind.label, selected: on) {
                                        if on {
                                            draft.kinds.remove(kind.key)
                                        } else {
                                            draft.kinds.insert(kind.key)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Divider().overlay(Palette.surfaceSunken)

                VStack(alignment: .leading, spacing: Metrics.s) {
                    Text("Features & tonight")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    FlowLayout(spacing: 6) {
                        choicePill("Quiz tonight", selected: draft.quizTonight) {
                            draft.quizTonight.toggle()
                        }
                        choicePill("Karaoke tonight", selected: draft.karaokeTonight) {
                            draft.karaokeTonight.toggle()
                        }
                        if let features = meta?.features {
                            ForEach(features, id: \.key) { feature in
                                let on = draft.features.contains(feature.key)
                                choicePill(feature.label, selected: on) {
                                    if on { draft.features.remove(feature.key) }
                                    else { draft.features.insert(feature.key) }
                                }
                            }
                        }
                        choicePill("Listed building", selected: draft.listed) {
                            draft.listed.toggle()
                        }
                        choicePill("Has photo", selected: draft.hasPhoto) {
                            draft.hasPhoto.toggle()
                        }
                    }
                }
            }
        }
    }

    private var operatorsCard: some View {
        card {
            VStack(alignment: .leading, spacing: Metrics.m) {
                HStack {
                    Label("Operators", systemImage: "building.2")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    Spacer()
                    Button {
                        isBrowsingOperators = true
                    } label: {
                        HStack(spacing: 2) {
                            Text("Browse all")
                            Image(systemName: "chevron.right").font(.caption2.weight(.semibold))
                        }
                        .font(Typography.secondary.weight(.semibold))
                        .foregroundStyle(Palette.beer)
                    }
                    .buttonStyle(.plain)
                }

                // Quick one-tap exclude shortcuts for the biggest chains
                HStack(spacing: Metrics.s) {
                    quickExcludeButton("Wetherspoon")
                    quickExcludeButton("Greene King")
                }

                // Active include/exclude pills beyond the quick shortcuts
                let extraExcluded = draft.excludedBrands.filter { $0 != "Wetherspoon" && $0 != "Greene King" }.sorted()
                let included = draft.brands.sorted()
                if !extraExcluded.isEmpty || !included.isEmpty {
                    FlowLayout(spacing: 6) {
                        ForEach(included, id: \.self) { name in
                            activeOperatorPill("Only \(name)") { draft.brands.remove(name) }
                        }
                        ForEach(extraExcluded, id: \.self) { name in
                            activeOperatorPill("No \(name)") { draft.excludedBrands.remove(name) }
                        }
                    }
                }

                // Inline operator search
                HStack(spacing: Metrics.s) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 13))
                        .foregroundStyle(Palette.inkFaint)
                    TextField("Search operators…", text: $operatorSearch)
                        .font(Typography.body)
                        .foregroundStyle(Palette.ink)
                        .autocorrectionDisabled()
                    if !operatorSearch.isEmpty {
                        Button { operatorSearch = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(Palette.inkFaint)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Metrics.m)
                .padding(.vertical, 9)
                .background(Palette.surfaceSunken, in: RoundedRectangle(cornerRadius: 11))

                let matches = matchingOperators
                if !matches.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(matches.prefix(5), id: \.name) { brand in
                            HStack(spacing: Metrics.s) {
                                Text(brand.name)
                                    .font(Typography.body)
                                    .foregroundStyle(Palette.ink)
                                    .lineLimit(1)
                                Spacer()
                                operatorToggle("Only", selected: draft.brands.contains(brand.name)) {
                                    if draft.brands.contains(brand.name) {
                                        draft.brands.remove(brand.name)
                                    } else {
                                        draft.excludedBrands.remove(brand.name)
                                        draft.brands.insert(brand.name)
                                    }
                                }
                                operatorToggle("Hide", selected: draft.excludedBrands.contains(brand.name)) {
                                    if draft.excludedBrands.contains(brand.name) {
                                        draft.excludedBrands.remove(brand.name)
                                    } else {
                                        draft.brands.remove(brand.name)
                                        draft.excludedBrands.insert(brand.name)
                                    }
                                }
                            }
                            .padding(.vertical, 7)
                        }
                    }
                }
            }
        }
    }

    private var shutPubsCard: some View {
        card {
            Toggle(isOn: $draft.includeClosed) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Include shut pubs")
                        .font(Typography.rowTitle)
                        .foregroundStyle(Palette.ink)
                    Text("Temporarily or permanently closed")
                        .font(Typography.secondary)
                        .foregroundStyle(Palette.inkMuted)
                }
            }
            .tint(Palette.beer)
        }
    }

    // MARK: - Helpers

    private var matchingOperators: [Brand] {
        let q = operatorSearch.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return [] }
        return allBrands.filter { $0.name.lowercased().contains(q) }
    }

    private func quickExcludeButton(_ name: String) -> some View {
        let on = draft.excludedBrands.contains(name)
        return Button {
            if on {
                draft.excludedBrands.remove(name)
            } else {
                draft.brands.remove(name)
                draft.excludedBrands.insert(name)
            }
        } label: {
            HStack(spacing: 4) {
                if on {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                }
                Text("Exclude \(name)")
                    .font(Typography.secondary.weight(on ? .semibold : .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(on ? Palette.onInk : Palette.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(on ? Palette.ink : Palette.surfaceSunken, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func activeOperatorPill(_ title: String, onRemove: @escaping () -> Void) -> some View {
        Button(action: onRemove) {
            HStack(spacing: 4) {
                Text(title)
                    .font(Typography.secondary.weight(.semibold))
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(Palette.onInk)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Palette.ink, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func operatorToggle(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typography.micro.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? Palette.onInk : Palette.inkMuted)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(selected ? Palette.ink : Palette.surfaceSunken, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func choicePill(_ title: String, selected: Bool, compact: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.select()
            action()
        } label: {
            Text(title)
                .font(Typography.secondary.weight(selected ? .semibold : .medium).monospacedDigit())
                .foregroundStyle(selected ? Palette.onInk : Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, compact ? 9 : 12)
                .padding(.vertical, 7)
                .background(selected ? Palette.ink : Palette.surfaceSunken, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Metrics.l)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Palette.surfaceSunken, lineWidth: 1)
            )
    }

    private func formatPence(_ pence: Int) -> String {
        if pence % 100 == 0 { return "£\(pence / 100)" }
        return String(format: "£%d.%02d", pence / 100, pence % 100)
    }
}

/// Full searchable operators list with per-row Only / Hide toggles.
private struct OperatorsBrowserSheet: View {
    let allBrands: [Brand]
    @Binding var included: Set<String>
    @Binding var excluded: Set<String>
    @State private var search = ""
    @Environment(\.dismiss) private var dismiss

    private var filtered: [Brand] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return allBrands }
        return allBrands.filter { $0.name.lowercased().contains(q) }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filtered, id: \.name) { brand in
                    HStack(spacing: Metrics.s) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(brand.name)
                                .font(Typography.body)
                                .foregroundStyle(Palette.ink)
                            Text("\(brand.count) \(brand.count == 1 ? "pub" : "pubs")")
                                .font(Typography.micro)
                                .foregroundStyle(Palette.inkFaint)
                        }
                        Spacer()
                        toggle("Only", selected: included.contains(brand.name)) {
                            if included.contains(brand.name) {
                                included.remove(brand.name)
                            } else {
                                excluded.remove(brand.name)
                                included.insert(brand.name)
                            }
                        }
                        toggle("Hide", selected: excluded.contains(brand.name)) {
                            if excluded.contains(brand.name) {
                                excluded.remove(brand.name)
                            } else {
                                included.remove(brand.name)
                                excluded.insert(brand.name)
                            }
                        }
                    }
                }
            }
            .searchable(text: $search, prompt: "Search operators and brands")
            .navigationTitle("Operators")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Palette.ink)
                }
            }
        }
    }

    private func toggle(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typography.micro.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? Palette.onInk : Palette.inkMuted)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(selected ? Palette.ink : Palette.surfaceSunken, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}
