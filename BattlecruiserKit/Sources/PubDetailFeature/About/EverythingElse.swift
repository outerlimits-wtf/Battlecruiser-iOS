import SwiftUI
import DesignSystem
import PubDBModels

/// "Everything else we know (n)": the pub's OpenStreetMap facts, folded away,
/// as the server lists them (`osmFacts`, S7).
struct EverythingElse: View {
    let facts: [OSMFact]
    @State private var isExpanded = false

    var body: some View {
        if !facts.isEmpty {
            DisclosureGroup(isExpanded: $isExpanded) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(facts) { fact in
                        HStack(alignment: .firstTextBaseline) {
                            Text(fact.label).foregroundStyle(Palette.inkMuted)
                            Spacer(minLength: Metrics.m)
                            if let url = fact.url {
                                Link(fact.value, destination: url).lineLimit(1)
                            } else {
                                Text(fact.value).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
                            }
                        }
                        .font(Typography.secondary)
                    }
                }
                .padding(.top, Metrics.s)
            } label: {
                Text("Everything else we know (\(facts.count))")
                    .font(Typography.body.weight(.semibold))
                    .foregroundStyle(Palette.ink)
            }
            .tint(Palette.inkMuted)
        }
    }

    /// From an older server without `osmFacts`: the raw tags, less those shown
    /// elsewhere, as the server's list leaves them out.
    static func facts(from detail: PubDetail) -> [OSMFact] {
        if let facts = detail.osmFacts { return facts }
        return detail.osmTags
            .filter { !["name", "amenity"].contains($0.key) && !$0.value.isEmpty }
            .sorted { $0.key < $1.key }
            .map { key, value in
                let link = URL(string: value).flatMap { $0.scheme?.hasPrefix("http") == true ? $0 : nil }
                return OSMFact(key: key, label: key, value: value, url: link)
            }
    }
}
