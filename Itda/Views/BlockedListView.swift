import SwiftUI

// MARK: - 차단 관리

struct BlockedListView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack {
            ItdaBackground()

            if store.data.blocked.isEmpty {
                EmptyStateView(
                    icon: "hand.raised",
                    title: "차단한 사람이 없어요",
                    message: "대화방 오른쪽 위 메뉴에서 차단할 수 있어요."
                )
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(store.data.blocked) { person in
                            HStack(spacing: 12) {
                                AvatarView(
                                    name: person.name,
                                    colors: ["9AA0A6", "C7CDD2"],
                                    symbol: "person.fill",
                                    size: 44
                                )
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(person.name)
                                        .font(.itdaHeadline(14))
                                    Text("차단됨 · 다시 노출되지 않아요")
                                        .font(.itdaCaption(10))
                                        .foregroundStyle(Color.secondary)
                                }
                                Spacer(minLength: 8)
                                Button {
                                    store.unblock(person.id)
                                    store.showToast("\(person.name) 님 차단을 해제했어요")
                                } label: {
                                    Text("해제")
                                        .font(.itdaHeadline(12))
                                        .foregroundStyle(ItdaTheme.coral)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(Capsule().fill(ItdaTheme.coral.opacity(0.12)))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(Color(uiColor: .secondarySystemBackground))
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle("차단 관리")
        .navigationBarTitleDisplayMode(.inline)
    }
}
