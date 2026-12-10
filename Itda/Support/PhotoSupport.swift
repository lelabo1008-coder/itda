import Foundation
import UIKit

// MARK: - 프로필 사진 처리

enum PhotoSupport {
    /// 앨범에서 고른 사진을 앱 저장용 크기로 줄인다. (긴 변 640px, JPEG)
    /// - 사진이 너무 크면 UserDefaults 저장 용량이 커지므로 압축해서 보관한다.
    static func compress(_ data: Data, maxDimension: CGFloat = 640, quality: CGFloat = 0.82) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let width = image.size.width
        let height = image.size.height
        guard width > 0, height > 0 else { return nil }

        let longest = max(width, height)
        let ratio = min(1, maxDimension / longest)
        let target = CGSize(
            width: max(1, (width * ratio).rounded()),
            height: max(1, (height * ratio).rounded())
        )

        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true
        let renderer = UIGraphicsImageRenderer(size: target, format: format)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
        return resized.jpegData(compressionQuality: quality)
    }

    static func image(from data: Data?) -> UIImage? {
        guard let data = data else { return nil }
        return UIImage(data: data)
    }
}

// MARK: - 햅틱

enum Haptics {
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
}
