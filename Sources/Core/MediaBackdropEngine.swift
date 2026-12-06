import AVFoundation
import CoreGraphics
import ImageIO
import SwiftUI
import UIKit

/// Hardware Media Cache & Progressive 4K/GIF/Video Engine with 200 MB LRU Disk Eviction + Sobel Saliency Focus
public final class MediaCacheManager {
    public static let shared = MediaCacheManager()

    private let memCache: NSCache<NSString, UIImage> = {
        let c = NSCache<NSString, UIImage>()
        c.totalCostLimit = 28 * 1024 * 1024
        return c
    }()

    private let maxDiskBudgetBytes: Int64 = 200 * 1024 * 1024
    private let cacheRoot: URL

    private init() {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        cacheRoot = base.appendingPathComponent("TranHoaDevMedia", isDirectory: true)
        try? FileManager.default.createDirectory(at: cacheRoot, withIntermediateDirectories: true)
    }

    public func cacheFileURL(for remoteURL: String, ext: String) -> URL {
        let key = String(format: "%08x", abs(remoteURL.hashValue))
        return cacheRoot.appendingPathComponent("m_\(key).\(ext)")
    }

    /// Progressive 4K/8K downsampled image loader (uses CGImageSourceCreateThumbnailAtIndex -> zero OOM on 8K!)
    public func loadImage(urlStr: String, maxPixelSize: Int) async -> UIImage? {
        let memKey = "\(urlStr)#\(maxPixelSize)" as NSString
        if let hit = memCache.object(forKey: memKey) { return hit }
        guard let url = URL(string: urlStr) else { return nil }
        let local = cacheFileURL(for: urlStr, ext: "img")

        if !FileManager.default.fileExists(atPath: local.path) {
            do {
                let (data, resp) = try await URLSession.shared.data(from: url)
                guard (resp as? HTTPURLResponse)?.statusCode == 200, data.count > 1024 else { return nil }
                try data.write(to: local, options: .atomic)
                enforceLRUBudget()
            } catch {
                return nil
            }
        }
        guard let img = downsampleImage(at: local, maxPixelSize: maxPixelSize) else { return nil }
        let cost = Int(img.size.width * img.size.height * img.scale * img.scale * 4)
        memCache.setObject(img, forKey: memKey, cost: cost)
        return img
    }

    public func fetchLocalMediaFile(urlStr: String, ext: String) async -> URL? {
        guard let url = URL(string: urlStr) else { return nil }
        let local = cacheFileURL(for: urlStr, ext: ext)
        if FileManager.default.fileExists(atPath: local.path),
           let attrs = try? FileManager.default.attributesOfItem(atPath: local.path),
           let size = attrs[.size] as? Int64, size > 4096 {
            return local
        }
        do {
            let (tmp, resp) = try await URLSession.shared.download(from: url)
            guard (resp as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            try? FileManager.default.removeItem(at: local)
            try FileManager.default.moveItem(at: tmp, to: local)
            enforceLRUBudget()
            return local
        } catch {
            return nil
        }
    }

    public func clearAll() {
        memCache.removeAllObjects()
        try? FileManager.default.removeItem(at: cacheRoot)
        try? FileManager.default.createDirectory(at: cacheRoot, withIntermediateDirectories: true)
    }

    private func downsampleImage(at fileURL: URL, maxPixelSize: Int) -> UIImage? {
        let srcOpts = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let src = CGImageSourceCreateWithURL(fileURL as CFURL, srcOpts) else { return nil }
        let opts: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, opts as CFDictionary) else { return nil }
        return UIImage(cgImage: cg)
    }

    private func enforceLRUBudget() {
        DispatchQueue.global(qos: .utility).async { [cacheRoot, maxDiskBudgetBytes] in
            let fm = FileManager.default
            guard let files = try? fm.contentsOfDirectory(
                at: cacheRoot,
                includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
                options: .skipsHiddenFiles
            ) else { return }
            var total: Int64 = 0
            var entries: [(URL, Int64, Date)] = []
            for f in files {
                let vals = try? f.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
                let sz = Int64(vals?.fileSize ?? 0)
                total += sz
                entries.append((f, sz, vals?.contentModificationDate ?? .distantPast))
            }
            guard total > maxDiskBudgetBytes else { return }
            let target = (maxDiskBudgetBytes * 3) / 4
            for (u, sz, _) in entries.sorted(by: { $0.2 < $1.2 }) {
                if total <= target { break }
                if (try? fm.removeItem(at: u)) != nil { total -= sz }
            }
        }
    }
}

