import SwiftUI
import PhotosUI

// MARK: - Onboarding flow

struct OnboardingFlowView: View {
    @EnvironmentObject private var store: AppStore

    @State private var step: OnboardingStep = .phone
    @State private var phone: String = ""
    @State private var code: String = ""
    @State private var agreedAge = false
    @State private var agreedTerms = false
    @State private var agreedPrivacy = false
    @State private var draft = MyProfile()

    var body: some View {
        ZStack {
            ItdaBackground()

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 22)
                    .padding(.top, 10)

                progressDots
                    .padding(.top, 14)
                    .padding(.horizontal, 22)

                ZStack {
                    switch step {
                    case .phone:
                        PhoneStepView(phone: $phone, onNext: { go(to: .code) })
                            .transition(stepTransition)
                    case .code:
                        CodeStepView(
                            phone: phone,
                            code: $code,
                            onBack: { go(to: .phone) },
                            onNext: { go(to: .consent) }
                        )
                        .transition(stepTransition)
                    case .consent:
                        ConsentStepView(
                            agreedAge: $agreedAge,
                            agreedTerms: $agreedTerms,
                            agreedPrivacy: $agreedPrivacy,
                            onNext: { go(to: .profile) }
                        )
                        .transition(stepTransition)
                    case .profile:
                        ProfileSetupStepView(draft: $draft, onFinish: finish)
                            .transition(stepTransition)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .animation(.easeInOut(duration: 0.26), value: step)
    }

    private var stepTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(ItdaTheme.brandGradient)
                    .frame(width: 38, height: 38)
                Image(systemName: "heart.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.white)
            }
            Text("잇다")
                .font(.itdaTitle(24))
            Spacer()
            if step != .phone {
                Button {
                    goBack()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color.secondary)
                        .padding(9)
                        .background(Circle().fill(Color(uiColor: .secondarySystemBackground)))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<4, id: \.self) { index in
                Capsule()
                    .fill(index <= step.rawValue ? ItdaTheme.coral : Color.primary.opacity(0.12))
                    .frame(height: 4)
            }
        }
    }

    private func go(to next: OnboardingStep) {
        withAnimation(.easeInOut(duration: 0.26)) {
            step = next
        }
    }

    private func goBack() {
        guard let previous = OnboardingStep(rawValue: step.rawValue - 1) else { return }
        go(to: previous)
    }

    private func finish() {
        var profile = draft
        profile.phone = phone
        store.completeOnboarding(with: profile)
    }
}

// MARK: - Step 1. 휴대폰 번호

struct PhoneStepView: View {
    @Binding var phone: String
    var onNext: () -> Void

    private var digits: String { phone.filter { $0.isNumber } }
    private var isValid: Bool { digits.count >= 10 }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("휴대폰 번호로\n시작해요")
                .font(.itdaTitle(30))
                .padding(.top, 18)

            Text("전화번호 인증만으로 가입합니다.\n타사 소셜 로그인은 사용하지 않아요.")
                .font(.itdaBody(14))
                .foregroundStyle(Color.secondary)
                .lineSpacing(3)

            RoundedField(placeholder: "010-0000-0000", text: $phone, keyboard: .numberPad)
                .onChange(of: phone) { _ in normalize() }
                .padding(.top, 6)

            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 11))
                Text("번호는 본인 확인과 매칭에만 사용되고, 상대방에게 공개되지 않아요.")
                    .font(.itdaCaption(11))
            }
            .foregroundStyle(Color.secondary)

            Spacer(minLength: 10)

            PrimaryButton(title: "인증번호 받기", systemImage: "message.fill", enabled: isValid) {
                onNext()
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private func normalize() {
        let formatted = Self.format(phone)
        if formatted != phone {
            phone = formatted
        }
    }

    static func format(_ raw: String) -> String {
        let digits = String(raw.filter { $0.isNumber }.prefix(11))
        var result = ""
        for (index, character) in digits.enumerated() {
            if index == 3 {
                result.append("-")
            } else if digits.count > 10 && index == 7 {
                result.append("-")
            } else if digits.count <= 10 && index == 6 {
                result.append("-")
            }
            result.append(character)
        }
        return result
    }
}

