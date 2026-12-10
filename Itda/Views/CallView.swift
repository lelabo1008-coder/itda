import SwiftUI
import AVFoundation
import Combine
import UIKit

// MARK: - 통화 종류

enum CallKind: String, Identifiable {
    case voice
    case video

    var id: String { rawValue }

    var title: String {
        switch self {
        case .voice: return "보이스톡"
        case .video: return "영상통화"
        }
    }

    var systemIcon: String {
        switch self {
        case .voice: return "phone.fill"
        case .video: return "video.fill"
        }
    }

    var logIcon: String {
        switch self {
        case .voice: return "📞"
        case .video: return "📹"
        }
    }
}

struct CallSession: Identifiable {
    let id = UUID()
    let profile: DatingProfile
    let kind: CallKind
}

// MARK: - 통화 화면 (보이스톡 / 영상통화)

struct CallView: View {
    let profile: DatingProfile
    let kind: CallKind
    /// 통화가 끝났을 때 채팅방에 남길 기록 문구를 돌려준다.
    var onFinish: (String) -> Void

    @Environment(\.dismiss) private var dismiss

    @StateObject private var camera = CameraController()
    @State private var connected = false
    @State private var seconds = 0
    @State private var muted = false
    @State private var speakerOn = true
    @State private var cameraOn = true
    @State private var ending = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var durationText: String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private var statusText: String {
        connected ? durationText : "연결 중..."
    }

    var body: some View {
        ZStack {
            background

            VStack(spacing: 0) {
                header
                Spacer(minLength: 12)
                peerInfo
                Spacer(minLength: 12)
                controls
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)

            if kind == .video {
                selfPreview
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 74)
                    .padding(.trailing, 20)
            }
        }
        .onAppear(perform: startCall)
        .onDisappear { camera.stop() }
        .onReceive(ticker) { _ in
            guard connected, !ending else { return }
            seconds += 1
        }
    }

    // MARK: 배경

    private var background: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: 0x160C12), Color(hex: 0x2A1720), Color(hex: 0x0B0709)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [ItdaTheme.coral.opacity(0.32), Color.clear],
                center: UnitPoint(x: 0.5, y: 0.38),
                startRadius: 20,
                endRadius: 320
            )
            .ignoresSafeArea()

            if isCameraLive {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
                LinearGradient(
                    colors: [Color.black.opacity(0.55), Color.black.opacity(0.15), Color.black.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            }
        }
    }

    private var isCameraLive: Bool {
        kind == .video && cameraOn && camera.available
    }

    // MARK: 상단

    private var header: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: kind.systemIcon)
                    .font(.system(size: 10, weight: .bold))
                Text("잇다 \(kind.title)")
                    .font(.itdaCaption(12))
            }
            .foregroundStyle(Color.white.opacity(0.85))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Capsule().fill(Color.white.opacity(0.14)))

            Spacer(minLength: 8)

            HStack(spacing: 6) {
                Circle()
                    .fill(connected ? ItdaTheme.mint : Color.white.opacity(0.45))
                    .frame(width: 6, height: 6)
                Text(connected ? "연결됨" : "연결 중")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.8))
            }
        }
    }

    // MARK: 상대 정보

    private var peerInfo: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(ItdaTheme.gradient(for: profile.colors))
                    .frame(width: 146, height: 146)
                    .shadow(color: Color.black.opacity(0.45), radius: 28, x: 0, y: 16)

                Image(systemName: profile.symbol)
                    .font(.system(size: 56, weight: .light))
                    .foregroundStyle(Color.white.opacity(0.92))
            }
            .overlay(
                Circle().stroke(Color.white.opacity(0.22), lineWidth: 2)
            )

            VStack(spacing: 6) {
                Text(profile.name)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.white)

                Text(statusText)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.82))
                    .monospacedDigit()

                Text("\(profile.region) · \(String(format: "%.1fkm", profile.distanceKm))")
                    .font(.itdaCaption(11))
                    .foregroundStyle(Color.white.opacity(0.6))
            }
        }
    }

    // MARK: 내 카메라 (영상통화)

    private var selfPreview: some View {
        ZStack {
            if isCameraLive {
                CameraPreview(session: camera.session)
            } else {
                ZStack {
                    LinearGradient(
                        colors: [Color(hex: 0x2A1720), Color(hex: 0x120B10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "video.slash.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.85))
                }
            }
        }
        .frame(width: 104, height: 148)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.28), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.35), radius: 14, x: 0, y: 8)
    }

    // MARK: 하단 버튼

    private var controls: some View {
        VStack(spacing: 24) {
            HStack(spacing: 18) {
                callButton(
                    icon: muted ? "mic.slash.fill" : "mic.fill",
                    label: muted ? "음소거됨" : "음소거",
                    active: muted
                ) {
                    muted.toggle()
                    Haptics.impact(.light)
                }

                callButton(
                    icon: speakerOn ? "speaker.wave.2.fill" : "speaker.slash.fill",
                    label: speakerOn ? "스피커" : "이어피스",
                    active: speakerOn
                ) {
                    speakerOn.toggle()
                    Haptics.impact(.light)
                }

                if kind == .video {
                    callButton(
                        icon: cameraOn ? "video.fill" : "video.slash.fill",
                        label: cameraOn ? "카메라" : "카메라 꺼짐",
                        active: cameraOn
                    ) {
                        cameraOn.toggle()
                        Haptics.impact(.light)
                    }

                    callButton(
                        icon: "arrow.triangle.2.circlepath.camera",
                        label: "전환",
                        active: false
                    ) {
                        camera.flip()
                        Haptics.impact(.light)
                    }
                }
            }

            VStack(spacing: 8) {
                Button(action: endCall) {
                    Image(systemName: "phone.down.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: 72, height: 72)
                        .background(Circle().fill(Color(hex: 0xE23B4E)))
                        .shadow(color: Color(hex: 0xE23B4E).opacity(0.45), radius: 18, x: 0, y: 8)
                }
                .buttonStyle(.plain)

                Text("종료")
                    .font(.itdaCaption(11))
                    .foregroundStyle(Color.white.opacity(0.7))
            }
        }
    }

    private func callButton(icon: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(active ? 1 : 0.88))
                    .frame(width: 58, height: 58)
                    .background(
                        Circle().fill(active ? Color.white.opacity(0.28) : Color.white.opacity(0.13))
                    )
                    .overlay(Circle().stroke(Color.white.opacity(0.16), lineWidth: 1))
                Text(label)
                    .font(.itdaCaption(10))
                    .foregroundStyle(Color.white.opacity(0.75))
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: 동작

    private func startCall() {
        Haptics.impact(.medium)
        if kind == .video {
            camera.prepare(position: .front)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            guard !ending else { return }
            connected = true
            Haptics.impact(.light)
        }
    }

    private func endCall() {
        guard !ending else { return }
        ending = true
        if connected {
            onFinish("\(kind.logIcon) \(kind.title) 통화 · \(durationText)")
        } else {
            onFinish("\(kind.logIcon) \(kind.title) 통화 (연결 안 됨)")
        }
        Haptics.impact(.medium)
        dismiss()
    }
}

