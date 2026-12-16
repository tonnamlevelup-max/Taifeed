import SwiftUI

struct CommentRow: View {
    let comment: Comment
    let lang: AppLanguage
    let onLike: () -> Void
    let onReply: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            AvatarView(name: comment.authorName, seed: comment.authorSeed, size: 34)
            VStack(alignment: .leading, spacing: 4) {
                Text(comment.authorName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.gray)
                Text(comment.text)
                    .font(.system(size: 15))
                    .foregroundStyle(Color.white)
                HStack(spacing: 16) {
                    Text(Format.timeAgo(comment.createdAt, lang: lang))
                    Button(action: onReply) {
                        Text(S.reply.text(lang))
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.plain)
                }
                .font(.system(size: 12))
                .foregroundStyle(Color.gray)
            }
            Spacer(minLength: 8)
            Button(action: onLike) {
                VStack(spacing: 2) {
                    Image(systemName: comment.isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundStyle(comment.isLiked ? Theme.heart : Color.gray)
                    Text(Format.compact(comment.likes))
                        .font(.system(size: 11))
                        .foregroundStyle(Color.gray)
                }
            }
            .buttonStyle(.plain)
        }
    }
}

/// Half-screen comments sheet (drag up for full screen). Replies and comment likes work locally in phase 1.
struct CommentsSheet: View {
    let video: VideoItem

    @EnvironmentObject private var app: AppState
    @State private var draft = ""
    @State private var replyTarget: Comment?
    @FocusState private var inputFocused: Bool

    private var all: [Comment] {
        app.comments(for: video.id)
    }

    private var topLevel: [Comment] {
        all.filter { $0.parentID == nil }
    }

    private func replies(for comment: Comment) -> [Comment] {
        all.filter { $0.parentID == comment.id }
    }

    private var canSend: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(app.t(.commentsTitle(all.count)))
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.white)
                .padding(.vertical, 14)
            Divider().overlay(Color.white.opacity(0.1))
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(topLevel) { comment in
                        VStack(alignment: .leading, spacing: 14) {
                            row(comment, indented: false)
                            ForEach(replies(for: comment)) { reply in
                                row(reply, indented: true)
                            }
                        }
                    }
                }
                .padding(16)
            }
            inputBar
        }
        .background(Color(white: 0.08).ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private func row(_ comment: Comment, indented: Bool) -> some View {
        CommentRow(comment: comment,
                   lang: app.language,
                   onLike: {
                       app.toggleCommentLike(videoID: video.id, commentID: comment.id)
                   },
                   onReply: {
                       replyTarget = comment
                       inputFocused = true
                   })
            .padding(.leading, indented ? 44 : 0)
    }

    private var inputBar: some View {
        VStack(spacing: 6) {
            if let target = replyTarget {
                HStack {
                    Text(app.t(.replyingTo(target.authorName)))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gray)
                    Spacer()
                    Button {
                        replyTarget = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.gray)
                    }
                    .buttonStyle(.plain)
                }
            }
            HStack(spacing: 10) {
                AvatarView(name: app.myProfile.displayName, seed: app.myProfile.avatarSeed, size: 32)
                TextField(app.t(.addComment), text: $draft)
                    .textFieldStyle(.plain)
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(Color.white.opacity(0.1)))
                    .focused($inputFocused)
                    .submitLabel(.send)
                    .onSubmit { send() }
                Button {
                    send()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(canSend ? Theme.coral : Color.gray)
                }
                .buttonStyle(.plain)
                .disabled(!canSend)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(white: 0.08))
        .overlay(alignment: .top) {
            Rectangle().fill(Color.white.opacity(0.08)).frame(height: 0.5)
        }
    }

    private func send() {
        if !canSend { return }
        var parentID: String? = nil
        if let target = replyTarget {
            parentID = target.parentID ?? target.id
        }
        app.addComment(videoID: video.id, text: draft, parentID: parentID)
        draft = ""
        replyTarget = nil
        inputFocused = false
    }
}
