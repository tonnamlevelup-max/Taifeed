import Foundation

/// Phase 1 demo content. Replaced by Supabase data in phase 2.
/// The clips come from Google's public sample-video bucket; swap the URLs below for any .mp4 you like.
enum SampleData {
    static let creators: [Creator] = [
        Creator(id: "c1", displayName: "Mali Sunset", username: "mali.sunset", bio: "Chasing golden hours ☀️", avatarSeed: 0, followers: 1_240_000, following: 213, totalLikes: 18_400_000),
        Creator(id: "c2", displayName: "Chef Ploy", username: "chefploy", bio: "Street food, but make it fancy 🍜", avatarSeed: 4, followers: 842_000, following: 96, totalLikes: 9_700_000),
        Creator(id: "c3", displayName: "Kru Beam", username: "kru.beam", bio: "Learn Thai in 60 seconds • ภาษาไทยง่ายนิดเดียว", avatarSeed: 1, followers: 530_000, following: 41, totalLikes: 6_100_000),
        Creator(id: "c4", displayName: "Tonkla Beats", username: "tonkla.beats", bio: "Producer • Lo-fi & luk thung remixes 🎧", avatarSeed: 2, followers: 310_000, following: 150, totalLikes: 4_300_000),
        Creator(id: "c5", displayName: "Pim Travels", username: "pimtravels", bio: "77 provinces and counting 🧳", avatarSeed: 3, followers: 975_000, following: 322, totalLikes: 12_800_000),
        Creator(id: "c6", displayName: "Jay Cars", username: "jaycars", bio: "Cars, bikes & weekend drives 🚗", avatarSeed: 5, followers: 220_000, following: 88, totalLikes: 2_900_000),
        Creator(id: "c7", displayName: "Aunt Noi", username: "auntnoi", bio: "Grandma-approved recipes 🍚", avatarSeed: 4, followers: 1_900_000, following: 12, totalLikes: 25_600_000),
        Creator(id: "c8", displayName: "Dev Dao", username: "devdao", bio: "Coding in public — SwiftUI daily ✨", avatarSeed: 1, followers: 142_000, following: 401, totalLikes: 1_800_000)
    ]

    static let initialFollowed: Set<String> = ["c1", "c3", "c5"]

    private static let base = "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/"

    private static func makeVideo(id: String, creator: String, file: String, caption: String, music: String,
                                  likes: Int, shares: Int, saves: Int, views: Int) -> VideoItem {
        VideoItem(id: id,
                  creatorID: creator,
                  caption: caption,
                  musicTitle: music,
                  videoURL: URL(string: base + file + ".mp4")!,
                  posterURL: URL(string: base + "images/" + file + ".jpg"),
                  likes: likes,
                  shares: shares,
                  saves: saves,
                  views: views)
    }

