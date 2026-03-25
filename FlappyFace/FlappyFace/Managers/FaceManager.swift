import UIKit
import SpriteKit

class FaceManager {
    static let shared = FaceManager()

    private(set) var faceImage: UIImage?
    private(set) var faceTexture: SKTexture?

    private init() {
        generateDefaultFace()
    }

    func setFace(_ image: UIImage) {
        let cropped = cropToCircle(image)
        self.faceImage = cropped
        self.faceTexture = SKTexture(image: cropped)
    }

    func resetToDefault() {
        generateDefaultFace()
    }

    func getTexture() -> SKTexture {
        return faceTexture ?? SKTexture(imageNamed: "defaultFace")
    }

    private func generateDefaultFace() {
        let size: CGFloat = 128
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let image = renderer.image { ctx in
            let rect = CGRect(x: 0, y: 0, width: size, height: size)

            // Yellow circle
            let circlePath = UIBezierPath(ovalIn: rect.insetBy(dx: 2, dy: 2))
            UIColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 1.0).setFill()
            circlePath.fill()

            // Orange border
            UIColor(red: 0.9, green: 0.65, blue: 0.1, alpha: 1.0).setStroke()
            circlePath.lineWidth = 3
            circlePath.stroke()

            // Left eye
            let leftEye = UIBezierPath(ovalIn: CGRect(x: size * 0.28, y: size * 0.3, width: size * 0.15, height: size * 0.18))
            UIColor.black.setFill()
            leftEye.fill()

            // Right eye
            let rightEye = UIBezierPath(ovalIn: CGRect(x: size * 0.57, y: size * 0.3, width: size * 0.15, height: size * 0.18))
            rightEye.fill()

            // Smile
            let smilePath = UIBezierPath()
            smilePath.move(to: CGPoint(x: size * 0.3, y: size * 0.6))
            smilePath.addQuadCurve(to: CGPoint(x: size * 0.7, y: size * 0.6),
                                   controlPoint: CGPoint(x: size * 0.5, y: size * 0.82))
            UIColor.black.setStroke()
            smilePath.lineWidth = 3.5
            smilePath.lineCapStyle = .round
            smilePath.stroke()
        }
        self.faceImage = image
        self.faceTexture = SKTexture(image: image)
    }

    private func cropToCircle(_ image: UIImage) -> UIImage {
        let size: CGFloat = 256
        let outputSize = CGSize(width: size, height: size)

        let renderer = UIGraphicsImageRenderer(size: outputSize)
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: outputSize)

            // Clip to circle
            let circlePath = UIBezierPath(ovalIn: rect)
            circlePath.addClip()

            // Calculate centered square crop from source image
            let sourceSize = image.size
            let minDim = min(sourceSize.width, sourceSize.height)
            let cropRect = CGRect(
                x: (sourceSize.width - minDim) / 2,
                y: (sourceSize.height - minDim) / 2,
                width: minDim,
                height: minDim
            )

            // Crop and draw
            if let cgImage = image.cgImage,
               let croppedCG = cgImage.cropping(to: cropRect) {
                let croppedImage = UIImage(cgImage: croppedCG, scale: image.scale, orientation: image.imageOrientation)
                croppedImage.draw(in: rect)
            } else {
                image.draw(in: rect)
            }

            // Add subtle border
            UIColor.white.withAlphaComponent(0.8).setStroke()
            let borderPath = UIBezierPath(ovalIn: rect.insetBy(dx: 2, dy: 2))
            borderPath.lineWidth = 4
            borderPath.stroke()
        }
    }
}
