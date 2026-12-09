import SwiftUI

// MARK: - 매칭 필터

struct FilterEditorView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var draft = MatchFilter()
    @State private var loaded = false

    private var previewCount: Int {
        SampleData.profiles.filter { profile in
            switch draft.preferredGender {
            case .all:
                break
            case .male:
                if profile.gender != .male { return false }
            case .female:
                if profile.gender != .female { return false }
            }
            return profile.age >= draft.minAge && profile.age <= draft.maxAge && profile.distanceKm <= draft.maxDistance
        }.count
    }

    var body: some View {
        ZStack {
            ItdaBackground()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("선호 성별").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                        HStack(spacing: 8) {
                            ForEach(PreferredGender.allCases) { gender in
                                ChipView(text: gender.label, selected: draft.preferredGender == gender, action: {
                                    withAnimation(.easeInOut(duration: 0.15)) {
                                        draft.preferredGender = gender
                                    }
                                })
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("나이 범위").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            Spacer()
                            Text("\(draft.minAge)세 ~ \(draft.maxAge)세")
                                .font(.itdaHeadline(13))
                                .foregroundStyle(ItdaTheme.coral)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("최소 \(draft.minAge)세")
                                .font(.itdaCaption(11))
                                .foregroundStyle(Color.secondary)
                            Slider(
                                value: Binding(
                                    get: { Double(draft.minAge) },
                                    set: { draft.minAge = min(Int($0), draft.maxAge - 1) }
                                ),
                                in: 19...59,
                                step: 1
                            )
                            .tint(ItdaTheme.coral)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("최대 \(draft.maxAge)세")
                                .font(.itdaCaption(11))
                                .foregroundStyle(Color.secondary)
                            Slider(
                                value: Binding(
                                    get: { Double(draft.maxAge) },
                                    set: { draft.maxAge = max(Int($0), draft.minAge + 1) }
                                ),
                                in: 20...70,
                                step: 1
                            )
                            .tint(ItdaTheme.coral)
                        }
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color(uiColor: .secondarySystemBackground))
                    )

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("최대 거리").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                            Spacer()
                            Text("\(Int(draft.maxDistance))km")
                                .font(.itdaHeadline(13))
                                .foregroundStyle(ItdaTheme.coral)
                        }
                        Slider(
                            value: Binding(
                                get: { draft.maxDistance },
                                set: { draft.maxDistance = $0 }
                            ),
                            in: 1...100,
                            step: 1
                        )
                        .tint(ItdaTheme.coral)
                        Text("가까운 순서로 추천해 드려요.")
                            .font(.itdaCaption(11))
                            .foregroundStyle(Color.secondary)
                    }
                    .padding(16)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color(uiColor: .secondarySystemBackground))
                    )

                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12, weight: .bold))
                        Text("이 조건에 맞는 추천 \(previewCount)명")
                            .font(.itdaCaption(12))
                    }
                    .foregroundStyle(ItdaTheme.coral)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(ItdaTheme.coral.opacity(0.1))
                    )

                    PrimaryButton(title: "필터 적용", systemImage: "checkmark") {
                        store.updateFilter(draft)
                        dismiss()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 26)
            }
        }
        .navigationTitle("매칭 필터")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("닫기") { dismiss() }
            }
        }
        .onAppear {
            guard !loaded else { return }
            draft = store.data.filter
            loaded = true
        }
    }
}
