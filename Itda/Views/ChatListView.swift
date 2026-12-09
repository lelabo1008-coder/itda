import SwiftUI
import Foundation

// MARK: - 채팅 탭 (1:1 대화 목록)

struct ChatListView: View {
    @EnvironmentObject private var store: AppStore
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                ItdaBackground()

                if store.sortedConversations.isEmpty {
                    EmptyStateView(
                        icon: "bubble.left.and.bubble.right",
                        title: "아직 대화가 없어요",
                        message: "매칭 탭에서 마음에 드는 사람에게 좋아요를 보내보세요.",
                        actionTitle: "매칭하러 가기",
                        action: { store.selectedTab = .matching }
                    )
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 8) {
                            ForEach(store.sortedConversations) { conversation in
                                NavigationLink(value: ChatRoute(id: conversation.id)) {
                                    ConversationRow(conversation: conversation)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("채팅")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: ChatRoute.self) { route in
                ChatRoomView(conversationID: route.id)
            }
        }
        .onAppear { routePendingConversation() }
        .onChange(of: store.pendingConversationID) { _ in
            routePendingConversation()
        }
    }

    private func routePendingConversation() {
        guard let id = store.pendingConversationID else { return }
        store.markRead(conversationID: id)
        store.pendingConversationID = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            path.append(ChatRoute(id: id))
        }
    }
}

struct ConversationRow: View {
    let conversation: Conversation

    private var preview: String {
        guard let message = conversation.lastMessage else {
            return "먼저 인사를 건네보세요"
        }
        return message.isMine ? "나: \(message.text)" : message.text
    }

    private var timeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "a h:mm"
        return formatter.string(from: conversation.lastActivity)
    }

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(
                name: conversation.profile.name,
                colors: conversation.profile.colors,
                symbol: conversation.profile.symbol,
                size: 54
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(conversation.profile.name)
                        .font(.itdaHeadline(15))
                    Text("\(conversation.profile.age)")
                        .font(.itdaCaption(11))
                        .foregroundStyle(Color.secondary)
                    Spacer()
                    Text(timeText)
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                }
                Text(preview)
                    .font(.itdaBody(13))
                    .foregroundStyle(conversation.unreadCount > 0 ? Color.primary : Color.secondary)
                    .lineLimit(1)
            }

            if conversation.unreadCount > 0 {
                CountBadge(count: conversation.unreadCount)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(conversation.unreadCount > 0 ? ItdaTheme.coral.opacity(0.07) : Color(uiColor: .secondarySystemBackground))
        )
        .contentShape(Rectangle())
    }
}
