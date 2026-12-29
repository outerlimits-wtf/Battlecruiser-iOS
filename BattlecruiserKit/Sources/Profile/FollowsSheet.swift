import SwiftUI
import DesignSystem
import PubDBModels

/// Followers & Following sheet opened from a user's profile header.
struct FollowsSheet: View {
    let username: String
    let label: String
    let source: any ProfileSource
    let onSelectUser: (String) -> Void

    @State private var tab = 0
    @State private var list: FollowList?
    @State private var errorMessage: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: Metrics.m) {
                Picker("List", selection: $tab) {
                    Text("Followers\(list.map { " (\($0.followers.count))" } ?? "")").tag(0)
                    Text("Following\(list.map { " (\($0.following.count))" } ?? "")").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Metrics.l)
                .padding(.top, Metrics.s)

                ScrollView {
                    if let list {
                        let people = tab == 0 ? list.followers : list.following
                        if people.isEmpty {
                            StateView(.empty(
                                emoji: "👥",
                                title: tab == 0 ? "No followers yet" : "Not following anyone yet",
                                body: tab == 0 ? "People who follow \(label) will show up here." : "People \(label) follows will show up here."
                            ))
                            .padding(.top, Metrics.xl)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(people) { person in
                                    Button { onSelectUser(person.username) } label: {
                                        HStack(spacing: Metrics.m) {
                                            Avatar(url: person.avatarURL, name: person.label, size: .sm)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(person.label)
                                                    .font(Typography.rowTitle)
                                                    .foregroundStyle(Palette.ink)
                                                Text("\(person.visited) visited · \(person.reviews) reviews")
                                                    .font(Typography.secondary)
                                                    .foregroundStyle(Palette.inkMuted)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.right")
                                                .font(Typography.micro.weight(.semibold))
                                                .foregroundStyle(Palette.inkFaint)
                                        }
                                        .padding(.horizontal, Metrics.l)
                                        .padding(.vertical, Metrics.m)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .overlay(alignment: .bottom) {
                                        Rectangle().fill(Palette.surfaceSunken).frame(height: 1)
                                    }
                                }
                            }
                            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Palette.surfaceSunken, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.horizontal, Metrics.l)
                        }
                    } else if let errorMessage {
                        StateView(.error(message: errorMessage, retry: { Task { await fetch() } }))
                            .padding(.top, Metrics.xl)
                    } else {
                        StateView(.loading())
                            .padding(.top, Metrics.xl)
                    }
                }
            }
            .background(Palette.canvas)
            .navigationTitle(label)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Palette.ink)
                }
            }
            .task { if list == nil { await fetch() } }
        }
        .presentationDetents([.medium, .large])
    }

    private func fetch() async {
        errorMessage = nil
        do {
            list = try await source.fetchFollows(username)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
