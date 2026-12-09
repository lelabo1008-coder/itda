import Foundation

// MARK: - Sample data

enum SampleData {
    static let interestPool: [String] = [
        "러닝", "커피", "영화", "음악", "여행", "맛집", "카페", "게임",
        "독서", "반려동물", "전시", "드라이브", "요리", "운동", "사진", "등산"
    ]

    static let profiles: [DatingProfile] = [
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111101") ?? UUID(),
            name: "지훈",
            age: 32,
            gender: .male,
            distanceKm: 2.4,
            region: "경남 창원시 성산구",
            job: "제품 디자이너",
            bio: "주말 아침엔 창원천 러닝, 오후엔 전시 보러 다녀요. 말보다 행동이 편한 사람입니다.",
            interests: ["러닝", "커피", "전시"],
            colors: ["FF5E78", "FFA7B6"],
            symbol: "figure.run"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111102") ?? UUID(),
            name: "서연",
            age: 28,
            gender: .female,
            distanceKm: 5.1,
            region: "경남 창원시 의창구",
            job: "카페 운영",
            bio: "작은 카페를 하고 있어요. 새로 나온 원두 얘기 좋아하고, 조용한 저녁을 좋아해요.",
            interests: ["카페", "독서", "사진"],
            colors: ["FF9A8B", "FFC3A0"],
            symbol: "cup.and.saucer.fill",
            willMatch: true
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111103") ?? UUID(),
            name: "도윤",
            age: 34,
            gender: .male,
            distanceKm: 8.7,
            region: "경남 김해시",
            job: "앱 개발자",
            bio: "퇴근 후엔 헬스장, 주말엔 드라이브. 서로의 취미를 존중해 주는 관계가 좋아요.",
            interests: ["운동", "드라이브", "게임"],
            colors: ["5A4FCF", "8C7CF0"],
            symbol: "figure.strengthtraining.traditional"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111104") ?? UUID(),
            name: "하늘",
            age: 26,
            gender: .female,
            distanceKm: 3.3,
            region: "경남 창원시 마산합포구",
            job: "간호사",
            bio: "교대 근무라 시간이 조금 불규칙해요. 대신 만나면 진하게 집중하는 편!",
            interests: ["영화", "맛집", "반려동물"],
            colors: ["36C5A8", "A8E6D7"],
            symbol: "cross.case.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111105") ?? UUID(),
            name: "민준",
            age: 30,
            gender: .male,
            distanceKm: 6.9,
            region: "경남 창원시 성산구",
            job: "자동차 설계",
            bio: "차와 사진을 좋아해요. 주말에 바다 보러 가실 분 환영합니다.",
            interests: ["드라이브", "사진", "맛집"],
            colors: ["274060", "3C6E9B"],
            symbol: "car.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111106") ?? UUID(),
            name: "유진",
            age: 33,
            gender: .female,
            distanceKm: 11.2,
            region: "부산 북구",
            job: "초등 교사",
            bio: "아이들 보면서 하루하루 웃고 살아요. 조용한 대화와 산책을 좋아합니다.",
            interests: ["독서", "산책", "요리"],
            colors: ["E5A0B0", "F6D6DE"],
            symbol: "book.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111107") ?? UUID(),
            name: "태호",
            age: 37,
            gender: .male,
            distanceKm: 14.8,
            region: "부산 해운대구",
            job: "물류 회사 관리",
            bio: "주말엔 등산, 밤엔 기타. 서두르지 않고 천천히 알아가는 걸 좋아해요.",
            interests: ["등산", "음악", "커피"],
            colors: ["4B6043", "89A87B"],
            symbol: "mountain.2.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111108") ?? UUID(),
            name: "나래",
            age: 29,
            gender: .female,
            distanceKm: 4.6,
            region: "경남 창원시 진해구",
            job: "플로리스트",
            bio: "꽃을 만지면서 일해요. 향기 좋은 것, 따뜻한 말을 좋아합니다.",
            interests: ["요리", "전시", "사진"],
            colors: ["C86B98", "F0A6C6"],
            symbol: "leaf.fill",
            willMatch: true
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111109") ?? UUID(),
            name: "준서",
            age: 31,
            gender: .male,
            distanceKm: 9.4,
            region: "경남 창원시 성산구",
            job: "은행원",
            bio: "퇴근 후 러닝과 영화. 맛있는 걸 함께 먹는 사람이면 좋겠어요.",
            interests: ["러닝", "영화", "맛집"],
            colors: ["6C5B7B", "C06C84"],
            symbol: "film.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "11111111-1111-1111-1111-111111111110") ?? UUID(),
            name: "소율",
            age: 27,
            gender: .female,
            distanceKm: 7.7,
            region: "경남 함안군",
            job: "웹 디자이너",
            bio: "조용한 카페에서 그림 그리는 걸 좋아해요. 다정한 사람을 만나고 싶어요.",
            interests: ["카페", "게임", "독서"],
            colors: ["F2C46B", "F6E0B0"],
            symbol: "paintbrush.fill"
        )
    ]

    static var rooms: [OpenRoom] {
        [
            OpenRoom(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222201") ?? UUID(),
                title: "창원 밤 러닝 같이 뛰실 분",
                topic: "지역",
                region: "경남 창원시",
                summary: "매주 화·목 저녁 8시, 창원천 러닝크루입니다. 초보 환영!",
                host: "지훈",
                memberCount: 34,
                messages: [
                    RoomMessage(sender: "지훈", text: "오늘 저녁 8시 창원천 입구에서 뵐게요. 5km 가볍게 갑니다.", date: Date().addingTimeInterval(-7200)),
                    RoomMessage(sender: "나래", text: "처음인데 페이스가 조금 걱정되네요. 따라갈 수 있을까요?", date: Date().addingTimeInterval(-5400)),
                    RoomMessage(sender: "지훈", text: "물론이죠. 두 명씩 페이스 나눠서 뛰어요 :)", date: Date().addingTimeInterval(-5000))
                ]
            ),
            OpenRoom(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222202") ?? UUID(),
                title: "30대 직장인 퇴근 후 수다",
                topic: "직장",
                region: "전국",
                summary: "퇴근하고 한잔하며 이야기해요. 서로 존중하는 방입니다.",
                host: "민준",
                memberCount: 58,
                messages: [
                    RoomMessage(sender: "민준", text: "오늘 야근하신 분 계세요? 저는 아직 사무실입니다 ㅠ", date: Date().addingTimeInterval(-9600)),
                    RoomMessage(sender: "유진", text: "저도 방금 끝났어요. 다들 힘내요!", date: Date().addingTimeInterval(-9000))
                ]
            ),
            OpenRoom(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222203") ?? UUID(),
                title: "부산 서면 맛집 탐방",
                topic: "맛집",
                region: "부산 부산진구",
                summary: "서면·전포 쪽 맛집 제보와 후기 공유방입니다.",
                host: "태호",
                memberCount: 42,
                messages: [
                    RoomMessage(sender: "태호", text: "전포에 새로 생긴 파스타집 다녀오신 분 있나요?", date: Date().addingTimeInterval(-14400)),
                    RoomMessage(sender: "하늘", text: "지난주에 갔는데 대기 40분이었어요. 그래도 맛있었습니다.", date: Date().addingTimeInterval(-13000))
                ]
            ),
            OpenRoom(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222204") ?? UUID(),
                title: "주말 등산·트레킹",
                topic: "운동",
                region: "경남·부산",
                summary: "토요일 아침 가볍게 산행하실 분들. 무리 없는 코스로 다녀요.",
                host: "태호",
                memberCount: 27,
                messages: [
                    RoomMessage(sender: "태호", text: "이번 주는 장복산 코스로 갑니다. 9시 시작!", date: Date().addingTimeInterval(-18000))
                ]
            ),
            OpenRoom(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222205") ?? UUID(),
                title: "인디 음악 공유방",
                topic: "음악",
                region: "전국",
                summary: "요즘 듣는 인디·시티팝 한 곡씩 공유해요.",
                host: "소율",
                memberCount: 19,
                messages: [
                    RoomMessage(sender: "소율", text: "오늘의 한 곡: 검정치마 - Antifreeze", date: Date().addingTimeInterval(-21000))
                ]
            ),
            OpenRoom(
                id: UUID(uuidString: "22222222-2222-2222-2222-222222222206") ?? UUID(),
                title: "밤샘 게임 메이트",
                topic: "게임",
                region: "전국",
                summary: "주말 밤 같이 게임하실 분. 나이·실력 무관, 매너만 지켜요.",
                host: "도윤",
                memberCount: 71,
                messages: [
                    RoomMessage(sender: "도윤", text: "오늘 밤 11시부터 두 자리 남아요.", date: Date().addingTimeInterval(-24000)),
                    RoomMessage(sender: "준서", text: "저 갈게요! 초보인데 괜찮죠?", date: Date().addingTimeInterval(-23000)),
                    RoomMessage(sender: "도윤", text: "괜찮습니다. 천천히 알려드릴게요.", date: Date().addingTimeInterval(-22500))
                ]
            )
        ]
    }
}

