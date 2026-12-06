import Foundation

public enum XrayConfigBuilder {
    /// Compiles a complete Xray-core JSON configuration honoring Game vs Social mode + AdBlock Pro rules.
    public static func buildConfigJSON(
        node: ServerNode,
        mode: ConnectionMode,
        adBlock: AdBlockEngine,
        dnsServer: String = "1.1.1.1"
    ) -> Data? {
        let muxEnabled = (mode == .social)
        let domainStrategy = (mode == .game) ? "AsIs" : "IPIfNonMatch"
        let dnsPrimary = adBlock.masterEnabled && adBlock.shieldDnsQuic ? "94.140.14.14" : dnsServer

        // 1. Outbound proxy matching server protocol
        var outbound: [String: Any] = [
            "tag": "proxy",
            "protocol": node.protocolType.lowercased(),
            "mux": ["enabled": muxEnabled, "concurrency": muxEnabled ? 8 : -1],
        ]

        switch node.protocolType.uppercased() {
        case "VLESS":
            outbound["settings"] = [
                "vnext": [[
                    "address": node.host,
                    "port": node.port,
                    "users": [[
                        "id": node.uuidOrPassword,
                        "encryption": "none",
                    ]],
                ]]
            ]
        case "VMESS":
            outbound["settings"] = [
                "vnext": [[
                    "address": node.host,
                    "port": node.port,
                    "users": [[
                        "id": node.uuidOrPassword,
                        "alterId": 0,
                        "security": "auto",
                    ]],
                ]]
            ]
        case "TROJAN":
            outbound["settings"] = [
                "servers": [[
                    "address": node.host,
                    "port": node.port,
                    "password": node.uuidOrPassword,
                ]]
            ]
        default:
            outbound["protocol"] = "shadowsocks"
            outbound["settings"] = [
                "servers": [[
                    "address": node.host,
                    "port": node.port,
                    "method": "chacha20-ietf-poly1305",
                    "password": node.uuidOrPassword,
                ]]
            ]
        }

        // Stream settings (TLS / WS / gRPC / TCP)
        var stream: [String: Any] = [
            "network": node.network.isEmpty ? "tcp" : node.network.lowercased(),
            "security": node.security.isEmpty ? "none" : node.security.lowercased(),
        ]
        if stream["security"] as? String == "tls" {
            stream["tlsSettings"] = [
                "serverName": node.sni.isEmpty ? node.host : node.sni,
                "allowInsecure": false,
                "alpn": mode == .game ? ["http/1.1"] : ["h2", "http/1.1"],
            ]
        }
        if stream["network"] as? String == "ws" {
            stream["wsSettings"] = [
                "path": node.path.isEmpty ? "/" : node.path,
                "headers": ["Host": node.wsHost.isEmpty ? (node.sni.isEmpty ? node.host : node.sni) : node.wsHost],
            ]
        } else if stream["network"] as? String == "grpc" {
            stream["grpcSettings"] = ["serviceName": node.path]
        }
        outbound["streamSettings"] = stream

        // 2. Routing rules: Anti-Breakage Whitelist -> AdBlock Pro -> Literal Private CIDRs (zero external .dat needed!) -> Proxy
        var rules: [[String: Any]] = [
            [
                "type": "field",
                "ip": ["127.0.0.0/8", "10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "fc00::/7"],
                "outboundTag": "direct",
            ]
        ]

        if adBlock.masterEnabled {
            rules.append([
                "type": "field",
                "domain": AdBlockEngine.safeWhitelist.map { "domain:\($0)" },
                "outboundTag": "proxy",
            ])
            let blocked = adBlock.allActiveBlockedDomains()
            if !blocked.isEmpty {
                rules.append([
                    "type": "field",
                    "domain": blocked.map { "domain:\($0)" },
                    "outboundTag": "block",
                ])
            }
            if adBlock.shieldHeuristic {
                rules.append([
                    "type": "field",
                    "domain": [
                        "regexp:^([a-z0-9-]+\\.)?(ad|ads|adx|adserver|adservice|pagead|pubads|banner|popunder)[0-9-]*\\.",
                        "regexp:^([a-z0-9-]+\\.)?(telemetry|tracker|tracking|beacon|pixel|metrics|attribution)[0-9-]*\\.",
                    ],
                    "outboundTag": "block",
                ])
            }
            if adBlock.shieldDnsQuic {
                rules.append([
                    "type": "field",
                    "network": "udp",
                    "port": "443",
                    "outboundTag": "block",
                ])
            }
        }

        // 3. Complete Xray Config
        let config: [String: Any] = [
            "log": ["loglevel": mode == .game ? "none" : "warning"],
            "dns": [
                "servers": [dnsPrimary, "1.1.1.1", "8.8.8.8"],
                "queryStrategy": "UseIPv4",
            ],
            "inbounds": [
                [
                    "tag": "socks-in",
                    "port": SharedConstants.defaultSocksPort,
                    "listen": "127.0.0.1",
                    "protocol": "socks",
                    "settings": ["auth": "noauth", "udp": true],
                    "sniffing": [
                        "enabled": true,
                        "destOverride": ["http", "tls", "quic"],
                        "routeOnly": mode == .game,
                    ],
                ],
                [
                    "tag": "http-in",
                    "port": SharedConstants.defaultHttpPort,
                    "listen": "127.0.0.1",
                    "protocol": "http",
                    "settings": ["allowTransparent": false],
                ],
            ],
            "outbounds": [
                outbound,
                ["tag": "direct", "protocol": "freedom"],
                ["tag": "block", "protocol": "blackhole", "settings": ["response": ["type": "none"]]],
            ],
            "routing": [
                "domainStrategy": domainStrategy,
                "rules": rules,
            ],
        ]

        return try? JSONSerialization.data(withJSONObject: config, options: [.prettyPrinted, .sortedKeys])
    }
}
