import SwiftUI
import Foundation

// MARK: - 오픈채팅 탭

struct OpenChatListView: View {
    @EnvironmentObject private var store: AppStore

    @State private var selectedTopic = "전체"
    @State private var showCreate = false

    private let topics = ["전체", "지역", "직장", "맛집", "운동", "음악", "게임", "취미"]

    private var filteredRooms: [OpenRoom] {
        if selectedTopic == "전체" {
            return store.data.rooms
        }
        return store.data.rooms.filter { $0.topic == selectedTopic }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ItdaBackground()

                VStack(spacing: 10) {
                    topicBar

                    if filteredRooms.isEmpty {
                        EmptyStateView(
                            icon: "person.2",
                            title: "아직 방이 없어요",
                            message: "첫 번째 오픈채팅방을 만들어 보세요.",
                            actionTitle: "방 만들기",
                            action: { showCreate = true }
                        )
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 10) {
                                ForEach(filteredRooms) { room in
                                    NavigationLink(value: RoomRoute(id: room.id)) {
                                        RoomRow(room: room)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationTitle("오픈채팅")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreate = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(ItdaTheme.coral)
                    }
                }
            }
            .navigationDestination(for: RoomRoute.self) { route in
                RoomChatView(roomID: route.id)
            }
            .sheet(isPresented: $showCreate) {
                CreateRoomView()
            }
        }
    }

    private var topicBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(topics, id: \.self) { topic in
                    ChipView(text: topic, selected: selectedTopic == topic, action: {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            selectedTopic = topic
                        }
                    })
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 2)
        }
    }
}

struct RoomRow: View {
    let room: OpenRoom

    private var preview: String {
        guard let message = room.lastMessage else {
            return "아직 대화가 없어요"
        }
        return "\(message.sender): \(message.text)"
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(ItdaTheme.brandGradient)
                    .frame(width: 54, height: 54)
                Image(systemName: topicSymbol(room.topic))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(room.title)
                        .font(.itdaHeadline(14))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                Text(preview)
                    .font(.itdaBody(12))
                    .foregroundStyle(Color.secondary)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(room.topic)
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(ItdaTheme.coral)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(ItdaTheme.coral.opacity(0.12)))
                    Text(room.region)
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                    Text("·")
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                    Image(systemName: "person.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(Color.secondary)
                    Text("\(room.memberCount)")
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
        .contentShape(Rectangle())
    }

    private func topicSymbol(_ topic: String) -> String {
        switch topic {
        case "지역": return "mappin.and.ellipse"
        case "직장": return "briefcase.fill"
        case "맛집": return "fork.knife"
        case "운동": return "figure.run"
        case "음악": return "music.note"
        case "게임": return "gamecontroller.fill"
        case "취미": return "paintpalette.fill"
        default: return "person.2.fill"
        }
    }
}