// MARK: - 나를 좋아요한 사람 (데모)

extension SampleData {
    static let likedMe: [DatingProfile] = [
        DatingProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333301") ?? UUID(),
            name: "은채",
            age: 27,
            gender: .female,
            distanceKm: 1.8,
            region: "경남 창원시 성산구",
            job: "웹툰 작가",
            bio: "늦은 밤 작업하고 아침엔 산책해요. 조용한 사람이 좋아요.",
            interests: ["그림", "카페", "산책"],
            colors: ["FF7AA2", "FFB3C6"],
            symbol: "paintbrush.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333302") ?? UUID(),
            name: "시우",
            age: 33,
            gender: .male,
            distanceKm: 4.2,
            region: "경남 창원시 의창구",
            job: "스포츠 트레이너",
            bio: "운동 가르치며 살아요. 같이 땀 흘릴 사람이면 더 좋아요.",
            interests: ["운동", "러닝", "맛집"],
            colors: ["3A6EA5", "6FA8DC"],
            symbol: "figure.strengthtraining.functional"
        ),
        DatingProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333303") ?? UUID(),
            name: "다인",
            age: 29,
            gender: .female,
            distanceKm: 7.5,
            region: "부산 북구",
            job: "라디오 작가",
            bio: "노래 듣고 글 쓰는 게 취미예요. 좋아하는 곡 이야기해요.",
            interests: ["음악", "독서", "영화"],
            colors: ["B06AB3", "D9A7DC"],
            symbol: "music.mic"
        ),
        DatingProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333304") ?? UUID(),
            name: "건우",
            age: 31,
            gender: .male,
            distanceKm: 10.1,
            region: "경남 김해시",
            job: "요리사",
            bio: "작은 식당을 운영해요. 맛있는 밥 해줄 수 있는 사람입니다.",
            interests: ["요리", "맛집", "드라이브"],
            colors: ["E07A5F", "F2CC8F"],
            symbol: "fork.knife"
        ),
        DatingProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333305") ?? UUID(),
            name: "예린",
            age: 26,
            gender: .female,
            distanceKm: 3.7,
            region: "경남 창원시 마산회원구",
            job: "수의사",
            bio: "강아지 두 마리와 살아요. 동물 좋아하시는 분 환영!",
            interests: ["반려동물", "카페", "사진"],
            colors: ["4E9F8A", "9AD5C5"],
            symbol: "pawprint.fill"
        ),
        DatingProfile(
            id: UUID(uuidString: "33333333-3333-3333-3333-333333333306") ?? UUID(),
            name: "현수",
            age: 35,
            gender: .male,
            distanceKm: 6.3,
            region: "경남 창원시 진해구",
            job: "도서관 사서",
            bio: "책과 커피, 그리고 긴 산책. 천천히 알아가는 관계를 원해요.",
            interests: ["독서", "커피", "산책"],
            colors: ["5C5470", "9A8C98"],
            symbol: "book.fill"
        )
    ]
}

