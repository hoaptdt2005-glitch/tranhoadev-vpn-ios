import Foundation
import NetworkExtension
#if canImport(LibXray)
import LibXray
#endif

/// TranHoaDev iOS NEPacketTunnelProvider Extension.
/// Embeds official XTLS/libXray (API v3 CGoInvoke/CGoFree) inside iOS's 50 MB NetworkExtension jetsam budget.
final class PacketTunnelProvider: NEPacketTunnelProvider {

    private var xrayStarted = false
    private var lastXrayError: String = ""
    private var xrayVersionString: String = ""

    override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        // Enforce strict Go GC memory ceiling (<30 MB) well below iOS's 50 MB PacketTunnel jetsam limit
        setenv("GOMEMLIMIT", "28MiB", 1)
        setenv("GOGC", "20", 1)

        let proto = protocolConfiguration as? NETunnelProviderProtocol
        let conf = proto?.providerConfiguration ?? [:]
        let mtu = (conf["mtu"] as? Int) ?? SharedConstants.defaultMtu
        let xrayJSON = resolveConfigJSON(inlineJSON: conf["configJSON"] as? String)

        // Configure TUN IPv4/DNS/MTU + local HTTP proxy routed into Xray-core inbound (127.0.0.1:10809)
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "172.19.0.2")
        settings.mtu = NSNumber(value: max(1280, min(1500, mtu)))

        let ipv4 = NEIPv4Settings(addresses: ["172.19.0.1"], subnetMasks: ["255.255.255.252"])
        ipv4.includedRoutes = [NEIPv4Route.default()]
        ipv4.excludedRoutes = [
            NEIPv4Route(destinationAddress: "10.0.0.0", subnetMask: "255.0.0.0"),
            NEIPv4Route(destinationAddress: "172.16.0.0", subnetMask: "255.240.0.0"),
            NEIPv4Route(destinationAddress: "192.168.0.0", subnetMask: "255.255.0.0"),
        ]
        settings.ipv4Settings = ipv4

        let dns = NEDNSSettings(servers: ["1.1.1.1", "8.8.8.8"])
        dns.matchDomains = [""]
        settings.dnsSettings = dns

        let proxy = NEProxySettings()
        proxy.httpEnabled = true
        proxy.httpServer = NEProxyServer(address: "127.0.0.1", port: SharedConstants.defaultHttpPort)
        proxy.httpsEnabled = true
        proxy.httpsServer = NEProxyServer(address: "127.0.0.1", port: SharedConstants.defaultHttpPort)
        proxy.excludeSimpleHostnames = true
        proxy.matchDomains = [""]
        settings.proxySettings = proxy

        // Start Xray-core BEFORE applying system tunnel routes so 127.0.0.1:10808/10809 are listening immediately
        let startErr = startXrayCore(xrayJSON: xrayJSON)
        if let startErr = startErr {
            completionHandler(startErr)
            return
        }

        setTunnelNetworkSettings(settings) { [weak self] error in
            if let error = error {
                self?.stopXrayCore()
                completionHandler(error)
                return
            }
            completionHandler(nil)
        }
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        stopXrayCore()
        completionHandler()
    }

    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        var liveRunning = xrayStarted
        if let resp = invokeLibXray(method: "getXrayState"),
           let data = resp["data"] as? [String: Any],
           let r = data["running"] as? Bool {
            liveRunning = r
        }
        let payload: [String: Any] = [
            "xrayRunning": liveRunning,
            "xrayVersion": xrayVersionString,
            "lastError": lastXrayError,
            "socksPort": SharedConstants.defaultSocksPort,
            "httpPort": SharedConstants.defaultHttpPort,
        ]
        completionHandler?(try? JSONSerialization.data(withJSONObject: payload))
    }

    private func resolveConfigJSON(inlineJSON: String?) -> String {
        if let raw = inlineJSON, !raw.isEmpty {
            return raw
        }
        if let sharedURL = SharedConstants.sharedConfigURL(),
           let disk = try? String(contentsOf: sharedURL, encoding: .utf8),
           !disk.isEmpty {
            return disk
        }
        return ""
    }

    private func startXrayCore(xrayJSON: String) -> Error? {
        #if canImport(LibXray)
        guard !xrayJSON.isEmpty else {
            lastXrayError = "Thiếu cấu hình Xray JSON"
            return NSError(domain: "TranHoaDev.PacketTunnel", code: 1001,
                           userInfo: [NSLocalizedDescriptionKey: lastXrayError])
        }
        if let verResp = invokeLibXray(method: "xrayVersion"),
           let data = verResp["data"] as? [String: Any],
           let ver = data["version"] as? String {
            xrayVersionString = ver
        }
        // Stop any stale managed instance cleanly before starting fresh
        _ = invokeLibXray(method: "stopXray")

        guard let resp = invokeLibXray(method: "runXray", payload: ["xrayJson": xrayJSON]) else {
            lastXrayError = "LibXray CGoInvoke không phản hồi"
            return NSError(domain: "TranHoaDev.PacketTunnel", code: 1002,
                           userInfo: [NSLocalizedDescriptionKey: lastXrayError])
        }
        let ok = (resp["success"] as? Bool) ?? false
        if ok {
            xrayStarted = true
            lastXrayError = ""
            return nil
        }
        let errText = (resp["error"] as? String) ?? "Lỗi khởi động lõi Xray"
        lastXrayError = errText
        xrayStarted = false
        return NSError(domain: "TranHoaDev.PacketTunnel", code: 1003,
                       userInfo: [NSLocalizedDescriptionKey: errText])
        #else
        lastXrayError = "Chưa gắn LibXray.xcframework"
        xrayStarted = false
        return NSError(domain: "TranHoaDev.PacketTunnel", code: 1004,
                       userInfo: [NSLocalizedDescriptionKey: lastXrayError])
        #endif
    }

    private func stopXrayCore() {
        #if canImport(LibXray)
        _ = invokeLibXray(method: "stopXray")
        #endif
        xrayStarted = false
    }

    /// Invokes XTLS/libXray API v3 (`CGoInvoke`) and frees every non-null response buffer with `CGoFree`.
    private func invokeLibXray(method: String, payload: [String: Any]? = nil) -> [String: Any]? {
        #if canImport(LibXray)
        var req: [String: Any] = [
            "apiVersion": 3,
            "method": method,
        ]
        if let payload = payload {
            req["payload"] = payload
        }
        guard let reqData = try? JSONSerialization.data(withJSONObject: req),
              let reqStr = String(data: reqData, encoding: .utf8) else {
            return nil
        }
        var parsed: [String: Any]? = nil
        reqStr.withCString { cstr in
            guard let mutInput = strdup(cstr) else { return }
            defer { free(mutInput) }
            if let respPtr = CGoInvoke(mutInput) {
                defer { CGoFree(respPtr) }
                let respStr = String(cString: respPtr)
                if let respData = respStr.data(using: .utf8),
                   let obj = try? JSONSerialization.jsonObject(with: respData) as? [String: Any] {
                    parsed = obj
                }
            }
        }
        return parsed
        #else
        return nil
        #endif
    }
}
