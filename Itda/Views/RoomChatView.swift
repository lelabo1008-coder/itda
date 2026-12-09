import SwiftUI
import Foundation

// MARK: - 오픈채팅방

struct RoomChatView: View {
    @EnvironmentObject private var store: AppStore

    let roomID: UUID

    @Environment(\.dismiss) private var dismiss
    @State private var input = ""
    @State private var showLeaveAlert = false
    @State private var showReportAlert = false

    private var room: OpenRoom? {
        store.room(id: roomID)
    }

    var body: some View {
        Group {
            if let room = room {
                roomBody(room)
            } else {
                EmptyStateView(
                    icon: "person.2.slash",
                    title: "나간 채팅방이에요",
                    message: "목록에서 다시 들어갈 수 있어요."
                )
                .background(ItdaBackground())
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 1) {
                    Text(room?.title ?? "오픈채팅")
                        .font(.itdaHeadline(15))
                        .lineLimit(1)
                    Text(room.map { "\($0.region) · \($0.memberCount)명 참여 중" } ?? "")
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showReportAlert = true
                    } label: {
                        Label("신고하기", systemImage: "exclamationmark.bubble")
                    }
                    Button(role: .destructive) {
                        showLeaveAlert = true
                    } label: {
                        Label("방 나가기", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.primary)
                }
            }
        }
        .alert("이 방을 떠날까요?", isPresented: $showLeaveAlert) {
            Button("취소", role: .cancel) { }
            Button("나가기", role: .destructive) {
                dismiss()
                store.leaveRoom(roomID)
            }
        } message: {
            Text("나가면 이 방의 대화가 목록에서 사라져요.")
        }
        .alert("신고하시겠어요?", isPresented: $showReportAlert) {
            Button("취소", role: .cancel) { }
            Button("신고하기", role: .destructive) {
                store.reportRoom(roomID)
            }
        } message: {
            Text("운영팀이 방의 대화를 확인하고 조치해요.")
        }
    }

    private func roomBody(_ room: OpenRoom) -> some View {
        VStack(spacing: 0) {
            roomIntro(room)

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        ForEach(room.messages) { message in
                            RoomMessageBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                }
                .onChange(of: room.messages.count) { _ in
                    guard let last = room.messages.last else { return }
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
                .onAppear {
                    guard let last = room.messages.last else { return }
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }

            composer
        }
        .background(ItdaBackground())
    }

    private var canSend: Bool {
        !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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

            Button {
                let text = input
                input = ""
                store.sendRoomMessage(roomID: roomID, text: text)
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
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    private func roomIntro(_ room: OpenRoom) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(room.summary)
                .font(.itdaBody(12))
                .foregroundStyle(Color.secondary)
                .lineLimit(2)
            HStack(spacing: 6) {
                Image(systemName: "person.fill")
                    .font(.system(size: 9))
                Text("\(room.memberCount)명 참여 중")
                    .font(.itdaCaption(10))
                Text("·")
                Text("방장 \(room.host)")
                    .font(.itdaCaption(10))
            }
            .foregroundStyle(ItdaTheme.coral)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(ItdaTheme.coral.opacity(0.07))
    }
}

struct RoomMessageBubble: View {
    let message: RoomMessage

    private var timeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "a h:mm"
        return formatter.string(from: message.date)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if message.isMine {
                Spacer(minLength: 50)
            } else {
                AvatarView(
                    name: message.sender,
                    colors: ["8C7CF0", "C3B8FF"],
                    symbol: "person.fill",
                    size: 30
                )
            }

            VStack(alignment: message.isMine ? .trailing : .leading, spacing: 3) {
                if !message.isMine {
                    Text(message.sender)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.secondary)
                }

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
                Spacer(minLength: 50)
            }
        }
        .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)
    }
}
