import SwiftUI

/// Profile screen. `creator == nil` means "my own profile" (Profile tab); otherwise it is another creator's profile (sheet).
struct ProfileView: View {
    let data: ProfileData
    let videos: [VideoItem]
    let creator: Creator?

    @EnvironmentObject private var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false
    @State private var showSettings = false

    private let columns: [GridItem] = Array(repeating: GridItem(.flexible(), spacing: 2), count: 3)

    private var isOwn: Bool {
        creator == nil
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(spacing: 14) {
                    header
                    actionButton
                    bioText
                    grid
                }
                .padding(.top, 8)
            }
        }
        .foregroundStyle(Color.white)
        .background(Color.black.ignoresSafeArea())
        .sheet(isPresented: $showEdit) {
            EditProfileSheet()
                .environmentObject(app)
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
                .environmentObject(app)
        }
    }

    // MARK: Sections

    private var topBar: some View {
        ZStack {
            Text("@\(data.username)")
                .font(.system(size: 16, weight: .semibold))
            HStack {
                if isOwn {
                    Spacer()
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 20))
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
    }

    private var header: some View {
        VStack(spacing: 10) {
            AvatarView(name: data.displayName, seed: data.avatarSeed, size: 96)
            Text(data.displayName)
                .font(.system(size: 20, weight: .bold))
            HStack(spacing: 0) {
                stat(data.following, .statFollowing)
                stat(data.followers, .statFollowers)
                stat(data.likes, .statLikes)
            }
            .padding(.horizontal, 24)
        }
    }

    private func stat(_ value: Int, _ label: S) -> some View {
        VStack(spacing: 2) {
            Text(Format.compact(value))
                .font(.system(size: 18, weight: .bold))
            Text(app.t(label))
                .font(.system(size: 12))
                .foregroundStyle(Color.gray)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var actionButton: some View {
        if let creator {
            let following = app.isFollowing(creator)
            Button {
                app.toggleFollow(creator)
            } label: {
                Text(app.t(following ? .followingState : .follow))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(following ? Color.white : Color.black)
                    .frame(width: 180, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(following ? Color.white.opacity(0.15) : Theme.gold)
                    )
            }
            .buttonStyle(.plain)
        } else {
            Button {
                showEdit = true
            } label: {
                Text(app.t(.editProfile))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 180, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(Color.white.opacity(0.15))
                    )
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var bioText: some View {
        if !data.bio.isEmpty {
            Text(data.bio)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        } else if isOwn {
            Text(app.t(.noBio))
                .font(.system(size: 14))
                .foregroundStyle(Color.gray)
        }
    }

    private var grid: some View {
        VStack(spacing: 0) {
            Divider().overlay(Color.white.opacity(0.12))
            if isOwn {
                Text(app.t(.demoDataNote))
                    .font(.system(size: 11))
                    .foregroundStyle(Color.gray)
                    .padding(.vertical, 8)
            }
            if videos.isEmpty {
                Text(app.t(.noVideosYet))
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gray)
                    .padding(40)
            } else {
                LazyVGrid(columns: columns, spacing: 2) {
                    ForEach(videos) { video in
                        thumbnail(video)
                    }
                }
            }
        }
    }

    private func thumbnail(_ video: VideoItem) -> some View {
        Color.clear
            .aspectRatio(0.75, contentMode: .fit)
            .overlay {
                PosterImage(url: video.posterURL)
            }
            .overlay(alignment: .bottomLeading) {
                HStack(spacing: 3) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 10))
                    Text(Format.compact(video.views))
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Color.white)
                .padding(6)
                .shadow(color: Color.black.opacity(0.6), radius: 2)
            }
            .clipped()
    }
}

// MARK: - Edit profile

struct EditProfileSheet: View {
    @EnvironmentObject private var app: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var draft = UserProfile.defaultProfile

    var body: some View {
        NavigationStack {
            Form {
                Section(app.t(.displayNameLabel)) {
                    TextField(app.t(.displayNameLabel), text: $draft.displayName)
                }
                Section(app.t(.usernameLabel)) {
                    TextField(app.t(.usernameLabel), text: $draft.username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                Section(app.t(.bioLabel)) {
                    TextField(app.t(.bioLabel), text: $draft.bio, axis: .vertical)
                        .lineLimit(2...5)
                }
            }
            .navigationTitle(app.t(.editProfile))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(app.t(.cancel)) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(app.t(.save)) { commit() }
                }
            }
        }
        .onAppear {
            draft = app.myProfile
        }
        .preferredColorScheme(.dark)
    }

    private func commit() {
        var cleaned = draft
        let name = cleaned.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        cleaned.displayName = name.isEmpty ? "Taifeed User" : name
        let handle = cleaned.username
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "@", with: "")
        cleaned.username = handle.isEmpty ? "taifeed_user" : handle
        cleaned.bio = cleaned.bio.trimmingCharacters(in: .whitespacesAndNewlines)
        app.myProfile = cleaned
        dismiss()
    }
}

// MARK: - Settings

struct SettingsSheet: View {
    @EnvironmentObject private var app: AppState
    @Environment(\.dismiss) private var dismiss

    private var versionString: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "0.0.0"
        let build = info?["CFBundleVersion"] as? String ?? "0"
        return "\(short) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section(app.t(.language)) {
                    Picker(app.t(.language), selection: $app.language) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section(app.t(.about)) {
                    HStack(spacing: 12) {
                        LogoMark(size: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Taifeed")
                                .font(.system(size: 17, weight: .bold))
                            Text(app.t(.version(versionString)))
                                .font(.system(size: 13))
                                .foregroundStyle(Color.gray)
                        }
                    }
                }
            }
            .navigationTitle(app.t(.settings))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(app.t(.close)) { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