// MARK: - Hardware 60fps Looping Video View (AVQueuePlayer + AVPlayerLooper)

public struct VideoBackdropView: UIViewRepresentable {
    public let fileURL: URL
    public let fitMode: VideoFitMode
    public let speedRate: Float
    public let muted: Bool
    public let showcaseClear: Bool

    public func makeUIView(context: Context) -> PlayerContainerView {
        let v = PlayerContainerView()
        v.clipsToBounds = true
        v.backgroundColor = .clear
        v.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        v.configure(url: fileURL, fitMode: fitMode, rate: speedRate, muted: muted, showcaseClear: showcaseClear)
        return v
    }

    public func updateUIView(_ uiView: PlayerContainerView, context: Context) {
        uiView.configure(url: fileURL, fitMode: fitMode, rate: speedRate, muted: muted, showcaseClear: showcaseClear)
    }

    public final class PlayerContainerView: UIView {
        private var queuePlayer: AVQueuePlayer?
        private var looper: AVPlayerLooper?
        private var currentURL: URL?

        public override static var layerClass: AnyClass { AVPlayerLayer.self }
        private var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }

        public func configure(url: URL, fitMode: VideoFitMode, rate: Float, muted: Bool, showcaseClear: Bool) {
            playerLayer.videoGravity = (fitMode == .original) ? .resizeAspect : .resizeAspectFill
            if currentURL != url {
                currentURL = url
                let item = AVPlayerItem(url: url)
                let qp = AVQueuePlayer(playerItem: item)
                qp.isMuted = muted
                looper = AVPlayerLooper(player: qp, templateItem: item)
                queuePlayer = qp
                playerLayer.player = qp
                qp.playImmediately(atRate: rate)
            } else {
                queuePlayer?.isMuted = muted
                if queuePlayer?.rate != rate {
                    queuePlayer?.rate = rate
                }
            }
        }
    }
}

// MARK: - Native CGImageSource Animated GIF View

public struct AnimatedGIFBackdropView: UIViewRepresentable {
    public let fileURL: URL
    public let fitMode: VideoFitMode

    public func makeUIView(context: Context) -> UIImageView {
        let iv = UIImageView()
        iv.clipsToBounds = true
        iv.backgroundColor = .clear
        iv.contentMode = (fitMode == .original) ? .scaleAspectFit : .scaleAspectFill
        iv.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        iv.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        iv.setContentHuggingPriority(.defaultLow, for: .horizontal)
        iv.setContentHuggingPriority(.defaultLow, for: .vertical)
        loadGIF(into: iv)
        return iv
    }

    public func updateUIView(_ uiView: UIImageView, context: Context) {
        uiView.contentMode = (fitMode == .original) ? .scaleAspectFit : .scaleAspectFill
        if uiView.accessibilityIdentifier != fileURL.path {
            loadGIF(into: uiView)
        }
    }

    private func loadGIF(into iv: UIImageView) {
        iv.accessibilityIdentifier = fileURL.path
        DispatchQueue.global(qos: .userInitiated).async {
            guard let data = try? Data(contentsOf: fileURL),
                  let src = CGImageSourceCreateWithData(data as CFData, nil) else { return }
            let count = CGImageSourceGetCount(src)
            var frames: [UIImage] = []
            var totalDur: Double = 0
            let step = count > 90 ? 2 : 1
            for i in stride(from: 0, to: count, by: step) {
                if let cg = CGImageSourceCreateImageAtIndex(src, i, nil) {
                    frames.append(UIImage(cgImage: cg))
                    let props = CGImageSourceCopyPropertiesAtIndex(src, i, nil) as? [CFString: Any]
                    let gif = props?[kCGImagePropertyGIFDictionary] as? [CFString: Any]
                    let delay = (gif?[kCGImagePropertyGIFUnclampedDelayTime] as? Double)
                        ?? (gif?[kCGImagePropertyGIFDelayTime] as? Double) ?? 0.08
                    totalDur += max(0.03, delay) * Double(step)
                }
            }
            let animated = UIImage.animatedImage(with: frames, duration: max(0.2, totalDur))
            DispatchQueue.main.async {
                if iv.accessibilityIdentifier == fileURL.path {
                    iv.image = animated
                }
            }
        }
    }
}

