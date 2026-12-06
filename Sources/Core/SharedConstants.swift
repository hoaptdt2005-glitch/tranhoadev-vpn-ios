import Foundation

public enum SharedConstants {
    public static let appGroupID = "group.com.tranhoadev.vpn"
    public static let tunnelBundleID = "com.tranhoadev.vpn.PacketTunnel"
    public static let configFileName = "xray_active_config.json"
    public static let statsFileName = "tunnel_live_stats.json"
    public static let defaultSocksPort: Int = 10808
    public static let defaultHttpPort: Int = 10809
    public static let defaultMtu: Int = 1420

    public static func sharedContainerURL() -> URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)
    }

    public static func sharedConfigURL() -> URL? {
        sharedContainerURL()?.appendingPathComponent(configFileName)
    }

    public static func sharedStatsURL() -> URL? {
        sharedContainerURL()?.appendingPathComponent(statsFileName)
    }
}
