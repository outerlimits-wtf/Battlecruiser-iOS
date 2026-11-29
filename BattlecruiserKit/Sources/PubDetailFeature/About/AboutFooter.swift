import SwiftUI
import DesignSystem
import PubDBModels

/// The fine print, as the web's: where the data came from (a licence
/// condition, decision P4), when it was last checked, who added to it, and
/// the pub's id. The server picks the sources (S15) and writes the lines (S7).
struct AboutFooter: View {
    let detail: PubDetail

    private var sources: [DataSource] { detail.sources }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 0) {
                Text("Sources: ")
                ForEach(Array(sources.enumerated()), id: \.element.id) { index, source in
                    if index > 0 { Text(" · ") }
                    if let url = source.linkURL {
                        Link(source.label, destination: url)
                    } else {
                        Text(source.label)
                    }
                }
                if sources.isEmpty { Text("OpenStreetMap") }
            }
            if let checked = detail.checkedAtLabel {
                Text("Last verified \(checked)")
            } else if let scraped = detail.lastScrapedAtLabel {
                Text("Last scraped \(scraped)")
            }
            if let contributors = detail.contributorLabel {
                Text(contributors)
            }
            Text(detail.id).monospaced()
        }
        .font(Typography.micro)
        .foregroundStyle(Palette.inkFaint)
        .tint(Palette.inkMuted)
    }
}
