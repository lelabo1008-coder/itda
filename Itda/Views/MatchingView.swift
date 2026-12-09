import SwiftUI
import Foundation

enum MatchSegment: Int {
    case recommend
    case likes
}

// MARK: - 매칭 탭

struct MatchingView: View {
    @EnvironmentObject private var store: AppStore

    @State private var dragOffset: CGSize = .zero
    @State private var isFlying = false
    @State private var matchedProfile: DatingProfile?
    @State private var showMatch = false
    @State private var showFilter = false
    @State private var segment: MatchSegment = .recommend
    @State private var selectedLike: DatingProfile?

    private var deck: [DatingProfile] { store.deck }

    var body: some View {
        NavigationStack {
            ZStack {
                ItdaBackground()

                VStack(spacing: 10) {
                    header
                    segmentBar
                    if segment == .recommend {
                        cardArea
                        actionBar
                    } else {
                        likesArea
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 4)
                .padding(.bottom, 4)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showFilter) {
                NavigationStack {
                    FilterEditorView()
                }
            }
            .overlay {
                if showMatch, let profile = matchedProfile {
                    MatchOverlayView(
                        profile: profile,
                        onChat: { openChat(with: profile) },
                        onClose: {
                            withAnimation(.easeOut(duration: 0.2)) { showMatch = false }
                        }
                    )
                }
            }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("매칭")
                    .font(.itdaTitle(28))
                Text(store.filterSummary)
                    .font(.itdaCaption(11))
                    .foregroundStyle(Color.secondary)
            }
            Spacer()
            Button {
                showFilter = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 12, weight: .semibold))
                    Text("필터")
                        .font(.itdaCaption(12))
                }
                .foregroundStyle(ItdaTheme.coral)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Capsule().fill(ItdaTheme.coral.opacity(0.12)))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 6)
    }

    // MARK: Segments

    private var segmentBar: some View {
        HStack(spacing: 4) {
            segmentButton(.recommend, title: "추천", badge: nil)
            segmentButton(.likes, title: "날 좋아요", badge: store.likedMeCount)
        }
        .padding(4)
        .background(
            Capsule(style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }

    private func segmentButton(_ value: MatchSegment, title: String, badge: Int?) -> some View {
        let selected = segment == value
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                segment = value
            }
        } label: {
            HStack(spacing: 6) {
                Text(title)
                    .font(.itdaHeadline(13))
                if let badge = badge, badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(selected ? Color.white : ItdaTheme.coral)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule().fill(selected ? Color.white.opacity(0.25) : ItdaTheme.coral.opacity(0.14))
                        )
                }
            }
            .foregroundStyle(selected ? Color.white : Color.secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(
                Capsule(style: .continuous)
                    .fill(selected ? AnyShapeStyle(ItdaTheme.brandGradient) : AnyShapeStyle(Color.clear))
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: 나를 좋아요한 사람

    private var likesArea: some View {
        ScrollView(showsIndicators: false) {
            if store.likedMe.isEmpty {
                VStack {
                    EmptyStateView(
                        icon: "heart.slash",
                        title: "아직 나를 좋아요한 사람이 없어요",
                        message: "추천 카드에 좋아요를 보내면 매칭될 확률이 올라가요.",
                        actionTitle: "추천 보러 가기",
                        action: { withAnimation(.easeInOut(duration: 0.2)) { segment = .recommend } }
                    )
                }
                .frame(height: 420)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 6) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 11, weight: .bold))
                        Text("\(store.likedMeCount)명이 회원님을 좋아요했어요")
                            .font(.itdaCaption(12))
                    }
                    .foregroundStyle(ItdaTheme.coral)

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 12),
                            GridItem(.flexible(), spacing: 12)
                        ],
                        spacing: 12
                    ) {
                        ForEach(store.likedMe) { profile in
                            Button {
                                selectedLike = profile
                            } label: {
                                LikeGridCard(profile: profile)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
        .sheet(item: $selectedLike) { profile in
            LikeDetailSheet(
                profile: profile,
                onAccept: { acceptLike(profile) },
                onPass: { declineLike(profile) }
            )
        }
    }

    private func acceptLike(_ profile: DatingProfile) {
        selectedLike = nil
        store.acceptLike(profile)
        matchedProfile = profile
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                showMatch = true
            }
        }
    }

    private func declineLike(_ profile: DatingProfile) {
        selectedLike = nil
        store.declineLike(profile)
        store.showToast("\(profile.name) 님의 좋아요를 넘겼어요")
    }

    // MARK: Card stack

    private var cardArea: some View {
        GeometryReader { geometry in
            ZStack {
                if deck.isEmpty {
                    emptyDeck
                } else {
                    ForEach(Array(deck.prefix(3).enumerated()), id: \.element.id) { index, profile in
                        ProfileCardView(profile: profile)
                            .frame(width: geometry.size.width, height: geometry.size.height)
                            .scaleEffect(index == 0 ? 1.0 : (index == 1 ? 0.95 : 0.9))
                            .offset(y: index == 0 ? 0 : CGFloat(index) * 14)
                            .offset(
                                x: index == 0 ? dragOffset.width : 0,
                                y: index == 0 ? dragOffset.height * 0.25 : 0
                            )
                            .rotationEffect(.degrees(index == 0 ? Double(dragOffset.width / 24) : 0))
                            .overlay(alignment: .topLeading) {
                                if index == 0 { likeStamp }
                            }
                            .overlay(alignment: .topTrailing) {
                                if index == 0 { passStamp }
                            }
                            .zIndex(Double(10 - index))
                    }
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .contentShape(Rectangle())
            .gesture(dragGesture)
        }
        .frame(maxHeight: .infinity)
    }

    private var likeStamp: some View {
        Text("좋아요")
            .font(.system(size: 20, weight: .heavy, design: .rounded))
            .foregroundStyle(ItdaTheme.coral)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(ItdaTheme.coral, lineWidth: 3)
            )
            .rotationEffect(.degrees(-14))
            .padding(26)
            .opacity(Double(min(1.0, max(0.0, dragOffset.width / 110.0))))
    }

    private var passStamp: some View {
        Text("패스")
            .font(.system(size: 20, weight: .heavy, design: .rounded))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.white, lineWidth: 3)
            )
            .rotationEffect(.degrees(14))
            .padding(26)
            .opacity(Double(min(1.0, max(0.0, -dragOffset.width / 110.0))))
    }

    private var emptyDeck: some View {
        EmptyStateView(
            icon: "sparkles",
            title: "오늘의 추천을 다 봤어요",
            message: "필터를 넓히거나 새 추천을 받아보세요.",
            actionTitle: "새 추천 받기",
            action: {
                withAnimation(.easeInOut(duration: 0.25)) {
                    store.resetDeck()
                }
            }
        )
    }

    // MARK: Actions

    private var actionBar: some View {
        HStack(spacing: 24) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    store.resetDeck()
                }
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(ItdaTheme.gold)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color(uiColor: .systemBackground)))
                    .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .opacity(deck.isEmpty ? 1.0 : 0.95)

            Button {
                trigger(.pass)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.secondary)
                    .frame(width: 64, height: 64)
                    .background(Circle().fill(Color(uiColor: .systemBackground)))
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 6)
            }
            .buttonStyle(.plain)
            .disabled(deck.isEmpty)

            Button {
                trigger(.like)
            } label: {
                Image(systemName: "heart.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(Color.white)
                    .frame(width: 74, height: 74)
                    .background(Circle().fill(ItdaTheme.brandGradient))
                    .shadow(color: ItdaTheme.coral.opacity(0.4), radius: 16, x: 0, y: 10)
            }
            .buttonStyle(.plain)
            .disabled(deck.isEmpty)
        }
        .padding(.vertical, 4)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { value in
                guard !isFlying, !deck.isEmpty else { return }
                dragOffset = value.translation
            }
            .onEnded { value in
                guard !isFlying, let top = deck.first else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        dragOffset = .zero
                    }
                    return
                }
                let width = value.translation.width
                if width > 110 {
                    finishSwipe(.like, profile: top, direction: 1)
                } else if width < -110 {
                    finishSwipe(.pass, profile: top, direction: -1)
                } else {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                        dragOffset = .zero
                    }
                }
            }
    }

    private func trigger(_ action: SwipeAction) {
        guard !isFlying, let top = deck.first else { return }
        finishSwipe(action, profile: top, direction: action == .like ? 1 : -1)
    }

    private func finishSwipe(_ action: SwipeAction, profile: DatingProfile, direction: CGFloat) {
        isFlying = true
        withAnimation(.easeOut(duration: 0.3)) {
            dragOffset = CGSize(width: direction * 900, height: dragOffset.height)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            apply(action, profile: profile)
            dragOffset = .zero
            isFlying = false
        }
    }

    private func apply(_ action: SwipeAction, profile: DatingProfile) {
        switch action {
        case .like:
            let didMatch = store.like(profile)
            if didMatch {
                matchedProfile = profile
                withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                    showMatch = true
                }
            } else {
                store.showToast("\(profile.name) 님에게 좋아요를 보냈어요")
            }
        case .pass:
            store.pass(profile)
        }
    }

    private func openChat(with profile: DatingProfile) {
        withAnimation(.easeOut(duration: 0.2)) {
            showMatch = false
        }
        if let id = store.conversationID(for: profile) {
            store.markRead(conversationID: id)
            store.pendingConversationID = id
        }
        store.selectedTab = .chat
    }
}

