import SwiftUI
import PhotosUI

// MARK: - 프로필 편집

struct EditProfileView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var draft = MyProfile()
    @State private var loaded = false
    @State private var photoItem: PhotosPickerItem?
    @State private var loadingPhoto = false

    var body: some View {
        ZStack {
            ItdaBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        ZStack(alignment: .bottomTrailing) {
                            AvatarView(
                                name: draft.nickname,
                                colors: draft.colors,
                                symbol: draft.symbol,
                                size: 88,
                                photoData: draft.photoData
                            )
                            .overlay(Circle().stroke(ItdaTheme.coral.opacity(0.35), lineWidth: 2))

                            Image(systemName: draft.photoData == nil ? "plus" : "camera.fill")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color.white)
                                .frame(width: 26, height: 26)
                                .background(Circle().fill(ItdaTheme.coral))
                                .overlay(Circle().stroke(Color(uiColor: .systemBackground), lineWidth: 2))
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("프로필 사진")
                                .font(.itdaCaption(11))
                                .foregroundStyle(Color.secondary)

                            HStack(spacing: 8) {
                                PhotosPicker(selection: $photoItem, matching: .images) {
                                    Text(draft.photoData == nil ? "사진 선택" : "사진 바꾸기")
                                        .font(.itdaHeadline(12))
                                        .foregroundStyle(Color.white)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 9)
                                        .background(Capsule().fill(ItdaTheme.brandGradient))
                                }
                                .buttonStyle(.plain)
                                .onChange(of: photoItem) { newItem in
                                    loadPhoto(newItem)
                                }

                                if draft.photoData != nil {
                                    Button {
                                        draft.photoData = nil
                                    } label: {
                                        Text("삭제")
                                            .font(.itdaHeadline(12))
                                            .foregroundStyle(Color.secondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 9)
                                            .background(Capsule().fill(Color(uiColor: .secondarySystemBackground)))
                                    }
                                    .buttonStyle(.plain)
                                }

                                if loadingPhoto {
                                    ProgressView()
                                        .scaleEffect(0.7)
                                }
                            }

                            Text("매칭 카드와 프로필에 이 사진이 보여요.")
                                .font(.itdaCaption(10))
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

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item = item else { return }
        loadingPhoto = true
        Task {
            let raw = try? await item.loadTransferable(type: Data.self)
            let compressed = raw.flatMap { PhotoSupport.compress($0) }
            await MainActor.run {
                if let compressed = compressed {
                    draft.photoData = compressed
                }
                loadingPhoto = false
            }
        }
    }
}
