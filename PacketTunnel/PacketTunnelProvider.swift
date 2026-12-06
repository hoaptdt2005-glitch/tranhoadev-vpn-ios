import Foundation
import NetworkExtension
#if canImport(LibXray)
import LibXray
#endif

/// TranHoaDev iOS NEPacketTunnelProvider Extension.
/// Configures a lightweight low-memory TUN interface (<50 MB iOS budget) and runs Xray-core via LibXray.xcframework.
final class PacketTunnelProvider: NEPacketTunnelProvider {

    private var xrayStarted = false

    override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        let proto = protocolConfiguration as? NETunnelProviderProtocol
        let conf = proto?.providerConfiguration ?? [:]
        let mtu = (conf["mtu"] as? Int) ?? SharedConstants.defaultMtu

        let configPath = resolveConfigFilePath(inlineJSON: conf["configJSON"] as? String)

        // Configure TUN IPv4/DNS/MTU network settings safely within iOS NetworkExtension constraints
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

        // Optional local HTTP proxy mapping onto Xray inbound for clean Safari/app routing
        let proxy = NEProxySettings()
        proxy.httpEnabled = true
        proxy.httpServer = NEProxyServer(address: "127.0.0.1", port: SharedConstants.defaultHttpPort)
        proxy.httpsEnabled = true
        proxy.httpsServer = NEProxyServer(address: "127.0.0.1", port: SharedConstants.defaultHttpPort)
        proxy.excludeSimpleHostnames = true
        proxy.matchDomains = [""]
        settings.proxySettings = proxy

        setTunnelNetworkSettings(settings) { [weak self] error in
            if let error = error {
                completionHandler(error)
                return
            }
            guard let self else {
                completionHandler(nil)
                return
            }
            self.startXrayCore(configPath: configPath)
            completionHandler(nil)
        }
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        stopXrayCore()
        completionHandler()
    }

    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        let payload = [
            "xrayRunning": xrayStarted,
            "socksPort": SharedConstants.defaultSocksPort,
            "httpPort": SharedConstants.defaultHttpPort,
        ] as [String: Any]
        completionHandler?(try? JSONSerialization.data(withJSONObject: payload))
    }

    private func resolveConfigFilePath(inlineJSON: String?) -> String {
        if let sharedURL = SharedConstants.sharedConfigURL(),
           FileManager.default.fileExists(atPath: sharedURL.path) {
            return sharedURL.path
        }
        let fallback = FileManager.default.temporaryDirectory.appendingPathComponent(SharedConstants.configFileName)
        if let raw = inlineJSON, !raw.isEmpty {
            try? raw.write(to: fallback, atomically: true, encoding: .utf8)
        }
        return fallback.path
    }

    private func startXrayCore(configPath: String) {
        #if canImport(LibXray)
        // Enforce 30 MB Go GC cap to stay safely below iOS's 50 MB PacketTunnel jetsam ceiling
        let reqObj: [String: Any] = [
            "datDir": FileManager.default.temporaryDirectory.path,
            "configPath": configPath,
            "maxMemory": 30 * 1024 * 1024,
        ]
        if let jsonData = try? JSONSerialization.data(withJSONObject: reqObj) {
            let b64 = jsonData.base64EncodedString()
            _ = LibXrayRunXray(b64)
            xrayStarted = true
        }
        #else
        // Built without bundled LibXray.xcframework (UI/Extension shell mode — attach LibXray.xcframework in GitHub Actions)
        xrayStarted = false
        #endif
    }

    private func stopXrayCore() {
        #if canImport(LibXray)
        if xrayStarted {
            _ = LibXrayStopXray()
        }
        #endif
        xrayStarted = false
    }
}