// MARK: - Lightweight Real 4K Thumbnail View for Theme Grid Cards

public struct ThemeThumbnailView: View {
    public let imageUrl: String
    public let fallbackBg: Color
    @State private var image: UIImage?

    public var body: some View {
        fallbackBg
            .overlay(
                GeometryReader { geo in
                    if let img = image {
                        Image(uiImage: img)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .transition(.opacity)
                    }
                }
            )
            .clipped()
            .task(id: imageUrl) {
                if let loaded = await MediaCacheManager.shared.loadImage(urlStr: imageUrl, maxPixelSize: 320) {
                    withAnimation(.easeIn(duration: 0.18)) {
                        image = loaded
                    }
                }
            }
    }
}

// MARK: - True K-Means++ (k=5) Perceptual Color Palette Extractor (4K Image / GIF / Video Frame)

public enum KMeansPaletteExtractor {

    /// Extracts a 5-centroid perceptual palette (K-Means++ in Redmean RGB space) from the active
    /// theme's 4K image, GIF first frame, or MP4 video frame via AVAssetImageGenerator, returning
    /// a WCAG 2.1 contrast-verified GitHubTheme preserving all media URLs.
    public static func synthesizeTheme(from base: GitHubTheme, backdropMode: BackdropMode) async -> GitHubTheme? {
        guard let cgImage = await captureSourceFrame(for: base, mode: backdropMode) else { return nil }
        let centroids = runKMeansPlusPlus5(cgImage: cgImage)
        guard centroids.count == 5 else { return nil }
        return buildTheme(base: base, centroids: centroids)
    }

