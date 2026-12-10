import Foundation

// MARK: - Enums

enum Gender: String, Codable, CaseIterable, Identifiable {
    case male
    case female
    case other

    var id: String { rawValue }

    var label: String {
        switch self {
        case .male: return "남성"
        case .female: return "여성"
        case .other: return "기타"
        }
    }
}

enum PreferredGender: String, Codable, CaseIterable, Identifiable {
    case all
    case male
    case female

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "전체"
        case .male: return "남성"
        case .female: return "여성"
        }
    }
}

enum AppTab: Int, CaseIterable, Identifiable {
    case matching
    case chat
    case openChat
    case profile

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .matching: return "매칭"
        case .chat: return "채팅"
        case .openChat: return "오픈채팅"
        case .profile: return "프로필"
        }
    }

    var icon: String {
        switch self {
        case .matching: return "flame"
        case .chat: return "bubble.left"
        case .openChat: return "person.2"
        case .profile: return "person.crop.circle"
        }
    }

    var selectedIcon: String {
        switch self {
        case .matching: return "flame.fill"
        case .chat: return "bubble.left.fill"
        case .openChat: return "person.2.fill"
        case .profile: return "person.crop.circle.fill"
        }
    }
}

enum SwipeAction {
    case like
    case pass
}

enum OnboardingStep: Int {
    case phone = 0
    case code = 1
    case consent = 2
    case profile = 3
}

// MARK: - Profile

struct MyProfile: Codable, Equatable {
    var nickname: String = "미노"
    /// 가입·프로필 편집에서 고른 프로필 사진 (JPEG, 긴 변 640px 이하로 압축해 저장)
    var photoData: Data? = nil
    var age: Int = 35
    var gender: Gender = .male
    var region: String = "경남 창원시"
    var job: String = ""
    var bio: String = "주말엔 러닝하고, 평일 저녁엔 동네 카페에서 책 읽어요."
    var interests: [String] = ["러닝", "커피", "영화"]
    var phone: String = ""
    var colors: [String] = ["FF4D6D", "FF8FA3"]
    var symbol: String = "person.fill"
}

struct DatingProfile: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var age: Int
    var gender: Gender
    var distanceKm: Double
    var region: String
    var job: String
    var bio: String
    var interests: [String]
    var colors: [String]
    var symbol: String
    var willMatch: Bool = false
}

// MARK: - Chat

struct ChatMessage: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var text: String
    var isMine: Bool
    var date: Date = Date()
}

struct Conversation: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var profile: DatingProfile
    var messages: [ChatMessage] = []
    var unreadCount: Int = 0
    var lastActivity: Date = Date()

    var lastMessage: ChatMessage? {
        messages.last
    }
}

// MARK: - Open chat

struct RoomMessage: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var sender: String
    var text: String
    var isMine: Bool = false
    var date: Date = Date()
}

struct OpenRoom: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var topic: String
    var region: String
    var summary: String
    var host: String
    var memberCount: Int
    var createdAt: Date = Date()
    var messages: [RoomMessage] = []

    var lastMessage: RoomMessage? {
        messages.last
    }
}

// MARK: - Safety

struct BlockedPerson: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var date: Date = Date()
    var reason: String = "차단함"
}

struct MatchFilter: Codable, Equatable {
    var preferredGender: PreferredGender = .all
    var minAge: Int = 24
    var maxAge: Int = 40
    var maxDistance: Double = 40
}

// MARK: - Persisted app data

struct AppData: Codable {
    var isOnboarded: Bool = false
    var profile: MyProfile = MyProfile()
    var conversations: [Conversation] = []
    var rooms: [OpenRoom] = []
    var blocked: [BlockedPerson] = []
    var filter: MatchFilter = MatchFilter()
    var swipedIDs: [UUID] = []
    var handledLikes: [UUID] = []
    var themeColor: AppThemeColor = .burgundy
}

// MARK: - Routes

struct ChatRoute: Hashable {
    let id: UUID
}

struct RoomRoute: Hashable {
    let id: UUID
}

enum ProfileRoute: Hashable {
    case filters
    case blocked
    case terms
    case privacy
    case edit
}
