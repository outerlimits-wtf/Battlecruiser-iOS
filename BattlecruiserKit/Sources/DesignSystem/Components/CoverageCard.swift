import SwiftUI
import PubDBModels

/// How much of London someone has drunk in, overall and by area, as the web's
/// card. The percentages are the server's `percentLabel` (S7).
public struct CoverageCard: View {
    private let coverage: Coverage
    private let onSelectArea: ((String?) -> Void)?
    @State private var showsAllAreas = false

    public init(_ coverage: Coverage, onSelectArea: ((String?) -> Void)? = nil) {
        self.coverage = coverage
        self.onSelectArea = onSelectArea
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            tappableRow(
                area: nil,
                title: "London",
                rank: coverage.rank,
                visited: coverage.visited,
                total: coverage.total,
                percent: coverage.percent,
                percentLabel: coverage.percentLabel,
                color: Palette.good,
                minimum: 0.02,
                font: Typography.rowTitle
            )
            if !coverage.areas.isEmpty {
                SectionHeader("By area")
                ForEach(showsAllAreas ? coverage.areas : Array(coverage.areas.prefix(4))) { area in
                    tappableRow(
                        area: area.code,
                        title: area.code,
                        rank: area.rank,
                        visited: area.visited,
                        total: area.total,
                        percent: area.percent,
                        percentLabel: area.percentLabel,
                        color: Palette.beer,
                        minimum: 0.03,
                        font: Typography.body
                    )
                }
                if coverage.areas.count > 4 {
                    Button(showsAllAreas ? "Show fewer areas" : "Show \(coverage.areas.count - 4) more areas") {
                        showsAllAreas.toggle()
                    }
                    .font(Typography.secondary.weight(.medium))
                    .foregroundStyle(Palette.beer)
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(Metrics.l)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Palette.surfaceSunken, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func tappableRow(
        area: String?,
        title: String,
        rank: Int?,
        visited: Int,
        total: Int,
        percent: Double,
        percentLabel: String?,
        color: Color,
        minimum: Double,
        font: Font
    ) -> some View {
        let content = row(
            title: title,
            rank: rank,
            visited: visited,
            total: total,
            percent: percent,
            percentLabel: percentLabel,
            color: color,
            minimum: minimum,
            font: font,
            showsChevron: onSelectArea != nil
        )
        if let onSelectArea {
            Button { onSelectArea(area) } label: {
                content.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shows \(title) leaderboard")
        } else {
            content
        }
    }

    private func row(
        title: String,
        rank: Int?,
        visited: Int,
        total: Int,
        percent: Double,
        percentLabel: String?,
        color: Color,
        minimum: Double,
        font: Font,
        showsChevron: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text(title).font(font).foregroundStyle(Palette.ink)
                if let rank {
                    Text("#\(rank)")
                        .font(Typography.micro.weight(.semibold).monospacedDigit())
                        .foregroundStyle(rank == 1 ? Palette.beer : Palette.inkMuted)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 1.5)
                        .background(Palette.surfaceSunken, in: Capsule())
                }
                Spacer()
                Text("\(visited) / \(total) · \(percentLabel ?? "\(percent.formatted())%")")
                    .font(Typography.secondary.monospacedDigit())
                    .foregroundStyle(Palette.inkMuted)
                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Palette.inkFaint)
                }
            }
            GeometryReader { proxy in
                Capsule().fill(Palette.surfaceSunken)
                    .overlay(alignment: .leading) {
                        Capsule().fill(color)
                            .frame(width: proxy.size.width * (visited > 0 ? max(percent / 100, minimum) : 0))
                    }
            }
            .frame(height: 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title)\(rank.map { ", rank \($0)" } ?? ""): \(visited) of \(total) pubs")
    }
}