    static let videos: [VideoItem] = [
        makeVideo(id: "v1", creator: "c1", file: "ForBiggerBlazes",
                  caption: "Golden hour never misses ☀️ #sunset #bangkok #taifeed with @pimtravels",
                  music: "Original sound - mali.sunset", likes: 128_400, shares: 3_200, saves: 9_800, views: 1_450_000),
        makeVideo(id: "v2", creator: "c5", file: "ForBiggerEscapes",
                  caption: "Weekend escape — which province next? 🧳 #travel #thailand #เที่ยวไทย",
                  music: "Island Breeze - Tonkla Beats", likes: 86_900, shares: 2_100, saves: 15_300, views: 980_000),
        makeVideo(id: "v3", creator: "c2", file: "ForBiggerFun",
                  caption: "Street noodles, 3 ways 🍜 Which one would you pick? #streetfood #ก๋วยเตี๋ยว #foodie @auntnoi",
                  music: "Original sound - chefploy", likes: 54_200, shares: 1_400, saves: 22_000, views: 620_000),
        makeVideo(id: "v4", creator: "c6", file: "ForBiggerJoyrides",
                  caption: "Sunday drive, windows down 🚗💨 #cars #roadtrip #weekend",
                  music: "Night Drive - Tonkla Beats", likes: 23_800, shares: 640, saves: 1_900, views: 310_000),
        makeVideo(id: "v5", creator: "c4", file: "ForBiggerMeltdowns",
                  caption: "When the beat finally drops 🎧 #lofi #producer #beats @devdao",
                  music: "Beat Drop (Lo-fi Mix) - Tonkla Beats", likes: 41_600, shares: 1_900, saves: 6_200, views: 450_000),
        makeVideo(id: "v6", creator: "c3", file: "BigBuckBunny",
                  caption: "ภาษาไทยใน 60 วินาที: คำว่า “สบายดี” ใช้ยังไง? #learnthai #ภาษาไทย #kru",
                  music: "Original sound - kru.beam", likes: 67_300, shares: 4_800, saves: 31_000, views: 760_000),
        makeVideo(id: "v7", creator: "c8", file: "ElephantsDream",
                  caption: "Day 42 of building in SwiftUI — this animation took me 3 hours ✨ #swiftui #coding #buildinpublic",
                  music: "Focus Flow - Lo-fi Beats", likes: 19_100, shares: 870, saves: 7_400, views: 210_000),
        makeVideo(id: "v8", creator: "c7", file: "Sintel",
                  caption: "Grandma's secret: always toast the rice first 🍚 #homecooking #recipe #อาหารไทย @chefploy",
                  music: "Original sound - auntnoi", likes: 212_000, shares: 12_400, saves: 88_000, views: 2_600_000),
        makeVideo(id: "v9", creator: "c5", file: "TearsOfSteel",
                  caption: "Sci-fi night vibes 🤖 #scifi #nightout #bangkoknights",
                  music: "Neon City - Tonkla Beats", likes: 33_500, shares: 1_100, saves: 4_100, views: 390_000)
    ]

    static func creator(for video: VideoItem) -> Creator {
        creators.first(where: { $0.id == video.creatorID }) ?? creators[0]
    }

    static func videos(of creatorID: String) -> [VideoItem] {
        videos.filter { $0.creatorID == creatorID }
    }

    /// Placeholder "my videos" for the own-profile grid until posting exists (phase 3).
    static var myVideos: [VideoItem] {
        Array(videos.prefix(6))
    }

    private static let commentPool: [(name: String, text: String)] = [
        ("Nok", "This is so good!! 😍"),
        ("Ben", "ดูจบแล้วยิ้มทั้งวันเลย"),
        ("Arm", "Underrated. Why is nobody talking about this?"),
        ("Fah", "ขอสูตรหน่อยค่ะ 🙏"),
        ("Max", "Saving this for later 🔖"),
        ("Ploy", "เพลงอะไรคะ ติดหูมาก"),
        ("Tan", "Okay I watched this five times."),
        ("Mild", "ชอบมากกก ทำอีกนะคะ"),
        ("Jack", "The algorithm brought me here and I'm staying."),
        ("Namtan", "สุดยอดไปเลยพี่")
    ]

    static func comments(for video: VideoItem) -> [Comment] {
        let index = videos.firstIndex(where: { $0.id == video.id }) ?? 0
        let now = Date()
        var result: [Comment] = []
        for i in 0..<4 {
            let entry = commentPool[(index * 3 + i) % commentPool.count]
            let minutes = Double(8 + i * 47 + index * 5)
            let comment = Comment(id: "\(video.id)-c\(i)",
                                  videoID: video.id,
                                  authorName: entry.name,
                                  authorSeed: index + i,
                                  text: entry.text,
                                  likes: 12 + i * 37,
                                  isLiked: false,
                                  parentID: nil,
                                  createdAt: now.addingTimeInterval(-minutes * 60))
            result.append(comment)
        }
        let replyEntry = commentPool[(index * 3 + 7) % commentPool.count]
        let reply = Comment(id: "\(video.id)-r0",
                            videoID: video.id,
                            authorName: replyEntry.name,
                            authorSeed: index + 5,
                            text: replyEntry.text,
                            likes: 3,
                            isLiked: false,
                            parentID: "\(video.id)-c0",
                            createdAt: now.addingTimeInterval(-3 * 60))
        result.append(reply)
        return result
    }
}