// MARK: - 프로필 카드

struct ProfileCardView: View {
    let profile: DatingProfile

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ItdaTheme.gradient(for: profile.colors)

            Image(systemName: profile.symbol)
                .font(.system(size: 210, weight: .thin))
                .foregroundStyle(Color.white.opacity(0.18))
                .offset(x: 46, y: -40)

            Circle()
                .fill(Color.white.opacity(0.08))
                .frame(width: 280, height: 280)
                .offset(x: -90, y: -150)

            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.62)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 9) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(profile.name)
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.white)
                    Text("\(profile.age)")
                        .font(.system(size: 21, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.9))
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.white.opacity(0.9))
                }

                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 10))
                    Text(profile.region)
                        .font(.itdaCaption(12))
                    Text("·")
                    Text(String(format: "%.1fkm", profile.distanceKm))
                        .font(.itdaCaption(12))
                    Text("·")
                    Text(profile.job)
                        .font(.itdaCaption(12))
                }
                .foregroundStyle(Color.white.opacity(0.85))

                Text(profile.bio)
                    .font(.itdaBody(13))
                    .foregroundStyle(Color.white.opacity(0.95))
                    .lineSpacing(2)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    ForEach(profile.interests, id: \.self) { interest in
                        InterestTag(text: interest, light: true)
                    }
                }
                .padding(.top, 2)
            }
            .padding(20)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.18), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.18), radius: 22, x: 0, y: 14)
    }
}

