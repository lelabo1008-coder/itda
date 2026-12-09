import SwiftUI

// MARK: - 새 오픈채팅방

struct CreateRoomView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var topic = "지역"
    @State private var region = ""
    @State private var summary = ""

    private let topics = ["지역", "직장", "맛집", "운동", "음악", "게임", "취미"]

    private var canCreate: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ItdaBackground()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("방 이름").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            RoundedField(placeholder: "예: 창원 밤 러닝 모임", text: $title)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("주제").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 68), spacing: 8)], alignment: .leading, spacing: 8) {
                                ForEach(topics, id: \.self) { item in
                                    ChipView(text: item, selected: topic == item, action: {
                                        topic = item
                                    })
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("지역").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            RoundedField(placeholder: "예: 경남 창원시 (비우면 전국)", text: $region)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("소개").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            TextField("어떤 방인지 한 줄로 소개해 주세요", text: $summary, axis: .vertical)
                                .lineLimit(2...4)
                                .font(.itdaBody(15))
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color(uiColor: .secondarySystemBackground))
                                )
                        }

                        Text("오픈채팅방에서는 서로의 실명·연락처를 요구할 수 없어요. 불편한 대화는 바로 신고해 주세요.")
                            .font(.itdaCaption(11))
                            .foregroundStyle(Color.secondary)
                            .lineSpacing(2)

                        PrimaryButton(title: "방 만들기", systemImage: "plus.bubble.fill", enabled: canCreate) {
                            create()
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("새 오픈채팅방")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
            }
        }
    }

    private func create() {
        _ = store.createRoom(title: title, topic: topic, region: region, summary: summary)
        dismiss()
        store.selectedTab = .openChat
        store.showToast("오픈채팅방을 만들었어요")
    }
}
