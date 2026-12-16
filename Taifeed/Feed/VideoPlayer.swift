import SwiftUI
import AVFoundation
import Combine

/// Owns one AVPlayer for one clip. Created by FeedViewModel only for the clips near the
/// current one, so videos before/after the visible page are preloaded while memory stays small.
final class VideoPlayerModel: ObservableObject {
    let videoID: String
    let player: AVPlayer

    @Published private(set) var hasStartedPlaying = false
    @Published private(set) var isLandscape = false
    @Published private(set) var isBuffering = false
    @Published private(set) var userPaused = false

    private var isActive = false
    private var suspended = false
    private var cancellables = Set<AnyCancellable>()

    init(videoID: String, url: URL) {
        self.videoID = videoID
        let item = AVPlayerItem(url: url)
        item.preferredForwardBufferDuration = 6
        let newPlayer = AVPlayer(playerItem: item)
        newPlayer.actionAtItemEnd = .none
        self.player = newPlayer
        observe(item: item)
    }

    deinit {
        player.pause()
        player.replaceCurrentItem(with: nil)
    }

    var gravity: AVLayerVideoGravity {
        if isLandscape && !AppConfig.fillLandscapeVideos {
            return .resizeAspect
        }
        return .resizeAspectFill
    }

    // MARK: Observation

    private func observe(item: AVPlayerItem) {
        NotificationCenter.default
            .publisher(for: .AVPlayerItemDidPlayToEndTime, object: item)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.loopFromStart()
            }
            .store(in: &cancellables)

        item.publisher(for: \.presentationSize)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] size in
                self?.handleSize(size)
            }
            .store(in: &cancellables)

        player.publisher(for: \.timeControlStatus)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] status in
                self?.handleStatus(status)
            }
            .store(in: &cancellables)
    }

    private func handleSize(_ size: CGSize) {
        let landscape = size.height > 0 && size.width > size.height
        if landscape != isLandscape {
            isLandscape = landscape
        }
    }

    private func handleStatus(_ status: AVPlayer.TimeControlStatus) {
        if status == .playing && !hasStartedPlaying {
            hasStartedPlaying = true
        }
        let waiting = (status == .waitingToPlayAtSpecifiedRate)
        let shouldShow = waiting && isActive && !userPaused
        if shouldShow != isBuffering {
            isBuffering = shouldShow
        }
    }

    // MARK: Control

    private var shouldPlay: Bool {
        isActive && !suspended && !userPaused
    }

    private func applyPlayback() {
        if shouldPlay {
            player.play()
        } else {
            player.pause()
        }
    }

    private func loopFromStart() {
        player.seek(to: CMTime.zero)
        if shouldPlay {
            player.play()
        }
    }

    func setActive(_ active: Bool) {
        if active == isActive { return }
        isActive = active
        if active {
            userPaused = false
        } else {
            player.pause()
            player.seek(to: CMTime.zero)
            isBuffering = false
        }
        applyPlayback()
    }

    func setSuspended(_ value: Bool) {
        if value == suspended { return }
        suspended = value
        applyPlayback()
    }

    func togglePause() {
        userPaused.toggle()
        applyPlayback()
    }
}

// MARK: - UIKit bridge

final class PlayerContainerView: UIView {
    override class var layerClass: AnyClass {
        AVPlayerLayer.self
    }

    var playerLayer: AVPlayerLayer {
        // layerClass guarantees this cast
        return layer as! AVPlayerLayer
    }
}

struct PlayerSurface: UIViewRepresentable {
    let player: AVPlayer
    let gravity: AVLayerVideoGravity

    func makeUIView(context: Context) -> PlayerContainerView {
        let view = PlayerContainerView()
        view.backgroundColor = .clear
        view.playerLayer.player = player
        view.playerLayer.videoGravity = gravity
        return view
    }

    func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        if uiView.playerLayer.player !== player {
            uiView.playerLayer.player = player
        }
        uiView.playerLayer.videoGravity = gravity
    }
}

/// Poster frame + video + pause icon + buffering spinner for one page.
struct VideoSurface: View {
    @ObservedObject var model: VideoPlayerModel
    let posterURL: URL?

    var body: some View {
        ZStack {
            if !model.hasStartedPlaying {
                PosterImage(url: posterURL)
            }
            PlayerSurface(player: model.player, gravity: model.gravity)
            if model.userPaused {
                Image(systemName: "play.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Color.white.opacity(0.85))
                    .shadow(radius: 8)
                    .transition(.opacity)
            }
            if model.isBuffering {
                ProgressView()
                    .tint(Color.white)
            }
        }
        .animation(.easeInOut(duration: 0.15), value: model.userPaused)
    }
}