// MARK: - 매칭 성공

struct MatchOverlayView: View {
    @EnvironmentObject private var store: AppStore

    let profile: DatingProfile
    var onChat: () -> Void
    var onClose: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea()
                .onTapGesture { onClose() }

            VStack(spacing: 16) {
                Text("잇다!")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundStyle(Color.white)

                Text("\(profile.name) 님과 매칭되었어요")
                    .font(.itdaHeadline(17))
                    .foregroundStyle(Color.white)

                HStack(spacing: -20) {
                    AvatarView(
                        name: store.data.profile.nickname,
                        colors: store.data.profile.colors,
                        symbol: "person.fill",
                        size: 86
                    )
                    AvatarView(
                        name: profile.name,
                        colors: profile.colors,
                        symbol: profile.symbol,
                        size: 86
                    )
                }
                .padding(.vertical, 8)

                Text("지금 바로 대화를 시작해 보세요")
                    .font(.itdaBody(13))
                    .foregroundStyle(Color.white.opacity(0.72))

                VStack(spacing: 10) {
                    Button(action: onChat) {
                        Text("1:1 채팅 시작")
                            .font(.itdaHeadline(16))
                            .foregroundStyle(ItdaTheme.coral)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.white)
                            )
                    }
                    .buttonStyle(.plain)

                    Button(action: onClose) {
                        Text("계속 둘러보기")
                            .font(.itdaHeadline(14))
                            .foregroundStyle(Color.white.opacity(0.8))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 6)
            }
            .padding(26)
            .background(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(Color(hex: 0x2A1720))
                    .overlay(
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 30)
            .shadow(color: Color.black.opacity(0.35), radius: 30, x: 0, y: 16)
        }
        .transition(.opacity)
    }
}

// MARK: - 나를 좋아요한 사람 그리드 카드

struct LikeGridCard: View {
    let profile: DatingProfile

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ItdaTheme.gradient(for: profile.colors)

            Image(systemName: profile.symbol)
                .font(.system(size: 76, weight: .thin))
                .foregroundStyle(Color.white.opacity(0.2))
                .offset(x: 18, y: -26)

            LinearGradient(
                colors: [Color.black.opacity(0.0), Color.black.opacity(0.58)],
                startPoint: .center,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(profile.name)
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.white)
                    Text("\(profile.age)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.9))
                }
                Text("\(profile.region) · \(String(format: "%.1fkm", profile.distanceKm))")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.82))
                    .lineLimit(1)
            }
            .padding(11)
        }
        .frame(height: 188)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
        )
        .overlay(alignment: .topTrailing) {
            Image(systemName: "heart.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Color.white)
                .padding(7)
                .background(Circle().fill(ItdaTheme.coral))
                .padding(9)
        }
        .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 6)
    }
}

// MARK: - 좋아요 상세

struct LikeDetailSheet: View {
    @Environment(\.dismiss) private var dismiss

    let profile: DatingProfile
    var onAccept: () -> Void
    var onPass: () -> Void

    var body: some View {
        ZStack {
            ItdaBackground()

            VStack(spacing: 14) {
                HStack(spacing: 6) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text("\(profile.name) 님이 회원님을 좋아요했어요")
                        .font(.itdaCaption(12))
                }
                .foregroundStyle(ItdaTheme.coral)
                .padding(.top, 14)

                ProfileCardView(profile: profile)
                    .frame(maxHeight: .infinity)
                    .padding(.horizontal, 18)

                Text("좋아요를 수락하면 바로 매칭되고 1:1 대화를 시작할 수 있어요.")
                    .font(.itdaCaption(11))
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                HStack(spacing: 12) {
                    Button {
                        onPass()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .bold))
                            Text("패스")
                                .font(.itdaHeadline(15))
                        }
                        .foregroundStyle(Color.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemBackground))
                        )
                    }
                    .buttonStyle(.plain)

                    Button {
                        onAccept()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 13, weight: .bold))
                            Text("좋아요 · 매칭")
                                .font(.itdaHeadline(15))
                        }
                        .foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(ItdaTheme.brandGradient)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 22)
            }
        }
    }
}
