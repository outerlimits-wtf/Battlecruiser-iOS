import SwiftUI
import AppEnvironment
import DesignSystem
import PubDBModels

/// The signed-in person: picture, handle, stats, level, and a top-right pencil
/// button opening the Edit profile sheet for photo, handle, sign out & delete.
struct SignedInCard: View {
    let session: SessionModel
    let user: MeUser
    var handleRules: Limits.UsernameRules? = nil
    let onOpenProfile: (String) -> Void

    @State private var isEditingProfile = false
    @State private var isEditingHandle = false
    @State private var isConfirmingDelete = false

    var body: some View {
        VStack(alignment: .leading, spacing: Metrics.m) {
            HStack(spacing: Metrics.m) {
                Button { onOpenProfile(user.username) } label: {
                    HStack(spacing: Metrics.m) {
                        Avatar(url: user.avatarURL, name: user.label, size: .md)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(user.label).font(Typography.rowTitle).foregroundStyle(Palette.ink)
                            Text(stats).font(Typography.secondary).foregroundStyle(Palette.inkMuted)
                        }
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint("Shows your profile")

                Button { isEditingProfile = true } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.ink)
                        .frame(width: 34, height: 34)
                        .background(Palette.surface, in: Circle())
                        .overlay(Circle().stroke(Palette.surfaceSunken, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Edit profile")
            }

            if let level = user.level {
                LevelProgress(level)
            }
            if !user.usernameChosen {
                Text("We picked that handle for you. Tap the pencil to change it.")
                    .font(Typography.secondary)
                    .foregroundStyle(Palette.inkMuted)
            }
        }
        .padding(Metrics.l)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Palette.surfaceSunken, lineWidth: 1)
        )
        .sheet(isPresented: $isEditingProfile) {
            editProfileSheet
        }
        .sheet(isPresented: $isEditingHandle) {
            HandleEditor(session: session, current: user.username, rules: handleRules)
        }
        .confirmationDialog("Delete your account?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Delete my account", role: .destructive) {
                Task { await session.deleteAccount() }
            }
        } message: {
            Text("Your reviews and photos go for good. Facts you added stay, without your name on them.")
        }
    }

    private var editProfileSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Metrics.l) {
                    VStack(alignment: .leading, spacing: Metrics.m) {
                        SectionHeader("Profile")
                        ChipFlow {
                            Button("View my profile") {
                                isEditingProfile = false
                                onOpenProfile(user.username)
                            }
                            .buttonStyle(ChipStyle())
                            AvatarPickerButton(session: session, hasAvatar: user.avatarURL != nil)
                            Button("Change handle") {
                                isEditingProfile = false
                                isEditingHandle = true
                            }
                            .buttonStyle(ChipStyle())
                        }
                    }
                    .padding(Metrics.l)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Palette.surfaceSunken, lineWidth: 1))

                    VStack(alignment: .leading, spacing: Metrics.m) {
                        SectionHeader("Account")
                        Button("Sign out") {
                            isEditingProfile = false
                            Task { await session.signOut() }
                        }
                        .font(Typography.body.weight(.medium))
                        .foregroundStyle(Palette.ink)
                        .buttonStyle(.plain)

                        Divider().overlay(Palette.surfaceSunken)

                        Button("Delete my account", role: .destructive) {
                            isEditingProfile = false
                            isConfirmingDelete = true
                        }
                        .font(Typography.body)
                        .buttonStyle(.plain)
                    }
                    .padding(Metrics.l)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Palette.surfaceSunken, lineWidth: 1))
                }
                .padding(Metrics.l)
            }
            .background(Palette.canvas)
            .navigationTitle("Edit profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { isEditingProfile = false }
                        .foregroundStyle(Palette.ink)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// "3 visited · 2 reviews · 12 added".
    private var stats: String {
        "\(user.visited ?? 0) visited · \(user.reviews ?? 0) reviews · \(user.contributions) added"
    }
}
