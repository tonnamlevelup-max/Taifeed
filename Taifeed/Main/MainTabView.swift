import SwiftUI

enum MainTab {
    case home
    case discover
    case inbox
    case profile
}

struct MainTabView: View {
    @EnvironmentObject private var app: AppState
    @Environment(\.scenePhase) private var scenePhase
    @State private var selected: MainTab = .home
    @State private var showCreate = false

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                FeedContainerView(isActive: selected == .home && scenePhase == .active,
                                  onSearch: { selected = .discover })
                    .opacity(selected == .home ? 1 : 0)
                    .allowsHitTesting(selected == .home)
                if selected == .discover {
                    ComingSoonView(icon: "magnifyingglass",
                                   title: app.t(.tabDiscover),
                                   message: app.t(.comingDiscover))
                }
                if selected == .inbox {
                    ComingSoonView(icon: "tray.fill",
                                   title: app.t(.tabInbox),
                                   message: app.t(.comingInbox))
                }
                if selected == .profile {
                    ProfileView(data: app.myProfileData, videos: SampleData.myVideos, creator: nil)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            TaifeedTabBar(selected: $selected, onCreate: { showCreate = true })
        }
        .background(Color.black.ignoresSafeArea())
        .sheet(item: $app.activeCommentsVideo) { video in
            CommentsSheet(video: video)
                .environmentObject(app)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .sheet(item: $app.activeProfileCreator) { creator in
            ProfileView(data: ProfileData(creator: creator),
                        videos: SampleData.videos(of: creator.id),
                        creator: creator)
                .environmentObject(app)
                .preferredColorScheme(.dark)
        }
        .fullScreenCover(isPresented: $showCreate) {
            CreatePlaceholderView()
                .environmentObject(app)
                .preferredColorScheme(.dark)
        }
    }
}

struct TaifeedTabBar: View {
    @Binding var selected: MainTab
    let onCreate: () -> Void

    @EnvironmentObject private var app: AppState

    var body: some View {
        HStack(spacing: 0) {
            item(.home, icon: "house", filled: "house.fill", title: .tabHome)
            item(.discover, icon: "magnifyingglass", filled: "magnifyingglass", title: .tabDiscover)
            createButton
            item(.inbox, icon: "tray", filled: "tray.fill", title: .tabInbox)
            item(.profile, icon: "person", filled: "person.fill", title: .tabProfile)
        }
        .padding(.top, 8)
        .padding(.bottom, 2)
        .background(Color.black)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.12)).frame(height: 0.5)
        }
    }

    private func item(_ tab: MainTab, icon: String, filled: String, title: S) -> some View {
        let isSelected = (selected == tab)
        return Button {
            selected = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: isSelected ? filled : icon)
                    .font(.system(size: 22))
                    .frame(height: 26)
                Text(app.t(title))
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(isSelected ? Color.white : Color.white.opacity(0.55))
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var createButton: some View {
        Button(action: onCreate) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Theme.brandGradient)
                    .frame(width: 48, height: 32)
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ComingSoonView: View {
    let icon: String
    let title: String
    let message: String

    @EnvironmentObject private var app: AppState

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(Theme.brandGradient)
            Text(title)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.white)
            Text(app.t(.comingSoon))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.black)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Theme.gold))
            Text(message)
                .font(.system(size: 14))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.gray)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}

struct CreatePlaceholderView: View {
    @EnvironmentObject private var app: AppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ComingSoonView(icon: "video.badge.plus",
                           title: app.t(.createTitle),
                           message: app.t(.comingCreate))
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .padding(.trailing, 8)
        }
        .background(Color.black.ignoresSafeArea())
    }
}
