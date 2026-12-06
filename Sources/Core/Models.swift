import Foundation
import SwiftUI

// MARK: - Connection & UI Customization Enums

public enum ConnectionMode: Int, Codable, CaseIterable, Identifiable {
    case balanced = 0
    case game = 1
    case social = 2

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .game: return "Chơi Game"
        case .social: return "Mạng Xã Hội"
        case .balanced: return "Cân Bằng"
        }
    }

    public var subtitle: String {
        switch self {
        case .game: return "Ping thấp · Ổn định"
        case .social: return "Lướt web · Xem phim"
        case .balanced: return "Tiết kiệm pin · Ổn định"
        }
    }
}

public enum BackdropMode: Int, Codable, CaseIterable, Identifiable {
    case gradient = 0
    case image4K = 1
    case animatedGIF = 2
    case videoHD = 3

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .gradient: return "Màu nền"
        case .image4K: return "Ảnh 4K"
        case .animatedGIF: return "Ảnh động"
        case .videoHD: return "Video HD"
        }
    }

    public var badge: String {
        switch self {
        case .gradient: return "CLR"
        case .image4K: return "4K"
        case .animatedGIF: return "GIF"
        case .videoHD: return "HD"
        }
    }
}

public enum VideoFitMode: Int, Codable, CaseIterable, Identifiable {
    case smart = 0
    case fill = 1
    case original = 2

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .smart: return "Vừa thông minh"
        case .fill: return "Đầy màn hình"
        case .original: return "Khung gốc"
        }
    }
}

public enum FocusHorizontal: Int, Codable, CaseIterable, Identifiable {
    case left = 0
    case center = 1
    case right = 2

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .left: return "Lệch trái"
        case .center: return "Chính giữa"
        case .right: return "Lệch phải"
        }
    }
}

public enum VideoSpeedMode: Int, Codable, CaseIterable, Identifiable {
    case chill = 0
    case normal = 1
    case fast = 2

    public var id: Int { rawValue }

    public var rate: Float {
        switch self {
        case .chill: return 0.55
        case .normal: return 1.0
        case .fast: return 1.25
        }
    }

    public var label: String {
        switch self {
        case .chill: return "0.5x Chill"
        case .normal: return "1.0x Chuẩn"
        case .fast: return "1.25x Nhanh"
        }
    }
}

public enum ScrimLevel: Int, Codable, CaseIterable, Identifiable {
    case light = 0
    case medium = 1
    case deep = 2

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .light: return "Phủ nhẹ 10%"
        case .medium: return "Phủ vừa 20%"
        case .deep: return "Phủ đậm 40%"
        }
    }

    public var opacity: Double {
        switch self {
        case .light: return 0.10
        case .medium: return 0.22
        case .deep: return 0.42
        }
    }
}

public enum ButtonStyleKind: Int, Codable, CaseIterable, Identifiable {
    case solid = 0
    case glass = 1
    case neon = 2
    case soft = 3

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .solid: return "Tô đầy"
        case .glass: return "Kính mờ"
        case .neon: return "Viền Neon"
        case .soft: return "Pastel"
        }
    }
}

public enum ButtonShapeKind: Int, Codable, CaseIterable, Identifiable {
    case soft = 0
    case round = 1
    case pill = 2

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .soft: return "Vuông nhẹ (11pt)"
        case .round: return "Bo mềm (18pt)"
        case .pill: return "Viên thuốc"
        }
    }

    public var radius: CGFloat {
        switch self {
        case .soft: return 11
        case .round: return 18
        case .pill: return 99
        }
    }
}

public enum GlassOpacityKind: Int, Codable, CaseIterable, Identifiable {
    case solid95 = 0
    case balanced80 = 1
    case ultra60 = 2

    public var id: Int { rawValue }

    public var label: String {
        switch self {
        case .solid95: return "Rõ nét (95%)"
        case .balanced80: return "Kính mờ (80%)"
        case .ultra60: return "Trong suốt (60%)"
        }
    }

    public var opacity: Double {
        switch self {
        case .solid95: return 0.94
        case .balanced80: return 0.80
        case .ultra60: return 0.62
        }
    }
}

