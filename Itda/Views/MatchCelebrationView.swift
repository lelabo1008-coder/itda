import SwiftUI
import UIKit

// MARK: - 매칭 성공 풀스크린 연출
//
// 미니앱 미리보기(mini-apps/itda-preview/index.html)의 풀스크린 매칭 연출과 같은 콘셉트:
// 딥 버건디 그라데이션 배경 → 두 아바타가 양쪽에서 등장 → 빛나는 실이 곡선으로 이어짐 →
// 가운데 하트 매듭이 맥박처럼 뛰고 파티클이 퍼짐 → 하단에 대화하기/둘러보기 버튼.

struct MatchCelebrationView: View {
    @EnvironmentObject private var store: AppStore

    let profile: DatingProfile
    var onChat: () -> Void
    var onClose: () -> Void

    @State private var contentIn = false
    @State private var avatarsIn = false
    @State private var threadProgress: CGFloat = 0
    @State private var knotIn = false
    @State private var pulse = false
    @State private var particlesArmed = false
    @State private var particlesBurst = false
    @State private var particles: [MatchParticle] = MatchParticle.makeBurst()

    private var myProfile: MyProfile { store.data.profile }

    var body: some View {
        ZStack {
            MatchAuroraBackground()

            ForEach(particles) { particle in
                Text(particle.symbol)
                    .font(.system(size: particle.size))
                    .offset(
                        x: particlesBurst ? particle.dx : 0,
                        y: particlesBurst ? particle.dy : 0
                    )
                    .scaleEffect(particlesBurst ? 1.15 : 0.35)
                    .rotationEffect(.degrees(particlesBurst ? particle.rotation : 0))
                    .opacity(particlesBurst ? 0 : (particlesArmed ? 1 : 0))
                    .animation(.easeOut(duration: 1.5).delay(particle.delay), value: particlesBurst)
                    .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                Spacer(minLength: 16)
                hero
                Spacer(minLength: 16)
                actions
            }
            .padding(.horizontal, 26)
            .padding(.top, 30)
            .padding(.bottom, 18)
            .opacity(contentIn ? 1 : 0)
            .scaleEffect(contentIn ? 1 : 0.96)
        }
        .onAppear(perform: runSequence)
    }

    // MARK: 중앙 히어로