// MARK: - 카메라

final class CameraController: ObservableObject {
    let session = AVCaptureSession()
    @Published var available = false

    private let queue = DispatchQueue(label: "com.mino.itda.camera")
    private var prepared = false

    func prepare(position: AVCaptureDevice.Position) {
        guard !prepared else { return }
        prepared = true

        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            guard let self = self else { return }
            guard granted else {
                DispatchQueue.main.async { self.available = false }
                return
            }
            self.configure(position: position)
        }

        AVCaptureDevice.requestAccess(for: .audio) { _ in }
    }

    private func configure(position: AVCaptureDevice.Position) {
        queue.async { [weak self] in
            guard let self = self else { return }

            self.session.beginConfiguration()
            self.session.sessionPreset = .high

            var addedVideo = false
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
               let input = try? AVCaptureDeviceInput(device: device),
               self.session.canAddInput(input) {
                self.session.addInput(input)
                addedVideo = true
            }

            if let audio = AVCaptureDevice.default(for: .audio),
               let audioInput = try? AVCaptureDeviceInput(device: audio),
               self.session.canAddInput(audioInput) {
                self.session.addInput(audioInput)
            }

            self.session.commitConfiguration()

            if addedVideo {
                self.session.startRunning()
            }

            DispatchQueue.main.async {
                self.available = addedVideo
            }
        }
    }

    func flip() {
        queue.async { [weak self] in
            guard let self = self else { return }
            guard let current = self.session.inputs
                .compactMap({ $0 as? AVCaptureDeviceInput })
                .first(where: { $0.device.hasMediaType(.video) }) else { return }

            let next: AVCaptureDevice.Position = current.device.position == .front ? .back : .front
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: next),
                  let input = try? AVCaptureDeviceInput(device: device) else { return }

            self.session.beginConfiguration()
            self.session.removeInput(current)
            if self.session.canAddInput(input) {
                self.session.addInput(input)
            }
            self.session.commitConfiguration()
        }
    }

    func stop() {
        queue.async { [weak self] in
            guard let self = self else { return }
            if self.session.isRunning {
                self.session.stopRunning()
            }
        }
    }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

        var previewLayer: AVCaptureVideoPreviewLayer {
            // layerClass가 AVCaptureVideoPreviewLayer이므로 안전하다.
            layer as! AVCaptureVideoPreviewLayer
        }
    }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.backgroundColor = .black
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        if uiView.previewLayer.session !== session {
            uiView.previewLayer.session = session
        }
    }
}
