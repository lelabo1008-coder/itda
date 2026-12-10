import Foundation
import Combine

final class AppStore: ObservableObject {
    @Published var data: AppData {
        didSet { save() }
    }

    @Published var selectedTab: AppTab = .matching
    @Published var pendingConversationID: UUID?
    @Published var activeConversationID: UUID?
    @Published var toast: String?

    private let storageKey = "itda.app.data.v1"

    init() {
        if let raw = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(AppData.self, from: raw) {
            data = decoded
        } else {
            var initial = AppData()
            initial.rooms = SampleData.rooms
            data = initial
        }
        ItdaTheme.apply(data.themeColor)
    }

    // MARK: - Theme

    func applyTheme(_ theme: AppThemeColor) {
        ItdaTheme.apply(theme)
        data.themeColor = theme
        showToast("앱 테마를 \(theme.name)(으)로 바꿨어요")
    }

    // MARK: - Persistence

    private func save() {
        guard let raw = try? JSONEncoder().encode(data) else { return }
        UserDefaults.standard.set(raw, forKey: storageKey)
    }

    // MARK: - Derived state

    var totalUnread: Int {
        data.conversations.reduce(0) { $0 + $1.unreadCount }
    }

    var sortedConversations: [Conversation] {
        data.conversations.sorted { $0.lastActivity > $1.lastActivity }
    }

    var deck: [DatingProfile] {
        SampleData.profiles.filter { profile in
            !data.swipedIDs.contains(profile.id)
                && !data.blocked.contains(where: { $0.name == profile.name })
                && matchesFilter(profile)
        }
    }

    var filterSummary: String {
        let filter = data.filter
        let gender = filter.preferredGender == .all ? "성별 무관" : filter.preferredGender.label
        return "\(gender) · \(filter.minAge)-\(filter.maxAge)세 · \(Int(filter.maxDistance))km"
    }

    /// 나를 좋아요한 사람 목록 (아직 처리하지 않은 사람만)
    var likedMe: [DatingProfile] {
        SampleData.likedMe.filter { profile in
            !data.handledLikes.contains(profile.id)
                && !data.blocked.contains(where: { $0.name == profile.name })
        }
    }

    var likedMeCount: Int {
        likedMe.count
    }

    func matchesFilter(_ profile: DatingProfile) -> Bool {
        let filter = data.filter
        switch filter.preferredGender {
        case .all:
            break
        case .male:
            if profile.gender != .male { return false }
        case .female:
            if profile.gender != .female { return false }
        }
        if profile.age < filter.minAge || profile.age > filter.maxAge { return false }
        if profile.distanceKm > filter.maxDistance { return false }
        return true
    }

    // MARK: - Onboarding

    func completeOnboarding(with profile: MyProfile) {
        data.profile = profile
        data.isOnboarded = true
        if data.rooms.isEmpty {
            data.rooms = SampleData.rooms
        }
    }

    func logout() {
        data.isOnboarded = false
        selectedTab = .matching
    }

    func deleteAccount() {
        var fresh = AppData()
        fresh.rooms = SampleData.rooms
        data = fresh
        ItdaTheme.apply(fresh.themeColor)
        selectedTab = .matching
        activeConversationID = nil
        pendingConversationID = nil
    }

    // MARK: - Matching

    @discardableResult
    func like(_ profile: DatingProfile) -> Bool {
        if !data.swipedIDs.contains(profile.id) {
            data.swipedIDs.append(profile.id)
        }
        let isMatch = profile.willMatch || Int.random(in: 0..<100) < 38
        if isMatch {
            _ = openConversation(with: profile)
        }
        return isMatch
    }

    func pass(_ profile: DatingProfile) {
        if !data.swipedIDs.contains(profile.id) {
            data.swipedIDs.append(profile.id)
        }
    }

    func resetDeck() {
        data.swipedIDs.removeAll()
    }

    // MARK: - 나를 좋아요한 사람

    private func markLikeHandled(_ profile: DatingProfile) {
        if !data.handledLikes.contains(profile.id) {
            data.handledLikes.append(profile.id)
        }
    }

    /// 좋아요를 수락해 바로 매칭·채팅방을 만든다. 반환값은 새 대화 ID.
    @discardableResult
    func acceptLike(_ profile: DatingProfile) -> UUID {
        markLikeHandled(profile)
        if !data.swipedIDs.contains(profile.id) {
            data.swipedIDs.append(profile.id)
        }
        return openConversation(with: profile)
    }

    /// 좋아요를 넘긴다(목록에서 사라지고 다시 노출되지 않음).
    func declineLike(_ profile: DatingProfile) {
        markLikeHandled(profile)
    }