    private var hero: some View {
        VStack(spacing: 12) {
            Text("ITDA MATCH")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .tracking(3.5)
                .foregroundStyle(Color(hex: 0xFFD6E0))

            Text("서로 이어졌어요!")
                .font(.system(size: 33, weight: .black, design: .rounded))
                .foregroundStyle(Color.white)

            Text("\(profile.name) 님과 서로 좋아요를 보냈어요")
                .font(.itdaBody(15))
                .foregroundStyle(Color.white.opacity(0.86))
                .multilineTextAlignment(.center)

            avatars
                .padding(.top, 26)
                .padding(.bottom, 14)

            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 11, weight: .bold))
                Text("잇다가 두 사람을 이었어요")
                    .font(.itdaCaption(12))
            }
            .foregroundStyle(Color.white.opacity(0.68))
        }
    }

    private var avatars: some View {
        ZStack {
            ThreadShape()
                .trim(from: 0, to: threadProgress)
                .stroke(
                    LinearGradient(
                        colors: [Color(hex: 0xFF758F), Color.white, Color(hex: 0xFF758F)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    style: StrokeStyle(lineWidth: 3.6, lineCap: .round)
                )
                .shadow(color: Color(hex: 0xFF758F).opacity(0.85), radius: 9)
                .shadow(color: Color(hex: 0xFF4D6D).opacity(0.45), radius: 18)

            HStack(spacing: 0) {
                AvatarView(
                    name: myProfile.nickname,
                    colors: myProfile.colors,
                    symbol: "person.fill",
                    size: 88,
                    photoData: myProfile.photoData
                )
                .overlay(Circle().stroke(Color.white.opacity(0.92), lineWidth: 3.5))
                .shadow(color: Color.black.opacity(0.42), radius: 16, x: 0, y: 10)
                .offset(x: avatarsIn ? 0 : -34)
                .scaleEffect(avatarsIn ? 1 : 0.8)
                .opacity(avatarsIn ? 1 : 0)

                Spacer(minLength: 0)

                AvatarView(
                    name: profile.name,
                    colors: profile.colors,
                    symbol: profile.symbol,
                    size: 88
                )
                .overlay(Circle().stroke(Color.white.opacity(0.92), lineWidth: 3.5))
                .shadow(color: Color.black.opacity(0.42), radius: 16, x: 0, y: 10)
                .offset(x: avatarsIn ? 0 : 34)
                .scaleEffect(avatarsIn ? 1 : 0.8)
                .opacity(avatarsIn ? 1 : 0)
            }

            knot
        }
        .frame(width: 280, height: 104)
    }

    private var knot: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.55), lineWidth: 2)
                .frame(width: 42, height: 42)
                .scaleEffect(pulse ? 2.2 : 1)
                .opacity(pulse ? 0 : 0.55)
                .animation(.easeOut(duration: 1.25).repeatForever(autoreverses: false), value: pulse)

            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFF758F), Color(hex: 0xFF4D6D)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 42, height: 42)
                .overlay(
                    Image(systemName: "heart.fill")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Color.white)
                )
                .shadow(color: Color(hex: 0xFF4D6D).opacity(0.6), radius: 12)
                .scaleEffect(knotIn ? 1 : 0.01)
                .opacity(knotIn ? 1 : 0)
                .animation(.spring(response: 0.4, dampingFraction: 0.55), value: knotIn)
        }
    }

    // MARK: 하단 버튼

    private var actions: some View {
        VStack(spacing: 10) {
            Button(action: onChat) {
                HStack(spacing: 8) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 14, weight: .bold))
                    Text("바로 대화하기")
                        .font(.itdaHeadline(16))
                }
                .foregroundStyle(Color(hex: 0x7A1C33))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.white)
                )
                .shadow(color: Color.black.opacity(0.28), radius: 18, x: 0, y: 10)
            }
            .buttonStyle(.plain)

            Button(action: onClose) {
                Text("계속 둘러보기")
                    .font(.itdaHeadline(14))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.30), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
        .opacity(contentIn ? 1 : 0)
    }

    // MARK: 연출 타임라인

    private func runSequence() {
        Haptics.success()

        withAnimation(.easeOut(duration: 0.35)) {
            contentIn = true
        }
        withAnimation(.spring(response: 0.66, dampingFraction: 0.72).delay(0.05)) {
            avatarsIn = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
            withAnimation(.easeOut(duration: 0.9)) {
                threadProgress = 1
            }
            Haptics.impact(.light)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.02) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                knotIn = true
            }
            pulse = true
            Haptics.impact(.medium)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.14) {
            particlesArmed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
                particlesBurst = true
                Haptics.impact(.light)
            }
        }
    }
}

// MARK: - 빛나는 곡선 실 (미니앱 SVG path와 동일한 곡선)

struct ThreadShape: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 280
        let sy = rect.height / 104

        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy)
        }

        var path = Path()
        path.move(to: point(46, 52))
        path.addCurve(to: point(140, 52), control1: point(78, 6), control2: point(118, 6))
        path.addCurve(to: point(234, 52), control1: point(162, 98), control2: point(202, 98))
        return path
    }
}

// MARK: - 파티클

struct MatchParticle: Identifiable {
    let id: Int
    let symbol: String
    let dx: CGFloat
    let dy: CGFloat
    let rotation: Double
    let delay: Double
    let size: CGFloat

    static func makeBurst(count: Int = 26) -> [MatchParticle] {
        let symbols = ["💘", "✨", "💖", "🌸", "💫", "♥", "🎉"]
        return (0..<count).map { index in
            let angle = (Double.pi * 2 * Double(index)) / Double(count) + Double.random(in: -0.18...0.18)
            let distance = CGFloat.random(in: 110...250)
            return MatchParticle(
                id: index,
                symbol: symbols[index % symbols.count],
                dx: CGFloat(cos(angle)) * distance,
                dy: CGFloat(sin(angle)) * distance - 30,
                rotation: Double.random(in: -170...170),
                delay: Double.random(in: 0...0.16),
                size: CGFloat.random(in: 15...24)
            )
        }
    }
}

// MARK: - 배경

struct MatchAuroraBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x4A1024), Color(hex: 0x1A0A10), Color(hex: 0x0B0608)],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [Color(hex: 0x8E2A44).opacity(0.9), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.42),
                startRadius: 10,
                endRadius: 380
            )

            RadialGradient(
                colors: [Color(hex: 0xFF758F).opacity(0.22), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.46),
                startRadius: 8,
                endRadius: 210
            )
        }
        .ignoresSafeArea()
    }
}
