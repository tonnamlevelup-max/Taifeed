import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case en
    case th

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .en: return "English"
        case .th: return "ไทย"
        }
    }
}

/// Every user-facing string lives here as an enum case, so a duplicate key is a compile error
/// (not a runtime crash like a duplicated Dictionary literal key). English is the default language.
enum S {
    case forYou
    case following
    case tabHome
    case tabDiscover
    case tabInbox
    case tabProfile
    case followingEmptyTitle
    case followingEmptyBody
    case commentsTitle(Int)
    case addComment
    case replyingTo(String)
    case reply
    case cancel
    case save
    case close
    case comingSoon
    case comingDiscover
    case comingInbox
    case comingCreate
    case createTitle
    case editProfile
    case follow
    case followingState
    case statFollowing
    case statFollowers
    case statLikes
    case noBio
    case displayNameLabel
    case usernameLabel
    case bioLabel
    case settings
    case language
    case about
    case version(String)
    case more
    case less
    case justNow
    case minutesAgo(Int)
    case hoursAgo(Int)
    case daysAgo(Int)
    case noVideosYet
    case demoDataNote

    func text(_ lang: AppLanguage) -> String {
        let en = (lang == .en)
        switch self {
        case .forYou: return en ? "For You" : "สำหรับคุณ"
        case .following: return en ? "Following" : "กำลังติดตาม"
        case .tabHome: return en ? "Home" : "หน้าหลัก"
        case .tabDiscover: return en ? "Discover" : "ค้นหา"
        case .tabInbox: return en ? "Inbox" : "กล่องข้อความ"
        case .tabProfile: return en ? "Profile" : "โปรไฟล์"
        case .followingEmptyTitle: return en ? "No videos yet" : "ยังไม่มีวิดีโอ"
        case .followingEmptyBody:
            return en ? "Follow creators on For You and their videos will show up here."
                      : "กดติดตามครีเอเตอร์ในหน้าสำหรับคุณ แล้ววิดีโอของพวกเขาจะมาอยู่ที่นี่"
        case .commentsTitle(let n): return en ? "\(n) comments" : "\(n) ความคิดเห็น"
        case .addComment: return en ? "Add a comment…" : "เพิ่มความคิดเห็น…"
        case .replyingTo(let name): return en ? "Replying to \(name)" : "กำลังตอบกลับ \(name)"
        case .reply: return en ? "Reply" : "ตอบกลับ"
        case .cancel: return en ? "Cancel" : "ยกเลิก"
        case .save: return en ? "Save" : "บันทึก"
        case .close: return en ? "Close" : "ปิด"
        case .comingSoon: return en ? "Coming soon" : "เร็วๆ นี้"
        case .comingDiscover:
            return en ? "Search for users, hashtags and trending clips arrives in phase 4."
                      : "การค้นหาผู้ใช้ แฮชแท็ก และคลิปยอดนิยมจะมาในเฟส 4"
        case .comingInbox:
            return en ? "Notifications and private messages arrive in phase 4."
                      : "การแจ้งเตือนและข้อความส่วนตัวจะมาในเฟส 4"
        case .comingCreate:
            return en ? "Recording, editing and posting arrive in phase 3."
                      : "การอัดคลิป ตัดต่อ และโพสต์จะมาในเฟส 3"
        case .createTitle: return en ? "Create" : "สร้างคลิป"
        case .editProfile: return en ? "Edit profile" : "แก้ไขโปรไฟล์"
        case .follow: return en ? "Follow" : "ติดตาม"
        case .followingState: return en ? "Following" : "กำลังติดตาม"
        case .statFollowing: return en ? "Following" : "กำลังติดตาม"
        case .statFollowers: return en ? "Followers" : "ผู้ติดตาม"
        case .statLikes: return en ? "Likes" : "ไลก์"
        case .noBio: return en ? "No bio yet." : "ยังไม่มีประวัติย่อ"
        case .displayNameLabel: return en ? "Name" : "ชื่อ"
        case .usernameLabel: return en ? "Username" : "ชื่อผู้ใช้"
        case .bioLabel: return en ? "Bio" : "ประวัติย่อ"
        case .settings: return en ? "Settings" : "ตั้งค่า"
        case .language: return en ? "Language" : "ภาษา"
        case .about: return en ? "About" : "เกี่ยวกับ"
        case .version(let v): return en ? "Version \(v)" : "เวอร์ชัน \(v)"
        case .more: return en ? "more" : "เพิ่มเติม"
        case .less: return en ? "less" : "ย่อ"
        case .justNow: return en ? "now" : "ตอนนี้"
        case .minutesAgo(let n): return en ? "\(n)m" : "\(n) นาที"
        case .hoursAgo(let n): return en ? "\(n)h" : "\(n) ชม."
        case .daysAgo(let n): return en ? "\(n)d" : "\(n) วัน"
        case .noVideosYet: return en ? "No videos yet" : "ยังไม่มีวิดีโอ"
        case .demoDataNote:
            return en ? "Sample clips for now — your own posts arrive in phase 3."
                      : "ตอนนี้เป็นคลิปตัวอย่าง — โพสต์ของคุณเองจะมาในเฟส 3"
        }
    }
}
