import SwiftUI

/// Home tab: Following / For You switcher on top of the pager.
struct FeedContainerView: View {
    let isActive: Bool
    let onSearch: () -> Void

    @EnvironmentObject private var app: AppState
    @State private var tab: FeedTab = .forYou

    enum FeedTab {
        case following
        case forYou
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            content
            LinearGradient(colors: [Color.black.opacity(0.35), Color.clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 110)
                .ignoresSafeArea(edges: .top)
                .allowsHitTesting(false)
            topBar
        }
    }

    @ViewBuilder
    private var content: some View {
        if tab == .forYou {
            FeedPager(videos: SampleData.videos, isActive: isActive)
                .id("forYou")
        } else {
            followingContent
        }
    }

    @ViewBuilder
    private var followingContent: some View {
        let list = SampleData.videos.filter { app.followedIDs.contains($0.creatorID) }
        if list.isEmpty {
            VStack(spacing: 10) {
                Image(systemName: "person.2")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.brandGradient)
                Text(app.t(.followingEmptyTitle))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.white)
                Text(app.t(.followingEmptyBody))
                    .font(.system(size: 14))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.gray)
                    .padding(.horizontal, 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            FeedPager(videos: list, isActive: isActive)
                .id("following")
        }
    }

    private var topBar: some View {
        HStack {
            LogoMark(size: 26)
                .frame(width: 44, alignment: .leading)
            Spacer()
            HStack(spacing: 22) {
                tabButton(.following, .following)
                tabButton(.forYou, .forYou)
            }
            Spacer()
            Button(action: onSearch) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 44, alignment: .trailing)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .shadow(color: Color.black.opacity(0.4), radius: 3, x: 0, y: 1)
    }

    private func tabButton(_ target: FeedTab, _ title: S) -> some View {
        let selected = (tab == target)
        return Button {
            tab = target
        } label: {
            VStack(spacing: 4) {
                Text(app.t(title))
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(selected ? Color.white : Color.white.opacity(0.6))
                Capsule()
                    .fill(Color.white)
                    .frame(width: 24, height: 2.5)
                    .opacity(selected ? 1 : 0)
            }
        }
        .buttonStyle(.plain)
    }
}
