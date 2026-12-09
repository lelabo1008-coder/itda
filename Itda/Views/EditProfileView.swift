import SwiftUI

// MARK: - 프로필 편집

struct EditProfileView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var draft = MyProfile()
    @State private var loaded = false

    var body: some View {
        ZStack {
            ItdaBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        AvatarView(
                            name: draft.nickname,
                            colors: draft.colors,
                            symbol: draft.symbol,
                            size: 68
                        )
                        VStack(alignment: .leading, spacing: 3) {
                            Text("프로필 사진은 데모에서 색상으로 표시돼요")
                                .font(.itdaCaption(11))
                                .foregroundStyle(Color.secondary)
                            Text("닉네임과 소개는 언제든 바꿀 수 있어요.")
                                .font(.itdaCaption(11))
                                .foregroundStyle(Color.secondary.opacity(0.8))
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.top, 6)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("닉네임").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        RoundedField(placeholder: "닉네임", text: $draft.nickname)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("나이").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        AgeStepperRow(age: $draft.age)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("성별").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        HStack(spacing: 8) {
                            ForEach(Gender.allCases) { gender in
                                ChipView(text: gender.label, selected: draft.gender == gender, action: {
                                    draft.gender = gender
                                })
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("지역").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        RoundedField(placeholder: "예: 경남 창원시 성산구", text: $draft.region)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("직업").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        RoundedField(placeholder: "예: 제품 디자이너", text: $draft.job)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("한 줄 소개").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        TextField("어떤 사람인지 소개해 주세요", text: $draft.bio, axis: .vertical)
                            .lineLimit(2...4)
                            .font(.itdaBody(15))
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(uiColor: .secondarySystemBackground))
                            )
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("관심사").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            Spacer()
                            Text("최대 5개")
                                .font(.itdaCaption(11))
                                .foregroundStyle(Color.secondary.opacity(0.7))
                        }
                        InterestPicker(selected: $draft.interests)
                    }

                    PrimaryButton(title: "저장", systemImage: "checkmark") {
                        store.updateProfile(draft)
                        dismiss()
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("프로필 편집")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("닫기") { dismiss() }
            }
        }
        .onAppear {
            guard !loaded else { return }
            draft = store.data.profile
            loaded = true
        }
    }
}
