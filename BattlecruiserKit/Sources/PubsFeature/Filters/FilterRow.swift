import SwiftUI
import DesignSystem
import PubDBClient
import PubDBModels

/// Sort and the filter pills, scrolling sideways under the search bar. Sort
/// sits first, apart from the filters, as a menu; filter pills marked ▾ open a
/// panel, and the rest switch on and off. Whatever filter is set moves to the
/// front of the filters, filled in and saying what it is ("Oddity",
/// "Taproom +2"), so active filters are never scrolled out of sight.
struct FilterRow: View {
    @Binding var query: PubQuery
    @Binding var openPanel: FilterPanel?
    let meta: Meta?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Metrics.s) {
                sortMenu
                Rectangle()
                    .fill(Palette.inkFaint.opacity(0.35))
                    .frame(width: 1, height: 18)
                    .accessibilityHidden(true)
                ForEach(FilterPill.ordered(for: query)) { pill in
                    view(for: pill)
                }
                if query.activeFilterCount > 0 {
                    Button("Reset") {
                        let search = query.search
                        let sort = query.sort
                        query = PubQuery()
                        query.search = search
                        query.sort = sort
                        openPanel = nil
                    }
                    .buttonStyle(PillStyle())
                    .foregroundStyle(Palette.beer)
                }
            }
            .padding(.horizontal, Metrics.m)
            .padding(.vertical, 6)
            .animation(reduceMotion ? nil : .default, value: FilterPill.ordered(for: query))
        }
    }

    private var sortMenu: some View {
        let options = FilterOptions.sorts(from: meta)
        let selection = Binding<String?>(
            get: { query.sort },
            set: {
                query.sort = $0
                openPanel = nil
            }
        )
        return Menu {
            Picker("Sort", selection: selection) {
                ForEach(options) { option in
                    Text(option.label).tag(option.key)
                }
            }
        } label: {
            Text("\(FilterLabels.sort(query, options: options)) ▾")
                .pillSurface(isActive: query.sort != nil)
        }
        .accessibilityLabel("Sort")
        .accessibilityValue(FilterLabels.sortValue(query, options: options))
        .accessibilityHint("Changes the list order")
        .accessibilityAddTraits(query.sort != nil ? .isSelected : [])
    }

    @ViewBuilder
    private func view(for pill: FilterPill) -> some View {
        switch pill {
        case .panel(let panel):
            panelPill(panel, title(of: panel))
        case .includeClosed:
            toggle(isOn: $query.includeClosed) { Text("Closed pubs") }
        }
    }

    private func title(of panel: FilterPanel) -> String {
        switch panel {
        case .late: FilterLabels.late(query)
        case .kind: FilterLabels.kind(query, all: meta?.venueKinds ?? [])
        case .hours: FilterLabels.hours(query, weekdays: meta?.weekdays ?? [])
        case .features: FilterLabels.features(query, all: meta?.features ?? [])
        case .rating: FilterLabels.rating(query)
        case .guinness: FilterLabels.guinness(query, steps: FilterOptions.choices(from: meta).guinnessSteps)
        }
    }

    private func toggle(isOn: Binding<Bool>, @ViewBuilder label: () -> some View) -> some View {
        Button { isOn.wrappedValue.toggle() } label: { label() }
            .buttonStyle(PillStyle(isActive: isOn.wrappedValue))
    }

    private func panelPill(_ panel: FilterPanel, _ title: String) -> some View {
        Button {
            openPanel = openPanel == panel ? nil : panel
        } label: {
            Text("\(title) ▾")
        }
        .buttonStyle(PillStyle(isActive: FilterLabels.isActive(panel, in: query) || openPanel == panel))
        .accessibilityLabel(title)
        .accessibilityHint("Shows the choices")
    }
}

/// One pill in the row, so the row can put the ones that are set first.
enum FilterPill: Hashable, Identifiable {
    case panel(FilterPanel)
    case includeClosed

    var id: Self { self }

    /// The web's order, "Open late" first, with whatever is set moved to the
    /// front (in that same order among themselves).
    static func ordered(for query: PubQuery) -> [FilterPill] {
        let others = FilterPanel.allCases.filter { $0 != .late }.map { FilterPill.panel($0) }
        let all = [FilterPill.panel(.late)] + others + [.includeClosed]
        let set = all.filter { $0.isActive(in: query) }
        return set + all.filter { !$0.isActive(in: query) }
    }

    func isActive(in query: PubQuery) -> Bool {
        switch self {
        case .panel(let panel): FilterLabels.isActive(panel, in: query)
        case .includeClosed: query.includeClosed
        }
    }
}
