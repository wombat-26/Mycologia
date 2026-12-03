import SwiftUI
import UIKit
import ImageIO

/// Loads the bundled plates. Full sheets are downsampled with ImageIO so that only the
/// pixels a screen needs are decoded; thumbnails come from the pre-rendered Thumb files.
enum PlateImages {
    enum Variant: Sendable { case thumb, full }

    /// `key` is Plate.key: 1–90 for the First Series, 1001–1050 for the Second ("S2Plate01").
    static func url(for key: Int, variant: Variant) -> URL? {
        let prefix = key > 1000 ? "S2" : ""
        let name = prefix + String(format: variant == .thumb ? "Thumb%02d" : "Plate%02d", key % 1000)
        if let url = Bundle.main.url(forResource: name, withExtension: "jpg") { return url }
        let folder = variant == .thumb ? "Thumbs" : "Plates"
        return Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: folder)
    }

    nonisolated static func decode(url: URL, maxPixel: CGFloat) -> UIImage? {
        let options = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithURL(url as CFURL, options) else { return nil }
        let thumbOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel
        ] as CFDictionary
        guard let cg = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbOptions) else { return nil }
        return UIImage(cgImage: cg)
    }
}

@MainActor
final class PlateImageCache {
    static let shared = PlateImageCache()
    private let cache = NSCache<NSString, UIImage>()

    private init() { cache.countLimit = 140 }

    func cached(_ key: String) -> UIImage? { cache.object(forKey: key as NSString) }

    func image(for n: Int, variant: PlateImages.Variant, maxPixel: CGFloat) async -> UIImage? {
        let key = "\(n)-\(variant == .thumb ? "t" : "f")-\(Int(maxPixel))"
        if let hit = cache.object(forKey: key as NSString) { return hit }
        guard let url = PlateImages.url(for: n, variant: variant) else { return nil }
        let image = await Task.detached(priority: .userInitiated) {
            PlateImages.decode(url: url, maxPixel: maxPixel)
        }.value
        if let image { cache.setObject(image, forKey: key as NSString) }
        return image
    }
}

/// Asynchronously loaded plate image with a paper-coloured placeholder of the right aspect.
struct PlateImageView: View {
    let plate: Plate
    var variant: PlateImages.Variant = .thumb
    var maxPixel: CGFloat = 640
    var contentMode: ContentMode = .fit

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity)
            } else {
                Rectangle()
                    .fill(Theme.paperDeep)
                    .aspectRatio(plate.aspect, contentMode: contentMode)
            }
        }
        .task(id: "\(plate.key)-\(maxPixel)") {
            let key = "\(plate.key)-\(variant == .thumb ? "t" : "f")-\(Int(maxPixel))"
            if let hit = PlateImageCache.shared.cached(key) { image = hit; return }
            let loaded = await PlateImageCache.shared.image(for: plate.key, variant: variant, maxPixel: maxPixel)
            withAnimation(.easeOut(duration: 0.25)) { image = loaded }
        }
        .accessibilityLabel(Text(plate.latin))
    }
}
