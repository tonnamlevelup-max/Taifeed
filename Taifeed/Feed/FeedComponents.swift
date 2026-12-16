import SwiftUI

// MARK: - Heart burst (double tap)

struct HeartBurstView: View {
    let angle: Double
    @State private var scale: CGFloat = 0.4
    @State private var opacity: Double = 1

    var body: some View {
        Image(systemName: "heart.fill")
            .font(.system(size: 96))
            .foregroundStyle(Theme.heartGradient)
            .shadow(color: Theme.heart.opacity(0.5), radius: 12)
            .rotationEffect(.degrees(angle))
            .scaleEffect(scale)
            .opacity(opacity)
            .task {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    scale = 1.1
                }
                try? await Task.sleep(nanoseconds: 450_000_000)
                withAnimation(.easeOut(duration: 0.3)) {
                    opacity = 0
                    scale = 1.5
                }
            }
    }
}

// MARK: - Caption with #hashtags and @mentions

struct CaptionView: View {
    let caption: String
    @Binding var expanded: Bool
    @EnvironmentObject private var app: AppState

    private var isLong: Bool {
        caption.count > 60
    }

    private var styled: Text {
        var result = Text("")
        let tokens = caption.split(separator: " ", omittingEmptySubsequences: true).map { String($0) }
        for (i, token) in tokens.enumerated() {
            let piece = (i > 0 ? " " : "") + token
            if token.hasPrefix("#") || token.hasPrefix("@") {
                result = result + Text(piece).bold()
            } else {
                result = result + Text(piece)
            }
        }
        return result
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            styled
                .font(.system(size: 15))
                .foregroundStyle(Color.white)
                .lineLimit(expanded ? nil : 2)
            if isLong {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        expanded.toggle()
                    }
                } label: {
                    Text(app.t(expanded ? .less : .more))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.7))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Scrolling music title

private struct MarqueeTextWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

struct MarqueeText: View {
    let text: String

    @State private var textWidth: CGFloat = 0
    @State private var boxWidth: CGFloat = 0
    @State private var phase: CGFloat = 0

    private let gap: CGFloat = 40

    private var needsScroll: Bool {
        boxWidth > 0 && textWidth > boxWidth
    }

    private var label: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .lineLimit(1)
            .fixedSize()
    }

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: gap) {
                label
                    .background(
                        GeometryReader { proxy in
                            Color.clear.preference(key: MarqueeTextWidthKey.self, value: proxy.size.width)
                        }
                    )
                if needsScroll {
                    label
                }
            }
            .offset(x: needsScroll ? -phase : 0)
            .frame(width: geo.size.width, alignment: .leading)
            .clipped()
            .onAppear { boxWidth = geo.size.width }
            .onChange(of: geo.size.width) { boxWidth = geo.size.width }
            .onPreferenceChange(MarqueeTextWidthKey.self) { value in
                textWidth = value
            }
        }
        .frame(height: 18)
        .task(id: needsScroll) {
            await runScroll()
        }
    }

    private func runScroll() async {
        phase = 0
        if !needsScroll { return }
        let distance = textWidth + gap
        let duration = Double(distance) / 28.0
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        withAnimation(.linear(duration: duration).repeatForever(autoreverses: false)) {
            phase = distance
        }
    }
}

// MARK: - Spinning record

struct SpinningDisc: View {
    let isSpinning: Bool

    private var disc: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(white: 0.22), Color.black], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle()
                .stroke(Color(white: 0.35), lineWidth: 1)
            Circle()
                .fill(Theme.brandGradient)
                .frame(width: 24, height: 24)
            Image(systemName: "music.note")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.black)
        }
        .frame(width: 44, height: 44)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !isSpinning)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let turn = t.truncatingRemainder(dividingBy: 6.0) / 6.0
            disc.rotationEffect(.degrees(turn * 360.0))
        }
        .frame(width: 44, height: 44)
    }
}

// MARK: - Right-hand action rail

struct RailLabel: View {
    let icon: String
    let color: Color
    let count: String
    let bounceValue: Bool

    var body: some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundStyle(color)
                .symbolEffect(.bounce, value: bounceValue)
                .frame(height: 34)
            Text(count)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.white)
        }
        .frame(width: 56)
        .contentShape(Rectangle())
    }
}

struct ActionRail: View {
    let video: VideoItem
    let creator: Creator
    let isCurrent: Bool

    @EnvironmentObject private var app: AppState

    var body: some View {
        VStack(spacing: 18) {
            avatarButton
            likeButton
            commentButton
            saveButton
            shareButton
            SpinningDisc(isSpinning: isCurrent)
        }
        .frame(width: 56)
    }

    private var avatarButton: some View {
        ZStack(alignment: .bottom) {
            Button {
                app.activeProfileCreator = creator
            } label: {
                AvatarView(name: creator.displayName, seed: creator.avatarSeed, size: 48)
            }
            .buttonStyle(.plain)

            if !app.isFollowing(creator) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        app.toggleFollow(creator)
                    }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(Color.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Theme.coral))
                }
                .buttonStyle(.plain)
                .offset(y: 10)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(height: 58, alignment: .top)
    }

    private var likeButton: some View {
        let liked = app.isLiked(video)
        return Button {
            app.toggleLike(video)
        } label: {
            RailLabel(icon: liked ? "heart.fill" : "heart",
                      color: liked ? Theme.heart : Color.white,
                      count: Format.compact(app.likeCount(video)),
                      bounceValue: liked)
        }
        .buttonStyle(.plain)
    }

    private var commentButton: some View {
        Button {
            app.activeCommentsVideo = video
        } label: {
            RailLabel(icon: "bubble.right.fill",
                      color: Color.white,
                      count: Format.compact(app.commentCount(video)),
                      bounceValue: false)
        }
        .buttonStyle(.plain)
    }

    private var saveButton: some View {
        let saved = app.isSaved(video)
        return Button {
            app.toggleSave(video)
        } label: {
            RailLabel(icon: saved ? "bookmark.fill" : "bookmark",
                      color: saved ? Theme.gold : Color.white,
                      count: Format.compact(app.saveCount(video)),
                      bounceValue: saved)
        }
        .buttonStyle(.plain)
    }

    private var shareButton: some View {
        ShareLink(item: video.videoURL, message: Text(video.caption)) {
            RailLabel(icon: "arrowshape.turn.up.right.fill",
                      color: Color.white,
                      count: Format.compact(video.shares),
                      bounceValue: false)
        }
        .buttonStyle(.plain)
    }
}