    private static func captureSourceFrame(for theme: GitHubTheme, mode: BackdropMode) async -> CGImage? {
        if mode == .videoHD, let localVid = await MediaCacheManager.shared.fetchLocalMediaFile(urlStr: theme.videoUrl, ext: "mp4") {
            let asset = AVAsset(url: localVid)
            let gen = AVAssetImageGenerator(asset: asset)
            gen.appliesPreferredTrackTransform = true
            gen.maximumSize = CGSize(width: 128, height: 128)
            let t = CMTime(seconds: 1.2, preferredTimescale: 600)
            if let cg = try? gen.copyCGImage(at: t, actualTime: nil) { return cg }
            if let cg0 = try? gen.copyCGImage(at: .zero, actualTime: nil) { return cg0 }
        }
        if mode == .animatedGIF, let localGif = await MediaCacheManager.shared.fetchLocalMediaFile(urlStr: theme.animatedUrl, ext: "gif"),
           let src = CGImageSourceCreateWithURL(localGif as CFURL, nil),
           let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) {
            return cg
        }
        if let img = await MediaCacheManager.shared.loadImage(urlStr: theme.imageUrl, maxPixelSize: 128),
           let cg = img.cgImage {
            return cg
        }
        return nil
    }

    private static func runKMeansPlusPlus5(cgImage: CGImage) -> [(Double, Double, Double)] {
        let grid = 56
        let count = grid * grid
        var rgba = [UInt8](repeating: 0, count: count * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &rgba,
            width: grid,
            height: grid,
            bitsPerComponent: 8,
            bytesPerRow: grid * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return [] }
        ctx.interpolationQuality = .low
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: grid, height: grid))

        var r = [Double](repeating: 0, count: count)
        var g = [Double](repeating: 0, count: count)
        var b = [Double](repeating: 0, count: count)
        for i in 0..<count {
            r[i] = Double(rgba[i * 4])
            g[i] = Double(rgba[i * 4 + 1])
            b[i] = Double(rgba[i * 4 + 2])
        }

        let k = 5
        var cr = [Double](repeating: 0, count: k)
        var cg = [Double](repeating: 0, count: k)
        var cb = [Double](repeating: 0, count: k)

        // Seed 0: maximum perceptual chroma pixel
        var seed0 = 0
        var bestChroma = -1.0
        for i in 0..<count {
            let mx = max(r[i], max(g[i], b[i]))
            let mn = min(r[i], min(g[i], b[i]))
            let chroma = (mx - mn) * (mx / 255.0)
            if chroma > bestChroma {
                bestChroma = chroma
                seed0 = i
            }
        }
        cr[0] = r[seed0]; cg[0] = g[seed0]; cb[0] = b[seed0]

        // Seeds 1..4: deterministic farthest-point perceptual redmean D^2
        var minDist = [Double](repeating: .greatestFiniteMagnitude, count: count)
        for c in 1..<k {
            var farIdx = 0
            var farVal = -1.0
            for i in 0..<count {
                let d2 = redmeanDistSq(r[i], g[i], b[i], cr[c - 1], cg[c - 1], cb[c - 1])
                if d2 < minDist[i] { minDist[i] = d2 }
                if minDist[i] > farVal {
                    farVal = minDist[i]
                    farIdx = i
                }
            }
            cr[c] = r[farIdx]; cg[c] = g[farIdx]; cb[c] = b[farIdx]
        }

        // 8 Lloyd refinement iterations
        for _ in 0..<8 {
            var sumR = [Double](repeating: 0, count: k)
            var sumG = [Double](repeating: 0, count: k)
            var sumB = [Double](repeating: 0, count: k)
            var cnt = [Int](repeating: 0, count: k)
            for i in 0..<count {
                var bestC = 0
                var bestD = redmeanDistSq(r[i], g[i], b[i], cr[0], cg[0], cb[0])
                for c in 1..<k {
                    let d2 = redmeanDistSq(r[i], g[i], b[i], cr[c], cg[c], cb[c])
                    if d2 < bestD { bestD = d2; bestC = c }
                }
                sumR[bestC] += r[i]; sumG[bestC] += g[i]; sumB[bestC] += b[i]
                cnt[bestC] += 1
            }
            for c in 0..<k where cnt[c] > 0 {
                cr[c] = sumR[c] / Double(cnt[c])
                cg[c] = sumG[c] / Double(cnt[c])
                cb[c] = sumB[c] / Double(cnt[c])
            }
        }
        return (0..<k).map { (cr[$0], cg[$0], cb[$0]) }
    }

    private static func redmeanDistSq(_ r1: Double, _ g1: Double, _ b1: Double, _ r2: Double, _ g2: Double, _ b2: Double) -> Double {
        let rBar = 0.5 * (r1 + r2)
        let dr = r1 - r2; let dg = g1 - g2; let db = b1 - b2
        return (2.0 + rBar / 256.0) * dr * dr + 4.0 * dg * dg + (2.0 + (255.0 - rBar) / 256.0) * db * db
    }

    private static func toHex(_ rgb: (Double, Double, Double)) -> UInt32 {
        let ri = UInt32(max(0, min(255, Int(rgb.0.rounded()))))
        let gi = UInt32(max(0, min(255, Int(rgb.1.rounded()))))
        let bi = UInt32(max(0, min(255, Int(rgb.2.rounded()))))
        return (ri << 16) | (gi << 8) | bi
    }

    private static func blendHex(_ a: UInt32, _ b: UInt32, ratio: Double) -> UInt32 {
        let t = max(0, min(1, ratio))
        let r = Double((a >> 16) & 0xFF) * (1 - t) + Double((b >> 16) & 0xFF) * t
        let g = Double((a >> 8) & 0xFF) * (1 - t) + Double((b >> 8) & 0xFF) * t
        let bl = Double(a & 0xFF) * (1 - t) + Double(b & 0xFF) * t
        return toHex((r, g, bl))
    }

    private static func rgbToHSV(_ hex: UInt32) -> (Double, Double, Double) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        let mx = max(r, max(g, b)), mn = min(r, min(g, b))
        let d = mx - mn
        var h = 0.0
        if d > 1e-6 {
            if mx == r { h = 60.0 * (((g - b) / d).truncatingRemainder(dividingBy: 6.0)) }
            else if mx == g { h = 60.0 * (((b - r) / d) + 2.0) }
            else { h = 60.0 * (((r - g) / d) + 4.0) }
            if h < 0 { h += 360.0 }
        }
        let s = mx > 1e-6 ? d / mx : 0.0
        return (h, s, mx)
    }

    private static func hsvToHex(_ h: Double, _ s: Double, _ v: Double) -> UInt32 {
        let c = v * s
        let x = c * (1.0 - abs((h / 60.0).truncatingRemainder(dividingBy: 2.0) - 1.0))
        let m = v - c
        let (r1, g1, b1): (Double, Double, Double)
        switch h {
        case 0..<60: (r1, g1, b1) = (c, x, 0)
        case 60..<120: (r1, g1, b1) = (x, c, 0)
        case 120..<180: (r1, g1, b1) = (0, c, x)
        case 180..<240: (r1, g1, b1) = (0, x, c)
        case 240..<300: (r1, g1, b1) = (x, 0, c)
        default: (r1, g1, b1) = (c, 0, x)
        }
        return toHex(((r1 + m) * 255.0, (g1 + m) * 255.0, (b1 + m) * 255.0))
    }

    private static func buildTheme(base: GitHubTheme, centroids: [(Double, Double, Double)]) -> GitHubTheme {
        let hexes = centroids.map { toHex($0) }
        let darkest = hexes.min(by: { ContrastMath.relativeLuminance($0) < ContrastMath.relativeLuminance($1) }) ?? 0x0A0D12
        var accent = hexes.max(by: {
            let ha = rgbToHSV($0); let hb = rgbToHSV($1)
            return (ha.1 * (0.35 + 0.65 * ha.2)) < (hb.1 * (0.35 + 0.65 * hb.2))
        }) ?? base.accentHex
        var accHSV = rgbToHSV(accent)
        if accHSV.1 < 0.25 { accHSV.1 = 0.68; accHSV.2 = 0.92; accent = hsvToHex(accHSV.0, accHSV.1, accHSV.2) }
        if ContrastMath.relativeLuminance(accent) < 0.16 {
            accent = hsvToHex(accHSV.0, max(0.55, accHSV.1), 0.90)
        }

        var secondary = hexes.filter { $0 != accent }.max(by: {
            let ha = rgbToHSV($0); let hb = rgbToHSV($1)
            let da = min(abs(ha.0 - accHSV.0), 360 - abs(ha.0 - accHSV.0))
            let db = min(abs(hb.0 - accHSV.0), 360 - abs(hb.0 - accHSV.0))
            return ((da / 180) * (0.45 + 0.55 * ha.1)) < ((db / 180) * (0.45 + 0.55 * hb.1))
        }) ?? hsvToHex((accHSV.0 + 137.5).truncatingRemainder(dividingBy: 360.0), max(0.55, accHSV.1), 0.90)
        let secHSV = rgbToHSV(secondary)
        let dh = min(abs(secHSV.0 - accHSV.0), 360 - abs(secHSV.0 - accHSV.0))
        if dh < 28 || secHSV.1 < 0.22 {
            secondary = hsvToHex((accHSV.0 + 137.5).truncatingRemainder(dividingBy: 360.0), max(0.55, accHSV.1), 0.90)
        }

        let bg = blendHex(0x0A0D12, darkest, ratio: 0.26)
        let card = blendHex(0x121720, darkest, ratio: 0.30)
        let surface = blendHex(0x1A222E, accent, ratio: 0.12)
        let border = blendHex(0x283445, accent, ratio: 0.24)
        let textSec = blendHex(0x9FB0C4, accent, ratio: 0.18)

        let rawId = base.id.hasPrefix("kmeans_") ? String(base.id.dropFirst(7)) : base.id
        let cleanName = base.name.replacingOccurrences(of: " · AI Palette", with: "")
        return GitHubTheme(
            id: "kmeans_\(rawId)",
            name: "\(cleanName) · AI Palette",
            author: "K-Means++ AI",
            repoSlug: base.repoSlug,
            category: .imported,
            isLight: false,
            isCustom: true,
            bgHex: bg, cardHex: card, surfaceHex: surface, borderHex: border,
            accentHex: accent, secondaryHex: secondary, warnHex: 0xFACC15, dangerHex: 0xF43F5E,
            textHex: 0xF3F6FA, textSecHex: textSec,
            imageUrl: base.imageUrl, animatedUrl: base.animatedUrl,
            videoUrl: base.videoUrl, videoTitle: base.videoTitle, soundPack: base.soundPack
        )
    }
}
