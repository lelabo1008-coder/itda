import SwiftUI
import Foundation

// MARK: - 1:1 채팅방

struct ChatRoomView: View {
    @EnvironmentObject private var store: AppStore

    let conversationID: UUID

    @Environment(\.dismiss) private var dismiss
    @State private var input = ""
    @State private var showReportAlert = false
    @State private var showBlockAlert = false
    @State private var activeCall: CallSession?

    private var conversation: Conversation? {
        store.data.conversations.first(where: { $0.id == conversationID })
    }

    var body: some View {
        Group {
            if let conversation = conversation {
                chatBody(conversation)
            } else {
                EmptyStateView(
                    icon: "bubble.left",
                    title: "종료된 대화예요",
                    message: "차단했거나 삭제된 대화는 다시 볼 수 없어요."
                )
                .background(ItdaBackground())
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text(conversation?.profile.name ?? "채팅")
                        .font(.itdaHeadline(16))
                    Text(conversation.map { "\($0.profile.region) · \(String(format: "%.1fkm", $0.profile.distanceKm))" } ?? "")
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                }
            }
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    startCall(.voice)
                } label: {
                    Image(systemName: "phone.fill")
                        .font(.system(size: 15, weight: .semibold))
                }
                .accessibilityLabel("보이스톡")

                Button {
                    startCall(.video)
                } label: {
                    Image(systemName: "video.fill")
                        .font(.system(size: 15, weight: .semibold))
                }
                .accessibilityLabel("영상통화")

                Menu {
                    Button {
                        showReportAlert = true
                    } label: {
                        Label("신고하기", systemImage: "exclamationmark.bubble")
                    }
                    Button(role: .destructive) {
                        showBlockAlert = true
                    } label: {
                        Label("차단하기", systemImage: "hand.raised.slash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.primary)
                }
            }
        }
        .alert("신고하시겠어요?", isPresented: $showReportAlert) {
            Button("취소", role: .cancel) { }
            Button("신고하기", role: .destructive) {
                store.report(conversationID: conversationID)
            }
        } message: {
            Text("신고 내용은 운영팀이 확인하고, 상대방에게는 알려지지 않아요.")
        }
        .alert("차단하시겠어요?", isPresented: $showBlockAlert) {
            Button("취소", role: .cancel) { }
            Button("차단하기", role: .destructive) {
                store.block(conversationID: conversationID)
                dismiss()
            }
        } message: {
            Text("차단하면 대화가 삭제되고, 서로에게 더 이상 노출되지 않아요.")
        }
        .onAppear {
            store.activeConversationID = conversationID
            store.markRead(conversationID: conversationID)
        }
        .onDisappear {
            if store.activeConversationID == conversationID {
                store.activeConversationID = nil
            }
        }
        .fullScreenCover(item: $activeCall) { session in
            CallView(profile: session.profile, kind: session.kind) { log in
                store.addCallLog(conversationID: conversationID, text: log)
            }
            .environmentObject(store)
        }
    }

    private func startCall(_ kind: CallKind) {
        guard let conversation = conversation else { return }
        Haptics.impact(.light)
        activeCall = CallSession(profile: conversation.profile, kind: kind)
    }

    private func chatBody(_ conversation: Conversation) -> some View {
        VStack(spacing: 0) {
            introBanner(conversation)

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        if conversation.messages.isEmpty {
                            Text("먼저 인사를 건네보세요 🙂")
                                .font(.itdaBody(13))
                                .foregroundStyle(Color.secondary)
                                .padding(.top, 30)
                        }
                        ForEach(conversation.messages) { message in
                            MessageBubble(
                                message: message,
                                peerName: conversation.profile.name,
                                peerColors: conversation.profile.colors,
                                peerSymbol: conversation.profile.symbol
                            )
                            .id(message.id)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                }
                .onChange(of: conversation.messages.count) { _ in
                    scrollToBottom(conversation, proxy: proxy)
                }
                .onAppear {
                    scrollToBottom(conversation, proxy: proxy, animated: false)
                }
            }

            composer
        }
        .background(ItdaBackground())
    }

    private var canSend: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func send() {
        let text = input
        input = ""
        store.sendMessage(conversationID: conversationID, text: text)
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("메시지를 입력하세요", text: $input, axis: .vertical)
                .lineLimit(1...4)
                .font(.itdaBody(15))
                .padding(.horizontal, 14)
                .padding(.vertical, 11)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(uiColor: .secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                )

            Button {
                send()
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.white)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(ItdaTheme.brandGradient))
                    .opacity(canSend ? 1.0 : 0.35)
            }
            .buttonStyle(.plain)
            .disabled(!canSend)
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(.ultraThinMaterial)
    }

    private func introBanner(_ conversation: Conversation) -> some View {
        HStack(spacing: 12) {
            AvatarView(
                name: conversation.profile.name,
                colors: conversation.profile.colors,
                symbol: conversation.profile.symbol,
                size: 42
            )
            VStack(alignment: .leading, spacing: 2) {
                Text("\(conversation.profile.name) 님과 매칭되었어요")
                    .font(.itdaHeadline(13))
                Text("대화는 상대방의 동의 없이 캡처·공유할 수 없어요.")
                    .font(.itdaCaption(10))
                    .foregroundStyle(Color.secondary)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ItdaTheme.coral.opacity(0.08))
        )
        .padding(.horizontal, 14)
        .padding(.top, 8)
    }

    private func scrollToBottom(_ conversation: Conversation, proxy: ScrollViewProxy, animated: Bool = true) {
        guard let last = conversation.messages.last else { return }
        if animated {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(last.id, anchor: .bottom)
            }
        } else {
            proxy.scrollTo(last.id, anchor: .bottom)
        }
    }
}

// MARK: - 말풍선

struct MessageBubble: View {
    let message: ChatMessage
    let peerName: String
    let peerColors: [String]
    let peerSymbol: String

    private var timeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "a h:mm"
        return formatter.string(from: message.date)
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.isMine {
                Spacer(minLength: 48)
            } else {
                AvatarView(name: peerName, colors: peerColors, symbol: peerSymbol, size: 28)
            }

            VStack(alignment: message.isMine ? .trailing : .leading, spacing: 3) {
                Text(message.text)
                    .font(.itdaBody(15))
                    .foregroundStyle(message.isMine ? Color.white : Color.primary)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                message.isMine
                                    ? AnyShapeStyle(ItdaTheme.brandGradient)
                                    : AnyShapeStyle(Color(uiColor: .secondarySystemBackground))
                            )
                    )

                Text(timeText)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(Color.secondary.opacity(0.7))
            }

            if !message.isMine {
                Spacer(minLength: 48)
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)
    }
}
