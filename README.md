# 잇다 (Itda) — iOS 프로토타입

전화번호 인증으로 시작하는 데이팅·메신저·오픈채팅 앱의 SwiftUI 1차 프로토타입입니다.
외부 SPM 패키지 없이 SwiftUI + Foundation만으로 구성되어 있고, GitHub Actions에서 서명 없는 IPA를 빌드합니다.

- Display Name: **잇다**
- Bundle ID: `com.mino.itda`
- Version: 0.1.0 (1)
- Deployment Target: iOS 16.0
- UI: 한국어, 라이트/다크 모드 대응, 코랄·로즈 포인트 컬러

## 기능

### 1. 온보딩
1. 전화번호 입력 (자동 하이픈, 10자리 이상이면 다음)
2. 인증번호 6자리 — **데모: 아무 6자리 숫자나 통과** (예: `000000`)
3. 만 19세 이상 확인 + 이용약관·개인정보처리방침 동의 (모두 동의 지원)
4. 닉네임·나이·성별·지역·소개·관심사 입력 후 시작

### 2. 매칭 (탭 1)
- 상단 세그먼트: **추천** / **날 좋아요 N**
- 틴더식 카드 스택: 드래그(좌우) + 좋아요/패스 버튼, 되돌리기(추천 새로 받기)
- 카드에 나이·거리·지역·직업·소개·관심사 표시
- 좋아요 시 확률적으로 매칭 성공 팝업 → "1:1 채팅 시작"으로 채팅 탭 이동
- 지정된 샘플 카드(서연, 나래)는 항상 매칭됩니다
- 상단 필터 칩으로 선호 성별·나이·거리 즉시 조정

### 2-1. 날 좋아요 (매칭 탭 안)
- 나를 좋아요한 사람을 2열 그리드 카드로 보여 줌 (세그먼트에 인원 배지)
- 카드를 탭하면 상세 화면에서 **패스** 또는 **좋아요 · 매칭(수락)**
- 수락 시 매칭 성공 팝업 → 채팅 목록에 추가되고 바로 1:1 대화로 연결
- 패스하거나 수락한 사람은 목록에서 사라져 다시 노출되지 않음

### 3. 채팅 (탭 2)
- 대화 목록, 안 읽은 메시지 배지, 마지막 메시지 미리보기
- 채팅방: 말풍선 UI, 메시지 전송, 상대방 데모 자동 답장(1~2초)
- 우측 상단 메뉴: 신고하기 / 차단하기(대화 삭제 + 차단 목록 추가)

### 4. 오픈채팅 (탭 3)
- 주제별 공개 채팅방 목록 + 주제 필터 칩
- 새 오픈채팅방 만들기(이름·주제·지역·소개)
- 방 안에서 메시지 전송, 다른 참여자 데모 답장
- 메뉴: 신고하기 / 방 나가기

### 5. 프로필 (탭 4)
- 내 프로필 카드 + 편집(닉네임·나이·성별·지역·직업·소개·관심사)
- **앱 테마 색상**: 아이폰 18 프로 공식 4색(버건디·글레이셔·실버·블랙) + 딥그린, 원형 칩을 누르면 앱 전체에 즉시 반영(기본값 버건디)
- 매칭 필터(선호 성별, 나이 범위, 최대 거리) — 조건에 맞는 추천 수 미리보기
- 차단 관리(해제)
- 이용약관 / 개인정보처리방침
- 로그아웃 / 계정 탈퇴 (앱스토어 심사 필수 요소)

데이터는 `UserDefaults`에 JSON으로 저장되어 앱을 다시 켜도 유지됩니다.

## 구조

```
Itda/
  ItdaApp.swift            앱 진입점
  Support/Theme.swift      컬러·그라데이션·타이포
  Support/Components.swift 버튼·칩·아바타·카드·토스트
  Models/Models.swift      데이터 모델
  Models/SampleData.swift  샘플 프로필·오픈채팅방·데모 답장
  Models/AppStore.swift    상태·저장·매칭/채팅 로직
  Views/RootView.swift     루트 + 커스텀 탭바
  Views/OnboardingView.swift
  Views/MatchingView.swift
  Views/ChatListView.swift
  Views/ChatRoomView.swift
  Views/OpenChatListView.swift
  Views/RoomChatView.swift
  Views/CreateRoomView.swift
  Views/ProfileView.swift
  Views/EditProfileView.swift
  Views/FilterEditorView.swift
  Views/BlockedListView.swift
  Views/LegalView.swift
scripts/generate_icon.py    앱 아이콘 생성(코랄 그라데이션 + 하트)
project.yml                 XcodeGen 정의
.github/workflows/build.yml GitHub Actions 서명 없는 IPA 빌드
```

## 빌드

### 로컬 (macOS + Xcode 16)
```bash
brew install xcodegen
xcodegen generate
open Itda.xcodeproj
```

### 서명 없는 IPA (GitHub Actions)
`main` 브랜치에 푸시하면 `macos-15-intel` 러너에서 자동 빌드됩니다.
아티팩트: **Itda-v0.1** → `Itda-v0.1.ipa`

로컬에서 같은 방식으로 만들려면:
```bash
xcodegen generate
xcodebuild -project Itda.xcodeproj -scheme Itda -configuration Release \
  -sdk iphoneos -archivePath build/Itda.xcarchive archive \
  CODE_SIGN_IDENTITY="" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO
mkdir -p Payload
cp -R build/Itda.xcarchive/Products/Applications/Itda.app Payload/
zip -qry Itda-v0.1.ipa Payload
```

## 설치 참고 (서명 없는 IPA)
서명이 없으므로 App Store나 일반 설치로는 실행되지 않습니다.
Sideloadly·AltStore·SideStore 같은 도구로 본인 Apple ID로 재서명해 설치하거나,
Xcode에서 `Itda.xcodeproj`를 열어 개발자 서명으로 직접 실행하는 방법을 사용합니다.
