import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        ZStack(alignment: .top) {
            if store.data.isOnboarded {
                MainTabView()
                    .id(store.data.themeColor.rawValue)
            } else {
                OnboardingFlowView()
                    .id(store.data.themeColor.rawValue)
            }

            if let toast = store.toast {
                ToastView(text: toast)
                    .padding(.top, 6)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(20)
            }
        }
        .animation(.spring(response: 0.38, dampingFraction: 0.85), value: store.toast)
        .tint(ItdaTheme.coral)
    }
}

struct MainTabView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        Group {
            switch store.selectedTab {
            case .matching:
                MatchingView()
            case .chat:
                ChatListView()
            case .openChat:
                OpenChatListView()
            case .profile:
                ProfileView()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ItdaTabBar(selected: $store.selectedTab, chatBadge: store.totalUnread)
        }
    }
}

struct ItdaTabBar: View {
    @Binding var selected: AppTab
    var chatBadge: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        selected = tab
                    }
                } label: {
                    VStack(spacing: 5) {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: selected == tab ? tab.selectedIcon : tab.icon)
                                .font(.system(size: 21, weight: .semibold))
                                .frame(width: 34, height: 24)
                                .offset(x: -5)
                            if tab == .chat && chatBadge > 0 {
                                CountBadge(count: chatBadge)
                                    .offset(x: -2, y: -6)
                            }
                        }
                        Text(tab.title)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(selected == tab ? ItdaTheme.coral : Color.secondary)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 4)
        .background(
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Rectangle().fill(Color(uiColor: .systemBackground).opacity(0.35))
            }
            .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.primary.opacity(0.07))
                .frame(height: 0.5)
        }
    }
}
