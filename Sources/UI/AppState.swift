import Combine
import Foundation
import SwiftUI
import UIKit

@MainActor
public final class AppState: ObservableObject {
    // Active theme & customization
    @Published public var activeThemeID: String {
        didSet { UserDefaults.standard.set(activeThemeID, forKey: "th_theme_id"); refreshMediaBackdrop() }
    }
    @Published public var customThemes: [GitHubTheme] = [] {
        didSet { saveJSON(customThemes, key: "th_custom_themes") }
    }
    @Published public var backdropMode: BackdropMode {
        didSet { UserDefaults.standard.set(backdropMode.rawValue, forKey: "th_backdrop_mode"); refreshMediaBackdrop() }
    }
    @Published public var videoFitMode: VideoFitMode {
        didSet { UserDefaults.standard.set(videoFitMode.rawValue, forKey: "th_video_fit") }
    }
    @Published public var focusHorizontal: FocusHorizontal {
        didSet { UserDefaults.standard.set(focusHorizontal.rawValue, forKey: "th_focus_x") }
    }
    @Published public var videoSpeedMode: VideoSpeedMode {
        didSet { UserDefaults.standard.set(videoSpeedMode.rawValue, forKey: "th_video_speed") }
    }
    @Published public var scrimLevel: ScrimLevel {
        didSet { UserDefaults.standard.set(scrimLevel.rawValue, forKey: "th_scrim_level") }
    }
    @Published public var buttonStyle: ButtonStyleKind {
        didSet { UserDefaults.standard.set(buttonStyle.rawValue, forKey: "th_btn_style") }
    }
    @Published public var buttonShape: ButtonShapeKind {
        didSet { UserDefaults.standard.set(buttonShape.rawValue, forKey: "th_btn_shape") }
    }
    @Published public var glassOpacity: GlassOpacityKind {
        didSet { UserDefaults.standard.set(glassOpacity.rawValue, forKey: "th_glass_opacity") }
    }
    @Published public var compactModeButtons: Bool {
        didSet { UserDefaults.standard.set(compactModeButtons, forKey: "th_compact_btns") }
    }
    @Published public var homeShowcaseCollapsed: Bool {
        didSet { UserDefaults.standard.set(homeShowcaseCollapsed, forKey: "th_home_collapsed") }
    }
    @Published public var videoMuted: Bool {
        didSet { UserDefaults.standard.set(videoMuted, forKey: "th_video_muted") }
    }
    @Published public var connectionMode: ConnectionMode {
        didSet { UserDefaults.standard.set(connectionMode.rawValue, forKey: "th_conn_mode") }
    }

    // Live backdrop media handles
    @Published public var loadedBackdropImage: UIImage?
    @Published public var loadedGifFileURL: URL?
    @Published public var loadedVideoFileURL: URL?
    @Published public var mediaStatusText: String = "Sẵn sàng"

    // Servers & Auto Best state
    @Published public var servers: [ServerNode] = [] {
        didSet { saveJSON(servers, key: "th_servers") }
    }
    @Published public var selectedServerID: String = "" {
        didSet { UserDefaults.standard.set(selectedServerID, forKey: "th_selected_srv") }
    }
    @Published public var isScanningServers: Bool = false
    @Published public var autoBestCycles: Int = 0
    @Published public var autoBestSummary: String = "Sẵn sàng quét Kalman + UCB1"
    @Published public var stabilityReport: LinkStabilityReport?
    @Published public var dnsRaceResults: [DnsRaceEntry] = []
    @Published public var recommendedMtu: Int = 1420

    // Navigation & sheet presentation
    @Published public var selectedTab: Int = 0
    @Published public var showThemeStudio: Bool = false
    @Published public var showAdBlockStudio: Bool = false
    @Published public var toastBanner: String?

    public let vpn = VPNManager()
    public let adBlock = AdBlockEngine()
    public let autoBest = AutoBestEngine()
    private var cancellables = Set<AnyCancellable>()

    public var currentTheme: GitHubTheme {
        ThemeCatalog.theme(byID: activeThemeID, custom: customThemes)
    }

    public var allThemes: [GitHubTheme] {
        ThemeCatalog.builtInThemes + customThemes
    }