// MARK: - Step 2. 인증번호

struct CodeStepView: View {
    let phone: String
    @Binding var code: String
    var onBack: () -> Void
    var onNext: () -> Void

    @State private var errorMessage: String?
    @State private var resendCount = 0

    private var isValid: Bool { code.filter { $0.isNumber }.count == 6 }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("인증번호를\n입력해 주세요")
                .font(.itdaTitle(28))
                .padding(.top, 18)

            Text("\(phone)로 6자리 인증번호를 보냈어요.")
                .font(.itdaBody(14))
                .foregroundStyle(Color.secondary)

            TextField("000000", text: $code)
                .keyboardType(.numberPad)
                .multilineTextAlignment(.center)
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color(uiColor: .secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(ItdaTheme.coral.opacity(0.35), lineWidth: 1.5)
                )
                .onChange(of: code) { _ in limitCode() }
                .padding(.top, 8)

            HStack(spacing: 8) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 12))
                Text("데모 모드: 아무 6자리 숫자나 통과됩니다 (예: 000000)")
                    .font(.itdaCaption(11))
            }
            .foregroundStyle(ItdaTheme.coral.opacity(0.9))

            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .font(.itdaCaption(12))
                    .foregroundStyle(Color.red)
            }

            Button {
                resendCount += 1
                code = ""
                errorMessage = nil
            } label: {
                Text(resendCount == 0 ? "인증번호 다시 받기" : "인증번호 다시 받기 (\(resendCount))")
                    .font(.itdaHeadline(13))
                    .foregroundStyle(ItdaTheme.coral)
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)

            PrimaryButton(title: "확인", enabled: isValid) {
                verify()
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private func limitCode() {
        let digits = String(code.filter { $0.isNumber }.prefix(6))
        if digits != code {
            code = digits
        }
        if errorMessage != nil {
            errorMessage = nil
        }
    }

    private func verify() {
        let digits = code.filter { $0.isNumber }
        if digits.count == 6 {
            errorMessage = nil
            onNext()
        } else {
            errorMessage = "6자리 숫자를 입력해 주세요."
        }
    }
}

// MARK: - Step 3. 연령·약관 동의

struct ConsentStepView: View {
    @Binding var agreedAge: Bool
    @Binding var agreedTerms: Bool
    @Binding var agreedPrivacy: Bool
    var onNext: () -> Void

    private var allAgreed: Bool { agreedAge && agreedTerms && agreedPrivacy }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("잇다를 시작하려면\n동의가 필요해요")
                .font(.itdaTitle(28))
                .padding(.top, 18)

            Button {
                let target = !allAgreed
                withAnimation(.easeInOut(duration: 0.15)) {
                    agreedAge = target
                    agreedTerms = target
                    agreedPrivacy = target
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: allAgreed ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundStyle(allAgreed ? ItdaTheme.coral : Color.secondary.opacity(0.45))
                    Text("모두 동의합니다")
                        .font(.itdaHeadline(16))
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(ItdaTheme.coral.opacity(allAgreed ? 0.12 : 0.06))
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 4)

            VStack(spacing: 0) {
                CheckRow(title: "만 19세 이상입니다", isOn: agreedAge, badge: "필수") {
                    agreedAge.toggle()
                }
                RowDivider()
                CheckRow(title: "서비스 이용약관 동의", isOn: agreedTerms, badge: "필수") {
                    agreedTerms.toggle()
                }
                RowDivider()
                CheckRow(title: "개인정보 수집·이용 동의", isOn: agreedPrivacy, badge: "필수") {
                    agreedPrivacy.toggle()
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(uiColor: .secondarySystemBackground))
            )

            Text("잇다는 만 19세 이상만 이용할 수 있는 성인 데이팅 서비스예요. 허위 정보로 가입하면 이용이 제한될 수 있어요.")
                .font(.itdaCaption(11))
                .foregroundStyle(Color.secondary)
                .lineSpacing(2)

            Spacer(minLength: 8)

            PrimaryButton(title: "동의하고 계속", enabled: allAgreed) {
                onNext()
            }
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }
}

