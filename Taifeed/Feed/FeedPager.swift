import SwiftUI

/// Full-screen vertical pager: one clip per page, snaps page by page.
struct FeedPager: View {
    let videos: [VideoItem]
    let isActive: Bool

    @StateObject private var vm: FeedViewModel

    init(videos: [VideoItem], isActive: Bool) {
        self.videos = videos
        self.isActive = isActive
        _vm = StateObject(wrappedValue: FeedViewModel(videos: videos, suspended: !isActive))
    }

    var body: some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(videos) { video in
                        FeedPageView(video: video,
                                     model: vm.players[video.id],
                                     isCurrent: vm.currentID == video.id)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .id(video.id)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $vm.currentID)
        }
        .ignoresSafeArea(edges: .top)
        .onChange(of: vm.currentID) {
            vm.refreshWindow()
        }
        .onChange(of: isActive) {
            vm.setSuspended(!isActive)
        }
    }
}
