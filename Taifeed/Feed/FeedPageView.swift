import SwiftUI

struct HeartBurstItem: Identifiable {
    let id: UUID
    let point: CGPoint
    let angle: Double
}

/// One full-screen clip: video, gestures (tap = pause, double tap = like), caption and action rail.
struct FeedPageView: View {
    let video: VideoItem
    let model: VideoPlayerModel?
    let isCurrent: Bool

    @EnvironmentObject private var app: AppState
    @State private var hearts: [HeartBurstItem] = []
    @State private var captionExpanded = false

    var body: some View {
        let creator = SampleData.creator(for: video)
        ZStack {
            Color.black
            videoLayer
            bottomGradient
            gestureLayer
            heartsLayer
            infoOverlay(creator)
        }
        .clipped()
    }

    // MARK: Layers

    @ViewBuilder
    private var videoLayer: some View {
        if let model {
            VideoSurface(model: model, posterURL: video.posterURL)
        } else {
            PosterImage(url: video.posterURL)
        }
    }

    private var bottomGradient: some View {
        LinearGradient(colors: [Color.clear, Color.black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
            .frame(height: 260)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .allowsHitTesting(false)
    }

    private var gestureLayer: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(tapGesture)
    }

    private var tapGesture: some Gesture {
        ExclusiveGesture(
            SpatialTapGesture(count: 2).onEnded { value in
                handleDoubleTap(at: value.location)
            },
            SpatialTapGesture(count: 1).onEnded { _ in
                model?.togglePause()
            }
        )
    }

    private var heartsLayer: some View {
        ZStack {
            ForEach(hearts) { heart in
                HeartBurstView(angle: heart.angle)
                    .position(heart.point)
            }
        }
        .allowsHitTesting(false)
    }

    private func infoOverlay(_ creator: Creator) -> some View {
        VStack {
            Spacer()
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("@\(creator.username)")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color.white)
                    CaptionView(caption: video.caption, expanded: $captionExpanded)
                    HStack(spacing: 6) {
                        Image(systemName: "music.note")
                            .font(.system(size: 12))
                        MarqueeText(text: video.musicTitle)
                    }
                    .foregroundStyle(Color.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                ActionRail(video: video, creator: creator, isCurrent: isCurrent)
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 14)
        }
        .shadow(color: Color.black.opacity(0.35), radius: 3, x: 0, y: 1)
    }

    // MARK: Actions

    private func handleDoubleTap(at point: CGPoint) {
        app.likeIfNeeded(video)
        let item = HeartBurstItem(id: UUID(), point: point, angle: Double.random(in: -25...25))
        hearts.append(item)
        let burstID = item.id
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 900_000_000)
            hearts.removeAll { $0.id == burstID }
        }
    }
}