struct CheckRow: View {
    let title: String
    let isOn: Bool
    var badge: String? = nil
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isOn ? ItdaTheme.coral : Color.secondary.opacity(0.45))
                Text(title)
                    .font(.itdaBody(14))
                Spacer(minLength: 6)
                if let badge = badge {
                    Text(badge)
                        .font(.itdaCaption(10))
                        .foregroundStyle(Color.secondary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Step 4. 프로필 기본 입력

struct ProfileSetupStepView: View {
    @Binding var draft: MyProfile
    var onFinish: () -> Void

    @State private var photoItem: PhotosPickerItem?
    @State private var loadingPhoto = false

    private var canFinish: Bool {
        !draft.nickname.trimmingCharacters(in: .whitespaces).isEmpty && draft.age >= 19
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                Text("프로필을\n완성해 주세요")
                    .font(.itdaTitle(28))
                    .padding(.top, 18)

                photoSection

                VStack(alignment: .leading, spacing: 8) {
                    Text("닉네임").font(.itdaCaption(12)).foregroundStyle(Color.secondary)
                    RoundedField(placeholder: "잇다에서 사용할 이름", text: $draft.nickname)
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
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {
                PrimaryButton(title: "잇다 시작하기", systemImage: "sparkles", enabled: canFinish) {
                    onFinish()
                }
                .padding(.horizontal, 22)
                .padding(.top, 10)
                .padding(.bottom, 10)
            }
            .background(.ultraThinMaterial)
        }
    }

    // MARK: 프로필 사진

    private var photoSection: some View {
        VStack(spacing: 10) {
            PhotosPicker(selection: $photoItem, matching: .images) {
                VStack(spacing: 10) {
                    ZStack(alignment: .bottomTrailing) {
                        AvatarView(
                            name: draft.nickname,
                            colors: draft.colors,
                            symbol: draft.symbol,
                            size: 104,
                            photoData: draft.photoData
                        )
                        .overlay(Circle().stroke(ItdaTheme.coral.opacity(0.35), lineWidth: 2))

                        Image(systemName: draft.photoData == nil ? "plus" : "camera.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.white)
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(ItdaTheme.coral))
                            .overlay(Circle().stroke(Color(uiColor: .systemBackground), lineWidth: 2.5))
                    }

                    HStack(spacing: 6) {
                        Text(draft.photoData == nil ? "프로필 사진 추가" : "사진 바꾸기")
                            .font(.itdaHeadline(13))
                            .foregroundStyle(ItdaTheme.coral)
                        if loadingPhoto {
                            ProgressView()
                                .scaleEffect(0.7)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.plain)
            .onChange(of: photoItem) { newItem in
                loadPhoto(newItem)
            }

            Text("앨범에서 사진을 고르면 매칭 카드와 프로필에 바로 보여요. 나중에 바꿀 수 있어요.")
                .font(.itdaCaption(11))
                .foregroundStyle(Color.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 4)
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

// MARK: - Shared pickers

struct AgeStepperRow: View {
    @Binding var age: Int

    var body: some View {
        HStack(spacing: 0) {
            Button {
                if age > 19 { age -= 1 }
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(age > 19 ? ItdaTheme.coral : Color.secondary.opacity(0.4))
                    .frame(width: 52, height: 46)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Text("\(age)세")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .frame(maxWidth: .infinity)

            Button {
                if age < 70 { age += 1 }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(age < 70 ? ItdaTheme.coral : Color.secondary.opacity(0.4))
                    .frame(width: 52, height: 46)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }
}

struct InterestPicker: View {
    @Binding var selected: [String]
    var limit: Int = 5

    private let columns = [GridItem(.adaptive(minimum: 72), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(SampleData.interestPool, id: \.self) { interest in
                ChipView(text: interest, selected: selected.contains(interest), action: {
                    toggle(interest)
                })
            }
        }
    }

    private func toggle(_ interest: String) {
        if selected.contains(interest) {
            selected.removeAll { $0 == interest }
        } else if selected.count < limit {
            selected.append(interest)
        }
    }
}
