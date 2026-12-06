import Foundation
import NetworkExtension
import UIKit

@MainActor
public final class VPNManager: ObservableObject {
    @Published public var status: NEVPNStatus = .disconnected
    @Published public var statusMessage: String = "Chưa kết nối"
    @Published public var lastError: String?

    private var manager: NETunnelProviderManager?
    private var observer: NSObjectProtocol?

    public var isConnected: Bool {
        status == .connected || status == .connecting || status == .reasserting
    }

    public init() {
        observer = NotificationCenter.default.addObserver(
            forName: .NEVPNStatusDidChange,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let self, let conn = note.object as? NEVPNConnection else { return }
            Task { @MainActor in
                self.updateStatus(conn.status)
            }
        }
        Task { await loadOrPrepareManager() }
    }

    deinit {
        if let obs = observer { NotificationCenter.default.removeObserver(obs) }
    }

    public func loadOrPrepareManager() async {
        do {
            let list = try await NETunnelProviderManager.loadAllFromPreferences()
            if let existing = list.first(where: {
                ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier == SharedConstants.tunnelBundleID
            }) {
                self.manager = existing
                self.updateStatus(existing.connection.status)
            }
        } catch {
            self.lastError = "Chưa có cấu hình VPN hệ thống (\(error.localizedDescription))"
        }
    }

    public func toggleConnection(node: ServerNode?, mode: ConnectionMode, adBlock: AdBlockEngine, mtu: Int) async {
        if isConnected {
            stopVPN()
            return
        }
        guard let node else {
            lastError = "Chưa chọn máy chủ. Hãy vào tab Máy chủ để thêm hoặc dán link Sub."
            return
        }
        await startVPN(node: node, mode: mode, adBlock: adBlock, mtu: mtu)
    }

    public func startVPN(node: ServerNode, mode: ConnectionMode, adBlock: AdBlockEngine, mtu: Int) async {
        lastError = nil
        guard let cfgData = XrayConfigBuilder.buildConfigJSON(node: node, mode: mode, adBlock: adBlock) else {
            lastError = "Không tạo được cấu hình Xray JSON."
            return
        }
        if let cfgURL = SharedConstants.sharedConfigURL() {
            try? cfgData.write(to: cfgURL, options: .atomic)
        }

        do {
            let mgr: NETunnelProviderManager
            if let existing = self.manager {
                mgr = existing
            } else {
                let list = try await NETunnelProviderManager.loadAllFromPreferences()
                if let first = list.first {
                    mgr = first
                } else {
                    mgr = NETunnelProviderManager()
                }
            }
            let proto = NETunnelProviderProtocol()
            proto.providerBundleIdentifier = SharedConstants.tunnelBundleID
            proto.serverAddress = "\(node.host):\(node.port)"
            proto.providerConfiguration = [
                "mtu": mtu,
                "mode": mode.rawValue,
                "serverRemarks": node.remarks,
                "configJSON": String(data: cfgData, encoding: .utf8) ?? "",
            ]
            mgr.protocolConfiguration = proto
            mgr.localizedDescription = "TranHoaDev VPN"
            mgr.isEnabled = true

            try await mgr.saveToPreferences()
            try await mgr.loadFromPreferences()
            self.manager = mgr
            try mgr.connection.startVPNTunnel()
            updateStatus(.connecting)
        } catch {
            lastError = "iOS chặn bật NetworkExtension: \(error.localizedDescription). Cần chứng chỉ có quyền VPN hoặc TrollStore (hoặc dùng nút Xuất sang Shadowrocket/Streisand)."
            updateStatus(.disconnected)
        }
    }

    public func stopVPN() {
        manager?.connection.stopVPNTunnel()
        updateStatus(.disconnecting)
    }

    /// Exports active server URI to Shadowrocket / Streisand / v2RayTun / Clipboard for free-Apple-ID users.
    public func exportToExternalIOSClient(node: ServerNode) -> String {
        let uri = node.rawURI.isEmpty
            ? "\(node.protocolType.lowercased())://\(node.uuidOrPassword)@\(node.host):\(node.port)?security=\(node.security)&sni=\(node.sni)&type=\(node.network)#\(node.remarks)"
            : node.rawURI
        UIPasteboard.general.string = uri
        if let b64 = uri.data(using: .utf8)?.base64EncodedString(),
           let srURL = URL(string: "shadowrocket://add/\(b64)"),
           UIApplication.shared.canOpenURL(srURL) {
            UIApplication.shared.open(srURL)
            return "Đã chuyển máy chủ sang Shadowrocket"
        }
        if let enc = uri.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let stURL = URL(string: "streisand://import/\(enc)"),
           UIApplication.shared.canOpenURL(stURL) {
            UIApplication.shared.open(stURL)
            return "Đã chuyển máy chủ sang Streisand"
        }
        return "Đã sao chép URI máy chủ vào Clipboard — dán trực tiếp vào Shadowrocket / Streisand / Karing."
    }

    private func updateStatus(_ st: NEVPNStatus) {
        status = st
        switch st {
        case .connected: statusMessage = "Đã kết nối"
        case .connecting: statusMessage = "Đang kết nối…"
        case .reasserting: statusMessage = "Đang ổn định tuyến…"
        case .disconnecting: statusMessage = "Đang ngắt…"
        default: statusMessage = "Chưa kết nối"
        }
    }
}
