import Foundation

struct Creator: Identifiable, Hashable {
    let id: String
    let displayName: String
    let username: String
    let bio: String
    let avatarSeed: Int
    let followers: Int
    let following: Int
    let totalLikes: Int
}

struct VideoItem: Identifiable, Hashable {
    let id: String
    let creatorID: String
    let caption: String
    let musicTitle: String
    let videoURL: URL
    let posterURL: URL?
    let likes: Int
    let shares: Int
    let saves: Int
    let views: Int
}

struct Comment: Identifiable, Equatable {
    let id: String
    let videoID: String
    let authorName: String
    let authorSeed: Int
    var text: String
    var likes: Int
    var isLiked: Bool
    let parentID: String?
    let createdAt: Date
}

/// The signed-in user's own profile (stored locally in phase 1, moves to Supabase in phase 2).
/// New fields must always be read with decodeIfPresent so data saved by older versions still loads.
struct UserProfile: Codable, Equatable {
    var displayName: String
    var username: String
    var bio: String
    var avatarSeed: Int

    static let defaultProfile = UserProfile(displayName: "Taifeed User", username: "taifeed_user", bio: "", avatarSeed: 3)

    enum CodingKeys: String, CodingKey {
        case displayName
        case username
        case bio
        case avatarSeed
    }

    init(displayName: String, username: String, bio: String, avatarSeed: Int) {
        self.displayName = displayName
        self.username = username
        self.bio = bio
        self.avatarSeed = avatarSeed
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        displayName = try c.decodeIfPresent(String.self, forKey: .displayName) ?? "Taifeed User"
        username = try c.decodeIfPresent(String.self, forKey: .username) ?? "taifeed_user"
        bio = try c.decodeIfPresent(String.self, forKey: .bio) ?? ""
        avatarSeed = try c.decodeIfPresent(Int.self, forKey: .avatarSeed) ?? 3
    }
}

struct ProfileData {
    let displayName: String
    let username: String
    let bio: String
    let avatarSeed: Int
    let following: Int
    let followers: Int
    let likes: Int
}

extension ProfileData {
    init(creator: Creator) {
        self.init(displayName: creator.displayName,
                  username: creator.username,
                  bio: creator.bio,
                  avatarSeed: creator.avatarSeed,
                  following: creator.following,
                  followers: creator.followers,
                  likes: creator.totalLikes)
    }
}