public enum ThemeCategory: String, Codable, CaseIterable, Identifiable {
    case all = "all"
    case threeD4K = "3d"
    case nature4K = "nature"
    case cyberSpace = "cyber"
    case animePixel = "anime"
    case autoGaming = "auto"
    case githubCode = "code"
    case light = "light"
    case imported = "imported"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .all: return "Tất cả"
        case .threeD4K: return "3D & 4K"
        case .nature4K: return "Phong cảnh 4K"
        case .cyberSpace: return "Cyber & Vũ trụ"
        case .animePixel: return "Anime & Pixel"
        case .autoGaming: return "Siêu xe & Game"
        case .githubCode: return "GitHub Code"
        case .light: return "Sáng"
        case .imported: return "Đã nhập"
        }
    }

    public var shortBadge: String {
        switch self {
        case .threeD4K: return "3D · 4K"
        case .nature4K: return "4K Cảnh"
        case .cyberSpace: return "Cyber/Vũ trụ"
        case .animePixel: return "Anime/Pixel"
        case .autoGaming: return "Xe · Game"
        default: return "GitHub"
        }
    }
}

// MARK: - Server Node & Universal VLESS / VMess / Trojan / SS URI Parser

public struct ServerNode: Identifiable, Codable, Equatable {
    public var id: String
    public var remarks: String
    public var protocolType: String // VLESS, VMESS, TROJAN, SHADOWSOCKS
    public var host: String
    public var port: Int
    public var uuidOrPassword: String
    public var security: String     // tls, reality, none
    public var sni: String
    public var network: String      // tcp, ws, grpc, xhttp
    public var path: String
    public var wsHost: String
    public var rawURI: String
    public var subName: String
    public var lastPingMs: Int
    public var kalmanRttMs: Double
    public var kalmanVarP: Double
    public var trendSlopeMs: Double
    public var jitterMs: Int
    public var lossPct: Int
    public var gameScore: Int
    public var probeCount: Int

    public init(
        id: String = UUID().uuidString,
        remarks: String,
        protocolType: String,
        host: String,
        port: Int,
        uuidOrPassword: String,
        security: String = "tls",
        sni: String = "",
        network: String = "ws",
        path: String = "/",
        wsHost: String = "",
        rawURI: String = "",
        subName: String = "Ngoài link sub",
        lastPingMs: Int = -1
    ) {
        self.id = id
        self.remarks = remarks
        self.protocolType = protocolType
        self.host = host
        self.port = port
        self.uuidOrPassword = uuidOrPassword
        self.security = security
        self.sni = sni
        self.network = network
        self.path = path
        self.wsHost = wsHost
        self.rawURI = rawURI
        self.subName = subName
        self.lastPingMs = lastPingMs
        self.kalmanRttMs = lastPingMs > 0 ? Double(lastPingMs) : -1
        self.kalmanVarP = 100
        self.trendSlopeMs = 0
        self.jitterMs = 0
        self.lossPct = 0
        self.gameScore = lastPingMs > 0 ? max(10, 100 - lastPingMs / 3) : 0
        self.probeCount = 0
    }

    /// Deduplication key that protects port 80 & 443 CDN nodes (includes remarks/sni/path/uuid).
    public var safeDedupeKey: String {
        let base = "\(protocolType.lowercased())|\(host.lowercased())|\(port)|\(uuidOrPassword)"
        if port == 80 || port == 443 {
            return "\(base)|\(sni.lowercased())|\(wsHost.lowercased())|\(path)|\(remarks.lowercased())"
        }
        return "\(base)|\(sni.lowercased())|\(path)"
    }

    public static func parseBulkPayload(_ raw: String, subName: String = "Ngoài link sub") -> [ServerNode] {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        var text = trimmed
        if !text.contains("://"), let decoded = decodeBase64Flexible(text) {
            text = decoded
        }
        var out: [ServerNode] = []
        for line in text.components(separatedBy: .newlines) {
            let l = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if let node = parseSingleURI(l, subName: subName) {
                out.append(node)
            }
        }
        return out
    }