    func conversationID(for profile: DatingProfile) -> UUID? {
        data.conversations.first(where: { $0.profile.id == profile.id })?.id
    }

    @discardableResult
    func openConversation(with profile: DatingProfile) -> UUID {
        if let existing = data.conversations.first(where: { $0.profile.id == profile.id }) {
            return existing.id
        }
        var conversation = Conversation(profile: profile)
        conversation.lastActivity = Date()
        data.conversations.insert(conversation, at: 0)
        return conversation.id
    }

    // MARK: - 1:1 chat

    func sendMessage(conversationID: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = data.conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        data.conversations[index].messages.append(ChatMessage(text: trimmed, isMine: true))
        data.conversations[index].lastActivity = Date()
        scheduleReply(conversationID: conversationID, to: trimmed)
    }

    private func scheduleReply(conversationID: UUID, to text: String) {
        let reply = ReplyEngine.reply(to: text)
        let delay = Double.random(in: 1.0...2.2)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }
            guard let index = self.data.conversations.firstIndex(where: { $0.id == conversationID }) else { return }
            self.data.conversations[index].messages.append(ChatMessage(text: reply, isMine: false))
            self.data.conversations[index].lastActivity = Date()
            if self.activeConversationID != conversationID {
                self.data.conversations[index].unreadCount += 1
            }
        }
    }

    func markRead(conversationID: UUID) {
        guard let index = data.conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        if data.conversations[index].unreadCount != 0 {
            data.conversations[index].unreadCount = 0
        }
    }

    /// 보이스톡·영상통화가 끝나면 채팅방에 통화 기록을 남긴다.
    func addCallLog(conversationID: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = data.conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        data.conversations[index].messages.append(ChatMessage(text: trimmed, isMine: true))
        data.conversations[index].lastActivity = Date()
    }

    func report(conversationID: UUID) {
        _ = conversationID
        showToast("신고가 접수되었어요. 운영팀이 확인 후 조치합니다.")
    }

    func block(conversationID: UUID) {
        guard let index = data.conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        let profile = data.conversations[index].profile
        if !data.blocked.contains(where: { $0.name == profile.name }) {
            data.blocked.insert(BlockedPerson(name: profile.name), at: 0)
        }
        data.conversations.remove(at: index)
        showToast("\(profile.name) 님을 차단했어요")
    }

    func unblock(_ id: UUID) {
        data.blocked.removeAll { $0.id == id }
    }

    // MARK: - Open chat

    func room(id: UUID) -> OpenRoom? {
        data.rooms.first(where: { $0.id == id })
    }

    func sendRoomMessage(roomID: UUID, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let index = data.rooms.firstIndex(where: { $0.id == roomID }) else { return }
        data.rooms[index].messages.append(RoomMessage(sender: data.profile.nickname, text: trimmed, isMine: true))
        let reply = RoomReplyEngine.reply(to: trimmed)
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1.4...2.6)) { [weak self] in
            guard let self = self else { return }
            guard let index = self.data.rooms.firstIndex(where: { $0.id == roomID }) else { return }
            self.data.rooms[index].messages.append(RoomMessage(sender: reply.sender, text: reply.text, isMine: false))
        }
    }

    func leaveRoom(_ roomID: UUID) {
        data.rooms.removeAll { $0.id == roomID }
        showToast("채팅방에서 나왔어요")
    }

    @discardableResult
    func createRoom(title: String, topic: String, region: String, summary: String) -> UUID {
        let room = OpenRoom(
            title: title,
            topic: topic,
            region: region.isEmpty ? "전국" : region,
            summary: summary,
            host: data.profile.nickname,
            memberCount: 1,
            messages: [
                RoomMessage(
                    sender: data.profile.nickname,
                    text: summary.isEmpty ? "새로 만든 방이에요. 편하게 인사 남겨주세요!" : summary,
                    isMine: true
                )
            ]
        )
        data.rooms.insert(room, at: 0)
        return room.id
    }

    func reportRoom(_ roomID: UUID) {
        _ = roomID
        showToast("신고가 접수되었어요. 운영팀이 확인 후 조치합니다.")
    }

    // MARK: - Profile

    func updateProfile(_ profile: MyProfile) {
        data.profile = profile
        showToast("프로필을 저장했어요")
    }

    func updateFilter(_ filter: MatchFilter) {
        data.filter = filter
        showToast("매칭 필터를 저장했어요")
    }

    // MARK: - Toast

    func showToast(_ message: String) {
        toast = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            guard let self = self else { return }
            if self.toast == message {
                self.toast = nil
            }
        }
    }
}
