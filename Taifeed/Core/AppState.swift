import SwiftUI
import Combine

/// App-wide state. In phase 1 everything is stored locally in UserDefaults;
/// phase 2 swaps these methods to talk to Supabase.
final class AppState: ObservableObject {
    private enum Keys {
        static let language = "taifeed.language"
        static let liked = "taifeed.liked"
        static let saved = "taifeed.saved"
        static let followed = "taifeed.followed"
        static let profile = "taifeed.profile"
    }

    private let defaults = UserDefaults.standard

    @Published var language: AppLanguage {
        didSet { defaults.set(language.rawValue, forKey: Keys.language) }
    }
    @Published var likedIDs: Set<String> {
        didSet { defaults.set(Array(likedIDs), forKey: Keys.liked) }
    }
    @Published var savedIDs: Set<String> {
        didSet { defaults.set(Array(savedIDs), forKey: Keys.saved) }
    }
    @Published var followedIDs: Set<String> {
        didSet { defaults.set(Array(followedIDs), forKey: Keys.followed) }
    }
    @Published var myProfile: UserProfile {
        didSet {
            if let data = try? JSONEncoder().encode(myProfile) {
                defaults.set(data, forKey: Keys.profile)
            }
        }
    }
    @Published var commentsByVideo: [String: [Comment]] = [:]
    @Published var activeCommentsVideo: VideoItem? = nil
    @Published var activeProfileCreator: Creator? = nil

    init() {
        let d = UserDefaults.standard
        language = AppLanguage(rawValue: d.string(forKey: Keys.language) ?? "") ?? .en
        likedIDs = Set(d.stringArray(forKey: Keys.liked) ?? [])
        savedIDs = Set(d.stringArray(forKey: Keys.saved) ?? [])
        if let stored = d.stringArray(forKey: Keys.followed) {
            followedIDs = Set(stored)
        } else {
            followedIDs = SampleData.initialFollowed
        }
        if let data = d.data(forKey: Keys.profile),
           let decoded = try? JSONDecoder().decode(UserProfile.self, from: data) {
            myProfile = decoded
        } else {
            myProfile = UserProfile.defaultProfile
        }
        for video in SampleData.videos {
            commentsByVideo[video.id] = SampleData.comments(for: video)
        }
    }

    // MARK: Text

    func t(_ s: S) -> String {
        s.text(language)
    }

    // MARK: Likes / saves / follows

    func isLiked(_ video: VideoItem) -> Bool {
        likedIDs.contains(video.id)
    }

    func likeCount(_ video: VideoItem) -> Int {
        video.likes + (likedIDs.contains(video.id) ? 1 : 0)
    }

    func toggleLike(_ video: VideoItem) {
        if likedIDs.contains(video.id) {
            likedIDs.remove(video.id)
        } else {
            likedIDs.insert(video.id)
        }
    }

    func likeIfNeeded(_ video: VideoItem) {
        if !likedIDs.contains(video.id) {
            likedIDs.insert(video.id)
        }
    }

    func isSaved(_ video: VideoItem) -> Bool {
        savedIDs.contains(video.id)
    }

    func saveCount(_ video: VideoItem) -> Int {
        video.saves + (savedIDs.contains(video.id) ? 1 : 0)
    }

    func toggleSave(_ video: VideoItem) {
        if savedIDs.contains(video.id) {
            savedIDs.remove(video.id)
        } else {
            savedIDs.insert(video.id)
        }
    }

    func isFollowing(_ creator: Creator) -> Bool {
        followedIDs.contains(creator.id)
    }

    func toggleFollow(_ creator: Creator) {
        if followedIDs.contains(creator.id) {
            followedIDs.remove(creator.id)
        } else {
            followedIDs.insert(creator.id)
        }
    }

    // MARK: Comments

    func comments(for videoID: String) -> [Comment] {
        commentsByVideo[videoID] ?? []
    }

    func commentCount(_ video: VideoItem) -> Int {
        commentsByVideo[video.id]?.count ?? 0
    }

    func addComment(videoID: String, text: String, parentID: String?) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return }
        let comment = Comment(id: UUID().uuidString,
                              videoID: videoID,
                              authorName: myProfile.displayName,
                              authorSeed: myProfile.avatarSeed,
                              text: trimmed,
                              likes: 0,
                              isLiked: false,
                              parentID: parentID,
                              createdAt: Date())
        var list = commentsByVideo[videoID] ?? []
        if parentID == nil {
            list.insert(comment, at: 0)
        } else {
            list.append(comment)
        }
        commentsByVideo[videoID] = list
    }

    func toggleCommentLike(videoID: String, commentID: String) {
        guard var list = commentsByVideo[videoID],
              let index = list.firstIndex(where: { $0.id == commentID }) else { return }
        list[index].isLiked.toggle()
        list[index].likes += list[index].isLiked ? 1 : -1
        commentsByVideo[videoID] = list
    }

    // MARK: Own profile

    var myProfileData: ProfileData {
        ProfileData(displayName: myProfile.displayName,
                    username: myProfile.username,
                    bio: myProfile.bio,
                    avatarSeed: myProfile.avatarSeed,
                    following: followedIDs.count,
                    followers: 128,
                    likes: 2_340)
    }
}