    public static func parseSingleURI(_ uri: String, subName: String = "Ngoài link sub") -> ServerNode? {
        if uri.hasPrefix("vless://") || uri.hasPrefix("trojan://") {
            guard let comp = URLComponents(string: uri),
                  let host = comp.host, !host.isEmpty else { return nil }
            let proto = uri.hasPrefix("vless://") ? "VLESS" : "TROJAN"
            let port = comp.port ?? 443
            let user = comp.user ?? ""
            var qMap: [String: String] = [:]
            for item in comp.queryItems ?? [] {
                qMap[item.name.lowercased()] = item.value ?? ""
            }
            let remarks = (comp.fragment?.removingPercentEncoding).flatMap { $0.isEmpty ? nil : $0 } ?? "\(host):\(port)"
            let sec = qMap["security"] ?? (proto == "TROJAN" ? "tls" : "none")
            let sni = qMap["sni"] ?? qMap["peer"] ?? host
            let net = qMap["type"] ?? "tcp"
            let path = qMap["path"] ?? qMap["servicename"] ?? "/"
            let wsHost = qMap["host"] ?? sni
            return ServerNode(
                remarks: remarks,
                protocolType: proto,
                host: host,
                port: port,
                uuidOrPassword: user,
                security: sec,
                sni: sni,
                network: net,
                path: path,
                wsHost: wsHost,
                rawURI: uri,
                subName: subName
            )
        }
        if uri.hasPrefix("vmess://") {
            let b64 = String(uri.dropFirst(8))
            guard let jsonStr = decodeBase64Flexible(b64),
                  let data = jsonStr.data(using: .utf8),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let host = obj["add"] as? String, !host.isEmpty else { return nil }
            let port: Int
            if let pi = obj["port"] as? Int { port = pi }
            else if let ps = obj["port"] as? String, let pv = Int(ps) { port = pv }
            else { port = 443 }
            let remarks = (obj["ps"] as? String)?.isEmpty == false ? (obj["ps"] as! String) : "\(host):\(port)"
            let uuid = obj["id"] as? String ?? ""
            let net = obj["net"] as? String ?? "ws"
            let tls = obj["tls"] as? String ?? "none"
            let sni = (obj["sni"] as? String)?.isEmpty == false ? (obj["sni"] as! String) : (obj["host"] as? String ?? host)
            let path = obj["path"] as? String ?? "/"
            let wsHost = obj["host"] as? String ?? sni
            return ServerNode(
                remarks: remarks,
                protocolType: "VMESS",
                host: host,
                port: port,
                uuidOrPassword: uuid,
                security: tls.isEmpty ? "none" : tls,
                sni: sni,
                network: net,
                path: path,
                wsHost: wsHost,
                rawURI: uri,
                subName: subName
            )
        }
        if uri.hasPrefix("ss://") {
            guard let comp = URLComponents(string: uri), let host = comp.host, !host.isEmpty else { return nil }
            let port = comp.port ?? 8388
            let remarks = (comp.fragment?.removingPercentEncoding).flatMap { $0.isEmpty ? nil : $0 } ?? "\(host):\(port)"
            return ServerNode(
                remarks: remarks,
                protocolType: "SHADOWSOCKS",
                host: host,
                port: port,
                uuidOrPassword: comp.user ?? "",
                security: "none",
                sni: host,
                network: "tcp",
                path: "",
                wsHost: "",
                rawURI: uri,
                subName: subName
            )
        }
        return nil
    }

    public static func decodeBase64Flexible(_ input: String) -> String? {
        var s = input
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "\r", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        while s.count % 4 != 0 { s.append("=") }
        guard let data = Data(base64Encoded: s) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

// MARK: - Color Hex Helper + WCAG 2.1 Contrast Solver

public extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

public enum ContrastMath {
    public static func relativeLuminance(_ hex: UInt32) -> Double {
        func lin(_ c: Double) -> Double {
            c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        let r = lin(Double((hex >> 16) & 0xFF) / 255.0)
        let g = lin(Double((hex >> 8) & 0xFF) / 255.0)
        let b = lin(Double(hex & 0xFF) / 255.0)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    public static func contrastRatio(_ c1: UInt32, _ c2: UInt32) -> Double {
        let l1 = relativeLuminance(c1)
        let l2 = relativeLuminance(c2)
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }

    public static func onColorHex(for bgHex: UInt32) -> UInt32 {
        contrastRatio(0x0A0F14, bgHex) >= contrastRatio(0xFFFFFF, bgHex) ? 0x0A0F14 : 0xFFFFFF
    }
}
