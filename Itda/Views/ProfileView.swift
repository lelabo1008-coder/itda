import SwiftUI
import Foundation

// MARK: - 프로필 탭

struct ProfileView: View {
    @EnvironmentObject private var store: AppStore

    @State private var showEdit = false
    @State private var showLogoutAlert = false
    @State private var showDeleteAlert = false

    private var profile: MyProfile { store.data.profile }

    var body: some View {
        NavigationStack {
            ZStack {
                ItdaBackground()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        profileCard
                        themeSection
                        matchingSection
                        safetySection
                        legalSection
                        accountSection
                        footer
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 24)
                }
            }
            .navigationTitle("프로필")
            .navigationBarTitleDisplayMode(.large)
            .navigationDestination(for: ProfileRoute.self) { route in
                switch route {
                case .filters:
                    FilterEditorView()
                case .blocked:
                    BlockedListView()
                case .terms:
                    LegalView(kind: .terms)
                case .privacy:
                    LegalView(kind: .privacy)
                case .edit:
                    EditProfileView()
                }
            }
            .sheet(isPresented: $showEdit) {
                NavigationStack {
                    EditProfileView()
                }
            }
            .alert("로그아웃 하시겠어요?", isPresented: $showLogoutAlert) {
                Button("취소", role: .cancel) { }
                Button("로그아웃", role: .destructive) {
                    store.logout()
                }
            } message: {
                Text("다시 로그인하면 프로필과 대화는 그대로 유지돼요.")
            }
            .alert("정말 탈퇴하시겠어요?", isPresented: $showDeleteAlert) {
                Button("취소", role: .cancel) { }
                Button("탈퇴하기", role: .destructive) {
                    store.deleteAccount()
                }
            } message: {
                Text("프로필, 매칭, 대화, 오픈채팅 기록이 모두 삭제되고 되돌릴 수 없어요.")
            }
        }
    }

    // MARK: 내 프로필 카드

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                AvatarView(
                    name: profile.nickname,
                    colors: profile.colors,
                    symbol: profile.symbol,
                    size: 66,
                    photoData: profile.photoData
                )

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(profile.nickname)
                            .font(.itdaTitle(21))
                        Text("\(profile.age)")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.secondary)
                    }
                    Text("\(profile.gender.label) · \(profile.region)")
                        .font(.itdaCaption(12))
                        .foregroundStyle(Color.secondary)
                    if !profile.job.isEmpty {
                        Text(profile.job)
                            .font(.itdaCaption(11))
                            .foregroundStyle(Color.secondary.opacity(0.8))
                    }
                }
                Spacer(minLength: 0)
            }

            if !profile.bio.isEmpty {
                Text(profile.bio)
                    .font(.itdaBody(14))
                    .foregroundStyle(Color.primary.opacity(0.85))
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if !profile.interests.isEmpty {
                HStack(spacing: 6) {
                    ForEach(profile.interests, id: \.self) { interest in
                        InterestTag(text: interest)
                    }
                }
            }

            HStack(spacing: 10) {
                Button {
                    showEdit = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "pencil")
                            .font(.system(size: 12, weight: .bold))
                        Text("프로필 편집")
                            .font(.itdaHeadline(13))
                    }
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(ItdaTheme.brandGradient)
                    )
                }
                .buttonStyle(.plain)

                NavigationLink(value: ProfileRoute.filters) {
                    HStack(spacing: 6) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 12, weight: .bold))
                        Text("필터")
                            .font(.itdaHeadline(13))
                    }
                    .foregroundStyle(ItdaTheme.coral)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(ItdaTheme.coral.opacity(0.12))
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }

    // MARK: 앱 테마 색상

    private var themeSection: some View {
        SectionCard("앱 테마 색상") {
            HStack(spacing: 4) {
                ForEach(AppThemeColor.allCases) { theme in
                    themeChip(theme)
                }
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 6)
        }
    }

    private func themeChip(_ theme: AppThemeColor) -> some View {
        let palette = theme.palette
        let selected = store.data.themeColor == theme

        return Button {
            withAnimation(.easeInOut(duration: 0.25)) {
                store.applyTheme(theme)
            }
        } label: {
            VStack(spacing: 7) {
                ZStack {
                    Circle()
                        .stroke(selected ? Color.primary.opacity(0.45) : Color.clear, lineWidth: 2)
                        .frame(width: 50, height: 50)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: palette.accentHex), Color(hex: palette.accentSoftHex)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1))

                    if selected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(Color.white)
                            .shadow(color: Color.black.opacity(0.25), radius: 2, x: 0, y: 1)
                    }
                }
                .frame(width: 52, height: 52)

                Text(theme.name)
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(selected ? Color.primary : Color.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: 섹션

    private var matchingSection: some View {
        SectionCard("매칭 설정") {
            NavigationLink(value: ProfileRoute.filters) {
                SettingRow(
                    icon: "slider.horizontal.3",
                    title: "매칭 필터",
                    detail: store.filterSummary
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var safetySection: some View {
        SectionCard("안전") {
            NavigationLink(value: ProfileRoute.blocked) {
                SettingRow(
                    icon: "hand.raised.fill",
                    title: "차단 관리",
                    detail: "\(store.data.blocked.count)명"
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var legalSection: some View {
        SectionCard("약관 및 정책") {
            NavigationLink(value: ProfileRoute.terms) {
                SettingRow(icon: "doc.text.fill", title: "서비스 이용약관")
            }
            .buttonStyle(.plain)
            RowDivider()
            NavigationLink(value: ProfileRoute.privacy) {
                SettingRow(icon: "lock.fill", title: "개인정보처리방침")
            }
            .buttonStyle(.plain)
        }
    }

    private var accountSection: some View {
        SectionCard("계정") {
            Button {
                showLogoutAlert = true
            } label: {
                SettingRow(icon: "rectangle.portrait.and.arrow.right", title: "로그아웃", showsChevron: false)
            }
            .buttonStyle(.plain)
            RowDivider()
            Button {
                showDeleteAlert = true
            } label: {
                SettingRow(
                    icon: "trash.fill",
                    title: "계정 탈퇴",
                    tint: Color.red,
                    destructive: true,
                    showsChevron: false
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Image(systemName: "heart.fill")
                .font(.system(size: 11))
                .foregroundStyle(ItdaTheme.coral.opacity(0.7))
            Text("잇다 v0.2.0 · 데모 빌드")
                .font(.itdaCaption(10))
                .foregroundStyle(Color.secondary)
            Text("만 19세 이상 이용 가능한 성인 데이팅 서비스입니다.")
                .font(.itdaCaption(10))
                .foregroundStyle(Color.secondary.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 6)
    }
}
