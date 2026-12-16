import Foundation
import Combine

final class FeedViewModel: ObservableObject {
    let videos: [VideoItem]
    @Published var currentID: String? = nil
    @Published private(set) var players: [String: VideoPlayerModel] = [:]

    private var suspended: Bool

    init(videos: [VideoItem], suspended: Bool) {
        self.videos = videos
        self.suspended = suspended
        self.currentID = videos.first?.id
        refreshWindow()
    }

    /// Keeps players for the previous clip, the current clip and the next two clips (preload),
    /// and releases everything else.
    func refreshWindow() {
        guard let current = currentID,
              let index = videos.firstIndex(where: { $0.id == current }) else { return }

        let lower = max(0, index - 1)
        let upper = min(videos.count - 1, index + 2)

        var wanted = Set<String>()
        for i in lower...upper {
            wanted.insert(videos[i].id)
        }

        var updated = players
        let stale = updated.keys.filter { !wanted.contains($0) }
        for key in stale {
            updated[key]?.setActive(false)
            updated.removeValue(forKey: key)
        }
        for i in lower...upper {
            let video = videos[i]
            if updated[video.id] == nil {
                let model = VideoPlayerModel(videoID: video.id, url: video.videoURL)
                model.setSuspended(suspended)
                updated[video.id] = model
            }
        }
        players = updated

        for (key, model) in updated {
            model.setActive(key == current)
        }
    }

    func setSuspended(_ value: Bool) {
        suspended = value
        for model in players.values {
            model.setSuspended(value)
        }
    }
}
