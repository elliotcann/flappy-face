import UIKit
import Vision

class FaceManager {
    static let shared = FaceManager()
    private let key = "savedFaceImage"

    private init() {}

    func savedFace() -> UIImage? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return UIImage(data: data)
    }

    func saveFace(_ image: UIImage) {
        if let data = image.pngData() {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    /// Detects the first face in `image`, crops and returns a circular face image.
    /// Falls back to centre-crop if no face detected.
    func cropFace(from image: UIImage, completion: @escaping (UIImage?) -> Void) {
        guard let cgImage = image.cgImage else { completion(nil); return }

        let request = VNDetectFaceRectanglesRequest { req, _ in
            DispatchQueue.main.async {
                let cropped: UIImage
                if let obs = req.results?.first as? VNFaceObservation {
                    cropped = self.crop(image: image, cgImage: cgImage, boundingBox: obs.boundingBox)
                } else {
                    // Centre square crop fallback
                    let side = min(image.size.width, image.size.height)
                    let rect = CGRect(x: (image.size.width - side) / 2,
                                     y: (image.size.height - side) / 2,
                                     width: side, height: side)
                    cropped = self.squareCrop(image: image, rect: rect)
                }
                completion(self.circularImage(cropped))
            }
        }

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }

    // Vision bounding box is in normalised coords with origin bottom-left
    private func crop(image: UIImage, cgImage: CGImage, boundingBox: CGRect) -> UIImage {
        let w = image.size.width
        let h = image.size.height

        // Expand box 40% for forehead/chin
        let expand: CGFloat = 0.40
        let bx = max(0, boundingBox.minX - boundingBox.width * expand / 2) * w
        let bw = min(w, boundingBox.width * (1 + expand)) * w
        let by = max(0, boundingBox.minY - boundingBox.height * expand / 2) * h
        let bh = min(h, boundingBox.height * (1 + expand)) * h

        // Flip Y (Vision uses bottom-left origin)
        let flippedY = h - by - bh
        let side = max(bw, bh)
        let cx = max(0, bx + (bw - side) / 2)
        let cy = max(0, flippedY + (bh - side) / 2)
        let cropRect = CGRect(x: cx, y: cy, width: min(side, w - cx), height: min(side, h - cy))
        return squareCrop(image: image, rect: cropRect)
    }

    private func squareCrop(image: UIImage, rect: CGRect) -> UIImage {
        let scale = image.scale
        let scaledRect = CGRect(x: rect.origin.x * scale, y: rect.origin.y * scale,
                                width: rect.size.width * scale, height: rect.size.height * scale)
        guard let cgImage = image.cgImage?.cropping(to: scaledRect) else { return image }
        return UIImage(cgImage: cgImage, scale: scale, orientation: image.imageOrientation)
    }

    private func circularImage(_ image: UIImage) -> UIImage {
        let size = image.size
        UIGraphicsBeginImageContextWithOptions(size, false, image.scale)
        let ctx = UIGraphicsGetCurrentContext()!
        ctx.addEllipse(in: CGRect(origin: .zero, size: size))
        ctx.clip()
        image.draw(in: CGRect(origin: .zero, size: size))
        let result = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result ?? image
    }
}
