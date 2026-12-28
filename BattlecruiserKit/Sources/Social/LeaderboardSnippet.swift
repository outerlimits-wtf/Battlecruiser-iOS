import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// Sleek 3-slot Leaderboard snippet card at the top of Social.
/// When signed in, always places the current user in the centre slot no matter
/// where they sit on the table (podium layout `[#2, #1, #3]` if first,
/// `[above, you, below]` in the middle, `[above, you, empty]` if last or unranked).
struct LeaderboardSnippet: View {
    let remote: RemoteValue<Leaderboard>
    let currentUser: MeUser?

    enum Slot: Identifiable, Equatable {
        case contributor(Leaderboard.Contributor, isYou: Bool)
        case unrankedYou(name: String, avatarURL: URL?)
        case empty

        var id: String {
            switch self {
            case .contributor(let c, _): return "c-\(c.id)"
            case .unrankedYou(let name, _): return "you-\(name)"
            case .empty: return "empty"
            }
        }
    }

    static func slots(contributors: [Leaderboard.Contributor], currentUser: MeUser?) -> [Slot] {
        guard let me = currentUser else {
            return Array(contributors.prefix(3)).map { .contributor($0, isYou: false) }
        }

        let targetLabel = me.label.lowercased()
        let targetAtHandle = "@\(me.username.lowercased())"
        let matchIndex = contributors.firstIndex { person in
            let name = person.name.lowercased()
            let label = person.attribution.label.lowercased()
            return name == targetLabel || name == targetAtHandle || label == targetLabel || label == targetAtHandle
        }

        if let idx = matchIndex {
            let you = Slot.contributor(contributors[idx], isYou: true)
            if idx == 0 {
                // First place stays first: [#1 (you), #2, #3].
                let second: Slot = contributors.count > 1 ? .contributor(contributors[1], isYou: false) : .empty
                let third: Slot = contributors.count > 2 ? .contributor(contributors[2], isYou: false) : .empty
                return [you, second, third]
            } else {
                let left: Slot = .contributor(contributors[idx - 1], isYou: false)
                let right: Slot = idx + 1 < contributors.count ? .contributor(contributors[idx + 1], isYou: false) : .empty
                return [left, you, right]
            }
        }

        // Signed in but not yet ranked: person to catch on the left, you in the centre.
        let left: Slot = contributors.last.map { .contributor($0, isYou: false) } ?? .empty
        return [left, .unrankedYou(name: me.label, avatarURL: me.avatarURL), .empty]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            HStack(alignment: .firstTextBaseline) {
                SectionHeader("Leaderboard")
                Spacer()
                NavigationLink(value: SocialRoute.leaderboard) {
                    HStack(spacing: 3) {
                        Text("Full table")
                        Image(systemName: "chevron.right").font(.caption2.weight(.semibold))
                    }
                    .font(Typography.secondary.weight(.semibold))
                    .foregroundStyle(Palette.beer)
                }
                .buttonStyle(.plain)
            }
            if let contributors = remote.value?.contributors, !contributors.isEmpty || currentUser != nil {
                HStack(spacing: Metrics.s) {
                    ForEach(Array(Self.slots(contributors: contributors, currentUser: currentUser).enumerated()), id: \.offset) { _, slot in
                        slotView(slot)
                    }
                }
            } else if remote.state.isLoading {
                HStack(spacing: Metrics.s) {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Palette.surfaceSunken)
                            .frame(height: 92)
                    }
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
    private func slotView(_ slot: Slot) -> some View {
        switch slot {
        case .contributor(let person, let isYou):
            podiumCell(person, highlighted: currentUser != nil ? isYou : person.rank == 1)
        case .unrankedYou(let name, let avatarURL):
            cellChrome(
                avatarURL: avatarURL,
                name: name,
                rankText: "–",
                xpText: "0 XP",
                highlighted: true
            )
            .accessibilityLabel("Unranked, \(name), 0 XP")
        case .empty:
            Color.clear.frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private func podiumCell(_ person: Leaderboard.Contributor, highlighted: Bool) -> some View {
        let card = cellChrome(
            avatarURL: person.avatarURL,
            name: person.name,
            rankText: "\(person.rank)",
            xpText: person.xpLabel ?? "\(person.total)",
            highlighted: highlighted
        )

        if let link = ProfileLink(person.attribution) {
            NavigationLink(value: link) { card }
                .buttonStyle(.plain)
                .accessibilityLabel("Rank \(person.rank), \(person.name), \(person.xpLabel ?? "\(person.total)")")
        } else {
            card
        }
    }

    private func cellChrome(avatarURL: URL?, name: String, rankText: String, xpText: String, highlighted: Bool) -> some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                Avatar(url: avatarURL, name: name, size: .md)
                Text(rankText)
                    .font(.system(size: 10, weight: .bold).monospacedDigit())
                    .foregroundStyle(highlighted ? Palette.onBeer : Palette.ink)
                    .frame(width: 18, height: 18)
                    .background(highlighted ? Palette.beer : Palette.surfaceSunken, in: Circle())
                    .overlay(Circle().stroke(Palette.surface, lineWidth: 1.5))
                    .offset(x: 4, y: 2)
            }
            Text(name)
                .font(Typography.secondary.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(xpText)
                .font(Typography.micro.weight(.medium).monospacedDigit())
                .foregroundStyle(Palette.inkMuted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Metrics.s + 2)
        .padding(.horizontal, Metrics.xs)
        .background(
            highlighted ? Palette.beerSoft : Palette.canvas,
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}
