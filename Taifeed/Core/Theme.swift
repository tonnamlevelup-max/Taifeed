import SwiftUI

enum Theme {
    static let coral = Color(red: 1.0, green: 0.35, blue: 0.31)
    static let gold = Color(red: 1.0, green: 0.77, blue: 0.24)
    static let heart = Color(red: 1.0, green: 0.23, blue: 0.36)
    static let surface = Color(white: 0.09)

    static var brandGradient: LinearGradient {
        LinearGradient(colors: [coral, gold], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var heartGradient: LinearGradient {
        LinearGradient(colors: [coral, heart], startPoint: .top, endPoint: .bottom)
    }
}

enum AppConfig {
    /// The sample clips are landscape. Fill the screen so the demo feels like a vertical feed.
    /// Set to false to letterbox landscape clips instead.
    static let fillLandscapeVideos = true
}

enum Format {
    static func compact(_ n: Int) -> String {
        if n >= 1_000_000 { return trimmed(Double(n) / 1_000_000) + "M" }
        if n >= 1_000 { return trimmed(Double(n) / 1_000) + "K" }
        return String(n)
    }

    private static func trimmed(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        if rounded == rounded.rounded() {
            return String(Int(rounded))
        }
        return String(format: "%.1f", rounded)
    }

    static func timeAgo(_ date: Date, lang: AppLanguage) -> String {
        let seconds = max(0, Int(Date().timeIntervalSince(date)))
        if seconds < 60 { return S.justNow.text(lang) }
        let minutes = seconds / 60
        if minutes < 60 { return S.minutesAgo(minutes).text(lang) }
        let hours = minutes / 60
        if hours < 24 { return S.hoursAgo(hours).text(lang) }
        return S.daysAgo(hours / 24).text(lang)
    }
}

struct AvatarView: View {
    let name: String
    let seed: Int
    var size: CGFloat = 48

    private static let palettes: [[Color]] = [
        [Color(red: 1.0, green: 0.42, blue: 0.30), Color(red: 1.0, green: 0.74, blue: 0.25)],
        [Color(red: 0.20, green: 0.55, blue: 0.95), Color(red: 0.35, green: 0.85, blue: 0.90)],
        [Color(red: 0.60, green: 0.35, blue: 0.95), Color(red: 0.95, green: 0.45, blue: 0.75)],
        [Color(red: 0.15, green: 0.70, blue: 0.50), Color(red: 0.70, green: 0.90, blue: 0.35)],
        [Color(red: 0.90, green: 0.25, blue: 0.40), Color(red: 1.0, green: 0.55, blue: 0.40)],
        [Color(red: 0.25, green: 0.30, blue: 0.75), Color(red: 0.55, green: 0.55, blue: 1.0)]
    ]

    private var initial: String {
        String(name.trimmingCharacters(in: .whitespaces).prefix(1)).uppercased()
    }

    var body: some View {
        let colors = Self.palettes[abs(seed) % Self.palettes.count]
        ZStack {
            Circle().fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            Text(initial)
                .font(.system(size: size * 0.42, weight: .bold))
                .foregroundStyle(Color.white)
        }
        .frame(width: size, height: size)
        .overlay(Circle().stroke(Color.white.opacity(0.9), lineWidth: size > 60 ? 0 : 1.5))
    }
}

private struct DownTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Taifeed logo: a "T" whose stem is a play button pointing down the feed.
struct LogoMark: View {
    var size: CGFloat = 80

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
                .fill(Theme.brandGradient)
            RoundedRectangle(cornerRadius: size * 0.04, style: .continuous)
                .fill(Color.white)
                .frame(width: size * 0.56, height: size * 0.14)
                .offset(y: -size * 0.15)
            DownTriangle()
                .fill(Color.white)
                .frame(width: size * 0.36, height: size * 0.30)
                .offset(y: size * 0.12)
        }
        .frame(width: size, height: size)
    }
}

struct PosterImage: View {
    let url: URL?

    var body: some View {
        GeometryReader { geo in
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                default:
                    LinearGradient(colors: [Color(white: 0.13), Color(white: 0.04)], startPoint: .top, endPoint: .bottom)
                }
            }
        }
    }
}
