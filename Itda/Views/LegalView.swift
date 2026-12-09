import SwiftUI

// MARK: - 약관 / 개인정보처리방침

enum LegalKind: Hashable {
    case terms
    case privacy

    var title: String {
        switch self {
        case .terms: return "서비스 이용약관"
        case .privacy: return "개인정보처리방침"
        }
    }

    var body: String {
        switch self {
        case .terms:
            return """
            제1조 (목적)
            본 약관은 잇다(이하 "회사")가 제공하는 데이팅·메신저·오픈채팅 서비스의 이용 조건과 절차, 회사와 이용자의 권리·의무를 정하는 것을 목적으로 합니다.

            제2조 (이용 자격)
            서비스는 만 19세 이상만 이용할 수 있습니다. 이용자는 가입 시 본인의 실제 나이를 확인해야 하며, 허위 정보로 가입한 사실이 확인되면 이용이 제한될 수 있습니다.

            제3조 (전화번호 인증)
            회사는 타사 소셜 로그인 없이 전화번호 인증으로 가입을 받습니다. 인증번호는 본인 확인 목적으로만 사용되며, 인증에 사용된 번호는 상대방에게 공개되지 않습니다.

            제4조 (이용자의 의무)
            이용자는 다음 행위를 해서는 안 됩니다.
            · 타인을 사칭하거나 허위 프로필을 만드는 행위
            · 상대방의 동의 없이 대화 내용을 캡처·유포하는 행위
            · 성적·금전적 목적의 강요, 협박, 스팸성 연락
            · 서비스 운영을 방해하거나 자동화 수단으로 접속하는 행위

            제5조 (신고와 제재)
            이용자는 불편한 대화를 신고할 수 있습니다. 회사는 신고 내용을 확인한 뒤 경고, 이용 제한, 계정 정지 등의 조치를 할 수 있습니다. 차단한 상대의 대화는 즉시 삭제되며 다시 노출되지 않습니다.

            제6조 (서비스의 변경·중단)
            회사는 서비스의 내용을 변경하거나 일부 기능을 중단할 수 있으며, 이 경우 사전에 공지합니다.

            제7조 (계정 탈퇴)
            이용자는 언제든지 프로필 화면에서 계정을 탈퇴할 수 있습니다. 탈퇴 시 프로필, 매칭, 대화 기록이 삭제되며 복구되지 않습니다.

            부칙
            본 약관은 2026년 12월 10일부터 적용됩니다. (프로토타입 데모 문서)
            """
        case .privacy:
            return """
            1. 수집하는 개인정보
            · 필수: 전화번호, 닉네임, 나이, 성별, 지역
            · 선택: 직업, 소개글, 관심사
            · 자동 수집: 서비스 이용 기록(매칭·대화·신고 내역)

            2. 수집 및 이용 목적
            · 전화번호 인증을 통한 본인 확인과 19세 이상 여부 확인
            · 매칭 추천과 필터 적용
            · 1:1 채팅 및 오픈채팅 기능 제공
            · 신고 처리와 부정 이용 방지

            3. 보유 및 이용 기간
            회원 탈퇴 시 수집한 정보를 지체 없이 파기합니다. 다만 관련 법령에 따라 보존이 필요한 기록은 해당 기간 동안 보관합니다.

            4. 제3자 제공
            회사는 이용자의 개인정보를 제3자에게 판매하거나 제공하지 않습니다. 신고·수사 협조 등 법령에 근거한 요청이 있는 경우에만 예외로 합니다.

            5. 이용자의 권리
            이용자는 언제든지 자신의 프로필을 조회·수정할 수 있고, 계정 탈퇴를 통해 정보 삭제를 요청할 수 있습니다.

            6. 안전성 확보 조치
            회사는 전화번호 등 민감한 정보를 암호화해 보관하고, 상대방에게는 닉네임과 프로필만 공개합니다.

            7. 문의
            개인정보 관련 문의는 앱 내 프로필 > 약관 및 정책 화면을 통해 접수할 수 있습니다. (프로토타입 데모 문서)
            """
        }
    }
}

struct LegalView: View {
    let kind: LegalKind

    var body: some View {
        ZStack {
            ItdaBackground()

            ScrollView(showsIndicators: true) {
                VStack(alignment: .leading, spacing: 12) {
                    Text(kind.body)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.primary.opacity(0.85))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("본 문서는 프로토타입 데모용으로 작성된 예시입니다.")
                        .font(.itdaCaption(11))
                        .foregroundStyle(Color.secondary)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .navigationTitle(kind.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