// MARK: - Demo auto replies

enum ReplyEngine {
    private static let fallbacks: [String] = [
        "그렇군요! 더 이야기해 주세요 😊",
        "저도 그런 편이에요. 공감돼요.",
        "오, 그거 흥미롭네요. 자세히 듣고 싶어요.",
        "좋아요. 우리 천천히 알아가요 :)",
        "오늘 하루는 어땠어요?",
        "그렇게 말해주니 기분이 좋네요 ㅎㅎ"
    ]

    static func reply(to text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.contains("안녕") || trimmed.contains("반가") || trimmed.lowercased() == "hi" {
            return "안녕하세요! 매칭돼서 반가워요 😊"
        }
        if trimmed.contains("뭐 해") || trimmed.contains("뭐해") || trimmed.contains("뭐하") {
            return "집에서 넷플릭스 보고 있었어요. 오늘 하루는 어떠셨어요?"
        }
        if trimmed.contains("커피") || trimmed.contains("카페") {
            return "커피 좋아하시는군요. 제가 아는 조용한 카페가 있는데 같이 가요 ☕️"
        }
        if trimmed.contains("술") || trimmed.contains("한잔") {
            return "좋아요! 이번 주말에 근처에 괜찮은 곳 알아볼까요?"
        }
        if trimmed.contains("주말") {
            return "주말엔 보통 러닝하고 카페 가요. 시간 맞으면 같이 해요!"
        }
        if trimmed.contains("사진") {
            return "사진 좋아하세요? 저는 필름 카메라도 조금 써요."
        }
        if trimmed.contains("?") || trimmed.contains("요?") {
            return "음, 좋은 질문이네요 ㅎㅎ 생각을 조금 정리해서 답할게요."
        }
        if trimmed.contains("고마") || trimmed.contains("감사") {
            return "천만에요. 저도 대화가 즐거워요 :)"
        }
        return fallbacks.randomElement() ?? "좋아요!"
    }
}

enum RoomReplyEngine {
    private static let participants = ["지훈", "서연", "도윤", "하늘", "민준", "나래"]

    private static let lines: [String] = [
        "좋아요, 저도 궁금했어요!",
        "오늘 몇 시쯤 모이면 좋을까요?",
        "저는 아무 때나 괜찮습니다 :)",
        "방금 확인했어요. 정보 감사합니다!",
        "혹시 초보도 괜찮을까요?",
        "다들 반가워요. 잘 부탁드립니다!",
        "이번 주말에 한번 가보면 좋겠네요."
    ]

    static func reply(to text: String) -> (sender: String, text: String) {
        let sender = participants.randomElement() ?? "지훈"
        if text.contains("안녕") || text.contains("반가") {
            return (sender, "안녕하세요! 반갑습니다 :)")
        }
        return (sender, lines.randomElement() ?? "좋아요!")
    }
}