    public var selectedServer: ServerNode? {
        servers.first(where: { $0.id == selectedServerID }) ?? servers.first
    }

    public init() {
        let ud = UserDefaults.standard
        self.activeThemeID = ud.string(forKey: "th_theme_id") ?? ThemeCatalog.defaultThemeID
        self.backdropMode = BackdropMode(rawValue: ud.object(forKey: "th_backdrop_mode") as? Int ?? BackdropMode.image4K.rawValue) ?? .image4K
        self.videoFitMode = VideoFitMode(rawValue: ud.integer(forKey: "th_video_fit")) ?? .smart
        self.focusHorizontal = FocusHorizontal(rawValue: ud.object(forKey: "th_focus_x") as? Int ?? 1) ?? .center
        self.videoSpeedMode = VideoSpeedMode(rawValue: ud.object(forKey: "th_video_speed") as? Int ?? 1) ?? .normal
        self.scrimLevel = ScrimLevel(rawValue: ud.object(forKey: "th_scrim_level") as? Int ?? 1) ?? .medium
        self.buttonStyle = ButtonStyleKind(rawValue: ud.integer(forKey: "th_btn_style")) ?? .neon
        self.buttonShape = ButtonShapeKind(rawValue: ud.object(forKey: "th_btn_shape") as? Int ?? 1) ?? .round
        self.glassOpacity = GlassOpacityKind(rawValue: ud.object(forKey: "th_glass_opacity") as? Int ?? 1) ?? .balanced80
        self.compactModeButtons = ud.bool(forKey: "th_compact_btns")
        self.homeShowcaseCollapsed = ud.bool(forKey: "th_home_collapsed")
        self.videoMuted = ud.object(forKey: "th_video_muted") as? Bool ?? true
        self.connectionMode = ConnectionMode(rawValue: ud.object(forKey: "th_conn_mode") as? Int ?? 1) ?? .game
        self.selectedServerID = ud.string(forKey: "th_selected_srv") ?? ""

        self.customThemes = Self.loadJSON(key: "th_custom_themes") ?? []
        self.servers = Self.loadJSON(key: "th_servers") ?? []
        vpn.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }.store(in: &cancellables)
        adBlock.objectWillChange.sink { [weak self] _ in self?.objectWillChange.send() }.store(in: &cancellables)
        adBlock.checkWeeklyAutoSyncIfDue()
        refreshMediaBackdrop()
    }

    public func showToast(_ msg: String) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) { toastBanner = msg }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in
            if self?.toastBanner == msg {
                withAnimation(.easeInOut(duration: 0.25)) { self?.toastBanner = nil }
            }
        }
    }

    public func hapticLight() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    public func hapticMedium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    public func hapticSuccess() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    public func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    public func applyTheme(_ theme: GitHubTheme) {
        hapticLight()
        activeThemeID = theme.id
        showToast("Đã áp dụng \(theme.name)")
    }

    public func refreshMediaBackdrop() {
        let theme = currentTheme
        let mode = backdropMode
        if mode == .gradient {
            loadedBackdropImage = nil
            loadedGifFileURL = nil
            loadedVideoFileURL = nil
            mediaStatusText = "Màu nền · \(theme.repoSlug)"
            return
        }
        Task {
            if mode == .image4K {
                mediaStatusText = "Đang tải ảnh 4K/3D từ \(theme.repoSlug)…"
                if let img = await MediaCacheManager.shared.loadImage(urlStr: theme.imageUrl, maxPixelSize: 2480) {
                    if self.activeThemeID == theme.id && self.backdropMode == .image4K {
                        self.loadedBackdropImage = img
                        self.loadedGifFileURL = nil
                        self.loadedVideoFileURL = nil
                        self.mediaStatusText = "Ảnh 4K/3D · \(theme.repoSlug)"
                    }
                }
            } else if mode == .animatedGIF {
                mediaStatusText = "Đang tải Ảnh động GIF…"
                if let file = await MediaCacheManager.shared.fetchLocalMediaFile(urlStr: theme.animatedUrl, ext: "gif") {
                    if self.activeThemeID == theme.id && self.backdropMode == .animatedGIF {
                        self.loadedGifFileURL = file
                        self.loadedVideoFileURL = nil
                        self.mediaStatusText = "Ảnh động GIF · \(theme.name)"
                    }
                }
            } else if mode == .videoHD {
                mediaStatusText = "Đang tải Video HD (\(theme.videoTitle))…"
                if let file = await MediaCacheManager.shared.fetchLocalMediaFile(urlStr: theme.videoUrl, ext: "mp4") {
                    if self.activeThemeID == theme.id && self.backdropMode == .videoHD {
                        self.loadedVideoFileURL = file
                        self.loadedGifFileURL = nil
                        self.mediaStatusText = "Video HD: \(theme.videoTitle)"
                    }
                }
            }
        }
    }

    // MARK: - Server Import, Safe Dedupe & Kalman+UCB1 Fleet Scan

    public func importServersFromInput(_ rawInput: String) async -> String {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "Chưa nhập link Sub hoặc URI máy chủ" }
        var payload = trimmed
        var subName = "Ngoài link sub"
        if trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://"), let u = URL(string: trimmed) {
            subName = u.host ?? "Link Sub"
            var req = URLRequest(url: u, timeoutInterval: 15)
            req.setValue("v2rayNG/1.10.0", forHTTPHeaderField: "User-Agent")
            if let (data, _) = try? await URLSession.shared.data(for: req),
               let txt = String(data: data, encoding: .utf8), !txt.isEmpty {
                payload = txt
            } else {
                return "Không tải được dữ liệu từ link Sub"
            }
        }
        let parsed = ServerNode.parseBulkPayload(payload, subName: subName)
        guard !parsed.isEmpty else { return "Không tìm thấy VLESS/VMess/Trojan/SS hợp lệ" }
        servers.append(contentsOf: parsed)
        if selectedServerID.isEmpty, let first = servers.first {
            selectedServerID = first.id
        }
        let removed = deduplicateServersSafe()
        return "Đã nhập \(parsed.count) máy chủ (\(removed > 0 ? "xoá \(removed) trùng" : "không trùng"))"
    }

    @discardableResult
    public func deduplicateServersSafe() -> Int {
        var seen = Set<String>()
        var kept: [ServerNode] = []
        for s in servers {
            if seen.insert(s.safeDedupeKey).inserted {
                kept.append(s)
            }
        }
        let removed = servers.count - kept.count
        if removed > 0 { servers = kept }
        return removed
    }

    public func runKalmanAutoBestScan(autoSelectBest: Bool = true) async {
        guard !isScanningServers else { return }
        guard !servers.isEmpty else {
            showToast("Chưa có máy chủ để quét — hãy nhập ở tab Máy chủ")
            return
        }
        isScanningServers = true
        autoBestSummary = "Đang quét đa mẫu + Kalman Filter (\(servers.count) máy chủ)…"
        var updated = servers
        for idx in updated.indices {
            let res = await autoBest.probeNode(updated[idx], bursts: 3)
            await autoBest.applyKalmanUpdate(node: &updated[idx], res: res)
        }
        servers = updated.sorted {
            if ($0.lastPingMs > 0) != ($1.lastPingMs > 0) { return $0.lastPingMs > 0 }
            return $0.gameScore > $1.gameScore
        }
        autoBestCycles += 1
        if autoSelectBest, let best = await autoBest.pickBestNode(from: servers, totalCycles: autoBestCycles) {
            selectedServerID = best.id
            autoBestSummary = "Tối ưu #1: \(best.remarks) (\(best.lastPingMs)ms · \(best.gameScore)đ)"
        } else {
            autoBestSummary = "Hoàn tất vòng #\(autoBestCycles)"
        }
        isScanningServers = false
    }

    public func toggleVPN() async {
        await vpn.toggleConnection(node: selectedServer, mode: connectionMode, adBlock: adBlock, mtu: recommendedMtu)
        if let err = vpn.lastError {
            showToast(err)
        }
    }

    private func saveJSON<T: Encodable>(_ val: T, key: String) {
        if let d = try? JSONEncoder().encode(val) {
            UserDefaults.standard.set(d, forKey: key)
        }
    }

    private static func loadJSON<T: Decodable>(key: String) -> T? {
        guard let d = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: d)
    }
}
