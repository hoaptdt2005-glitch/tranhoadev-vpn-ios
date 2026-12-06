import Foundation
import SwiftUI

public struct GitHubTheme: Identifiable, Codable, Equatable {
    public let id: String
    public let name: String
    public let author: String
    public let repoSlug: String
    public let category: ThemeCategory
    public let isLight: Bool
    public let isCustom: Bool

    public let bgHex: UInt32
    public let cardHex: UInt32
    public let surfaceHex: UInt32
    public let borderHex: UInt32
    public let accentHex: UInt32
    public let secondaryHex: UInt32
    public let warnHex: UInt32
    public let dangerHex: UInt32
    public let textHex: UInt32
    public let textSecHex: UInt32

    public let imageUrl: String
    public let animatedUrl: String
    public let videoUrl: String
    public let videoTitle: String
    public let soundPack: String

    public var bg: Color { Color(hex: bgHex) }
    public var card: Color { Color(hex: cardHex) }
    public var surface: Color { Color(hex: surfaceHex) }
    public var border: Color { Color(hex: borderHex) }
    public var accent: Color { Color(hex: accentHex) }
    public var onAccent: Color { Color(hex: ContrastMath.onColorHex(for: accentHex)) }
    public var secondary: Color { Color(hex: secondaryHex) }
    public var warn: Color { Color(hex: warnHex) }
    public var danger: Color { Color(hex: dangerHex) }
    public var text: Color { Color(hex: textHex) }
    public var textSec: Color { Color(hex: textSecHex) }
}

public enum ThemeCatalog {
    private static let wallz = "https://raw.githubusercontent.com/fr0st-xyz/wallz/main/"
    private static let draculaW = "https://raw.githubusercontent.com/dracula/wallpaper/master/"
    private static let usman = "https://raw.githubusercontent.com/usman-369/wallpapers/main/"
    private static let walle = "https://raw.githubusercontent.com/JoshuaThadi/Wall-E-Desk/main/"
    private static let daoist = "https://raw.githubusercontent.com/DaoistOak/Wallpaper/main/"
    private static let adiamb = "https://raw.githubusercontent.com/adiambassador/wallpapers/main/"
    private static let colorful = "https://raw.githubusercontent.com/nqnm/Colorful/main/"
    private static let sayim = "https://raw.githubusercontent.com/sayimburak/wallpapers/main/"
    private static let miles = "https://raw.githubusercontent.com/MilesCorporate/The-Wallpaper-Collection/main/"
    private static let ladybug = "https://raw.githubusercontent.com/ladybug-me/wallpaper-collection/main/"
    private static let redyf = "https://raw.githubusercontent.com/redyf/wallpapers/main/"
    private static let dharmx = "https://raw.githubusercontent.com/dharmx/walls/main/"
    private static let nordic = "https://raw.githubusercontent.com/linuxdotexe/nordic-wallpapers/master/"

    public static let defaultThemeID = "win11_3d_purple"

    /// 49 Pure Authentic Original GitHub Themes (3D · 4K/8K · GIF · 1080p Video · Zero Synthetic Samples)
    public static let builtInThemes: [GitHubTheme] = [
        // --- 3D & 4K (6) ---
        GitHubTheme(id: "win11_3d_purple", name: "Windows 11 3D Bloom 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .threeD4K, isLight: false, isCustom: false,
                    bgHex: 0x0E0B1D, cardHex: 0x17122D, surfaceHex: 0x221B40, borderHex: 0x392D66,
                    accentHex: 0xA855F7, secondaryHex: 0x38BDF8, warnHex: 0xFACC15, dangerHex: 0xF43F5E,
                    textHex: 0xF5F3FF, textSecHex: 0xC4B5FD,
                    imageUrl: usman + "static/abstract/windows-11-purple-abstract-dark-background-dark-purple-dark-3840x2400-8995.png",
                    animatedUrl: wallz + "Animated/01.%20Animated.gif",
                    videoUrl: adiamb + "not_yet_categorized/kling_video_seamless_loop.mp4",
                    videoTitle: "3D Nebula Seamless · 1080p", soundPack: "glass"),

        GitHubTheme(id: "huawei_3d_gold", name: "3D Golden Wave 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .threeD4K, isLight: false, isCustom: false,
                    bgHex: 0x141009, cardHex: 0x1F190F, surfaceHex: 0x2B2316, borderHex: 0x473A24,
                    accentHex: 0xF5B742, secondaryHex: 0xFF8C42, warnHex: 0xFDE047, dangerHex: 0xEF4444,
                    textHex: 0xFEF9EE, textSecHex: 0xD6C29C,
                    imageUrl: usman + "static/abstract/golden-glowing-3840x2160-22841.jpg",
                    animatedUrl: wallz + "Animated/04.%20Animated.gif",
                    videoUrl: usman + "animated/scenery/sunset-over-silent-horizon.1920x1080.mp4",
                    videoTitle: "Golden Horizon · 1080p", soundPack: "cinematic"),

        GitHubTheme(id: "huawei_3d_cobalt", name: "3D Cobalt Glass 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .threeD4K, isLight: false, isCustom: false,
                    bgHex: 0x061124, cardHex: 0x0C1C38, surfaceHex: 0x14294D, borderHex: 0x224275,
                    accentHex: 0x38BDF8, secondaryHex: 0x60A5FA, warnHex: 0xFBBF24, dangerHex: 0xF87171,
                    textHex: 0xF0F9FF, textSecHex: 0x93C5FD,
                    imageUrl: usman + "static/abstract/huawei-dark-blue-3840x2160-22840.jpg",
                    animatedUrl: wallz + "Animated/05.%20Animated.gif",
                    videoUrl: usman + "animated/scenery/landscape-in-the-form-of-sphere.1920x1080.mp4",
                    videoTitle: "3D Sphere World · 1080p", soundPack: "scifi"),

        GitHubTheme(id: "abstract_3d_prism", name: "3D Neon Prism 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .threeD4K, isLight: false, isCustom: false,
                    bgHex: 0x0A1416, cardHex: 0x102024, surfaceHex: 0x172E33, borderHex: 0x264952,
                    accentHex: 0x2DD4BF, secondaryHex: 0x34D399, warnHex: 0xFBBF24, dangerHex: 0xFB7185,
                    textHex: 0xECFDF5, textSecHex: 0x99F6E4,
                    imageUrl: sayim + "wallpapers/Abstract/abstract-neon-leaves-02.jpg",
                    animatedUrl: wallz + "Animated/03.%20Animated.gif",
                    videoUrl: usman + "animated/misc/galaxy-room.1920x1080.mp4",
                    videoTitle: "Neon Galaxy · 1080p", soundPack: "studio"),

        GitHubTheme(id: "macos_bigsur_6k", name: "macOS Big Sur 6K", author: "MilesCorporate", repoSlug: "MilesCorporate/The-Wallpaper-Collection",
                    category: .threeD4K, isLight: false, isCustom: false,
                    bgHex: 0x0D131F, cardHex: 0x151E30, surfaceHex: 0x1E2B42, borderHex: 0x314466,
                    accentHex: 0x60A5FA, secondaryHex: 0xF472B6, warnHex: 0xFBBF24, dangerHex: 0xF87171,
                    textHex: 0xF8FAFC, textSecHex: 0xCBD5E1,
                    imageUrl: miles + "2021%20Wallpaper/macos-big-sur-stock-night-lone-tree-sedimentary-rocks-6016x6016-3776.jpg",
                    animatedUrl: ladybug + "waves_live.gif",
                    videoUrl: usman + "animated/scenery/blue-forest-waterfalls.1920x1080.mp4",
                    videoTitle: "Blue Waterfalls · 1080p", soundPack: "zen"),

        GitHubTheme(id: "fluid_3d_light", name: "Windows 11 3D Light 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .threeD4K, isLight: true, isCustom: false,
                    bgHex: 0xF1F5FB, cardHex: 0xFFFFFF, surfaceHex: 0xE5EDF8, borderHex: 0xC7D7EE,
                    accentHex: 0x2563EB, secondaryHex: 0x0EA5E9, warnHex: 0xD97706, dangerHex: 0xDC2626,
                    textHex: 0x0F172A, textSecHex: 0x475569,
                    imageUrl: usman + "static/abstract/windows-11-stock-official-colorful-3840x2160-5658.jpg",
                    animatedUrl: walle + "Pixel-Art/pink%20day.gif",
                    videoUrl: usman + "animated/scenery/cloudscape.1920x1080.mp4",
                    videoTitle: "4K Cloudscape · 1080p", soundPack: "glass"),

        // --- Phong cảnh 4K / 8K (6) ---
        GitHubTheme(id: "fullmoon_forest_8k", name: "Starry Forest 8K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .nature4K, isLight: false, isCustom: false,
                    bgHex: 0x07111A, cardHex: 0x0E1D2B, surfaceHex: 0x162B3D, borderHex: 0x25445E,
                    accentHex: 0x38BDF8, secondaryHex: 0x34D399, warnHex: 0xFDE047, dangerHex: 0xF87171,
                    textHex: 0xF0F9FF, textSecHex: 0x94B8D4,
                    imageUrl: usman + "static/scenery/full-moon-forest-night-dark-starry-sky-5k-8k-7952x5304-1684.jpg",
                    animatedUrl: dharmx + "animated/moon.gif",
                    videoUrl: usman + "animated/scenery/among-trees.1920x1080.mp4",
                    videoTitle: "Among Trees · 1080p", soundPack: "organic"),

        GitHubTheme(id: "ocean_wave_4k", name: "Inside Ocean Wave 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .nature4K, isLight: false, isCustom: false,
                    bgHex: 0x041720, cardHex: 0x082430, surfaceHex: 0x0F3445, borderHex: 0x1A526B,
                    accentHex: 0x06B6D4, secondaryHex: 0x22D3EE, warnHex: 0xFBBF24, dangerHex: 0xF43F5E,
                    textHex: 0xECFEFF, textSecHex: 0xA5F3FC,
                    imageUrl: usman + "static/scenery/wallpaperswide.com-inside-ocean-wave-wallpaper-3840x2160.jpg",
                    animatedUrl: ladybug + "waterfall.gif",
                    videoUrl: usman + "animated/scenery/blue-forest-waterfalls.1920x1080.mp4",
                    videoTitle: "Ocean & Falls · 1080p", soundPack: "zen"),

        GitHubTheme(id: "japan_torii_4k", name: "Kyoto Torii Forest 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .nature4K, isLight: false, isCustom: false,
                    bgHex: 0x140D0E, cardHex: 0x201517, surfaceHex: 0x2E1E21, borderHex: 0x4A2F34,
                    accentHex: 0xF43F5E, secondaryHex: 0x34D399, warnHex: 0xFBBF24, dangerHex: 0xEF4444,
                    textHex: 0xFFF1F2, textSecHex: 0xFDA4AF,
                    imageUrl: sayim + "wallpapers/Nature/nature-forest-torii-01.jpg",
                    animatedUrl: walle + "Pixel-Art/spring%20evening.gif",
                    videoUrl: usman + "animated/scenery/anime-mountain-landscape.1920x1080.mp4",
                    videoTitle: "Kyoto Mountain · 1080p", soundPack: "zen"),

        GitHubTheme(id: "yosemite_winter_4k", name: "Yosemite Alpine 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .nature4K, isLight: true, isCustom: false,
                    bgHex: 0xF0F6FC, cardHex: 0xFFFFFF, surfaceHex: 0xE2EEF8, borderHex: 0xC2D8EB,
                    accentHex: 0x0284C7, secondaryHex: 0x0D9488, warnHex: 0xD97706, dangerHex: 0xDC2626,
                    textHex: 0x0F172A, textSecHex: 0x475569,
                    imageUrl: usman + "static/scenery/yosemite-national-park-mountains-winter-sunny-day-landscape-3840x2400-37.jpg",
                    animatedUrl: walle + "Pixel-Art/alone.gif",
                    videoUrl: walle + "Live%20Wallpapers/snowlight-horizon.960x540.mp4",
                    videoTitle: "Snowlight Horizon", soundPack: "soft"),

        GitHubTheme(id: "nordic_fjord_4k", name: "Norway Village 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .nature4K, isLight: false, isCustom: false,
                    bgHex: 0x0D1719, cardHex: 0x152427, surfaceHex: 0x1E3236, borderHex: 0x2F4D54,
                    accentHex: 0x34D399, secondaryHex: 0x60A5FA, warnHex: 0xFBBF24, dangerHex: 0xF87171,
                    textHex: 0xECFDF5, textSecHex: 0xA7F3D0,
                    imageUrl: sayim + "wallpapers/Nature/nature-village-norway-01.jpg",
                    animatedUrl: ladybug + "sunset_live.gif",
                    videoUrl: usman + "animated/scenery/rivendell-landscape.1920x1080.mp4",
                    videoTitle: "Alpine Valley · 1080p", soundPack: "organic"),

        GitHubTheme(id: "architecture_5k", name: "Blue Mosque Dome 5K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .nature4K, isLight: false, isCustom: false,
                    bgHex: 0x0B111E, cardHex: 0x131C30, surfaceHex: 0x1D2945, borderHex: 0x2F426B,
                    accentHex: 0xF59E0B, secondaryHex: 0x38BDF8, warnHex: 0xFDE047, dangerHex: 0xF87171,
                    textHex: 0xFFFBEB, textSecHex: 0xFCD34D,
                    imageUrl: usman + "static/scenery/blue-mosque-sultan-5373x3707-10689.jpg",
                    animatedUrl: ladybug + "ruins_live.gif",
                    videoUrl: usman + "animated/scenery/sunset-bridge.1920x1080.mp4",
                    videoTitle: "Sunset Bridge · 1080p", soundPack: "cinematic"),

        // --- Cyber & Vũ trụ (6) ---
        GitHubTheme(id: "cyberpunk_2077_4k", name: "Cyberpunk 2077 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .cyberSpace, isLight: false, isCustom: false,
                    bgHex: 0x0E091A, cardHex: 0x17102B, surfaceHex: 0x231840, borderHex: 0x3B296B,
                    accentHex: 0xFCEE09, secondaryHex: 0x00F0FF, warnHex: 0xFF9E00, dangerHex: 0xFF0055,
                    textHex: 0xFAF5FF, textSecHex: 0xC4B5FD,
                    imageUrl: usman + "static/characters/cyberpunk-2077-3840x2160-13567.png",
                    animatedUrl: walle + "Pixel-Art/cyber4.gif",
                    videoUrl: usman + "animated/scenery/cyberpunk-city.1920x1080.mp4",
                    videoTitle: "Cyberpunk City · 1080p", soundPack: "arcade"),

        GitHubTheme(id: "synthwave_84", name: "SynthWave '84 Official", author: "Robb Owen", repoSlug: "robb0wen/synthwave-vscode",
                    category: .cyberSpace, isLight: false, isCustom: false,
                    bgHex: 0x0E091B, cardHex: 0x18112C, surfaceHex: 0x241B40, borderHex: 0x3D2E66,
                    accentHex: 0xFF2E97, secondaryHex: 0x00F0FF, warnHex: 0xFEDE5D, dangerHex: 0xFE4450,
                    textHex: 0xF5F3FF, textSecHex: 0xB8A9D9,
                    imageUrl: miles + "2022%20Wallpaper/wp7720819-retro-neon-race-4k-wallpapers.jpg",
                    animatedUrl: ladybug + "retro_city.gif",
                    videoUrl: colorful + "wallpapers-animated/Cyberpunk-2077-City-Live-Wallpaper.mp4",
                    videoTitle: "Synthwave Drive · 1080p", soundPack: "arcade"),

        GitHubTheme(id: "milky_way_4k", name: "Milky Way Cosmos 4K", author: "MilesCorporate", repoSlug: "MilesCorporate/The-Wallpaper-Collection",
                    category: .cyberSpace, isLight: false, isCustom: false,
                    bgHex: 0x070917, cardHex: 0x0F1329, surfaceHex: 0x181F3D, borderHex: 0x293463,
                    accentHex: 0x818CF8, secondaryHex: 0x38BDF8, warnHex: 0xFDE047, dangerHex: 0xF43F5E,
                    textHex: 0xEEF2FF, textSecHex: 0xA5B4FC,
                    imageUrl: miles + "2018-2020%20Wallpaper/milky-way-3840x2160-stars-4k-20311.jpg",
                    animatedUrl: wallz + "Animated/07.%20Animated.gif",
                    videoUrl: usman + "animated/misc/space-bedroom.1920x1080.mp4",
                    videoTitle: "Deep Space View · 1080p", soundPack: "scifi"),

        GitHubTheme(id: "nebula_purple_4k", name: "Deep Nebula Violet 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .cyberSpace, isLight: false, isCustom: false,
                    bgHex: 0x11081C, cardHex: 0x1B0E2C, surfaceHex: 0x271540, borderHex: 0x41236B,
                    accentHex: 0xE879F9, secondaryHex: 0x818CF8, warnHex: 0xFBBF24, dangerHex: 0xF43F5E,
                    textHex: 0xFAF5FF, textSecHex: 0xF0ABFC,
                    imageUrl: sayim + "wallpapers/Space/space-stars-purple-01.jpg",
                    animatedUrl: wallz + "Animated/08.%20Animated.gif",
                    videoUrl: usman + "animated/misc/galaxy-room.1920x1080.mp4",
                    videoTitle: "Galaxy Room · 1080p", soundPack: "dreamy"),

        GitHubTheme(id: "crimson_cosmos_4k", name: "Crimson Starfield 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .cyberSpace, isLight: false, isCustom: false,
                    bgHex: 0x17080B, cardHex: 0x240D12, surfaceHex: 0x33141B, borderHex: 0x54222D,
                    accentHex: 0xFB7185, secondaryHex: 0xF97316, warnHex: 0xFBBF24, dangerHex: 0xEF4444,
                    textHex: 0xFFF1F2, textSecHex: 0xFECDD3,
                    imageUrl: sayim + "wallpapers/Space/space-stars-red-01.jpg",
                    animatedUrl: wallz + "Animated/09.%20Animated.gif",
                    videoUrl: usman + "animated/misc/cyberpunk-bedroom.1920x1080.mp4",
                    videoTitle: "Crimson Room · 1080p", soundPack: "cinematic"),

        GitHubTheme(id: "urban_neon_4k", name: "Metro Neon City 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .cyberSpace, isLight: false, isCustom: false,
                    bgHex: 0x090F17, cardHex: 0x111B29, surfaceHex: 0x1A283C, borderHex: 0x2B4161,
                    accentHex: 0x22D3EE, secondaryHex: 0xF472B6, warnHex: 0xFBBF24, dangerHex: 0xF43F5E,
                    textHex: 0xECFEFF, textSecHex: 0xBAE6FD,
                    imageUrl: sayim + "wallpapers/Urban/urban-city-subway-01.jpg",
                    animatedUrl: dharmx + "animated/city.gif",
                    videoUrl: usman + "animated/misc/stray-midtown.1920x1080.mp4",
                    videoTitle: "Neon Midtown · 1080p", soundPack: "scifi"),

        // --- Anime & Pixel (5) ---
        GitHubTheme(id: "lofi_neon_4k", name: "Lo-Fi Neon Night 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .animePixel, isLight: false, isCustom: false,
                    bgHex: 0x120E21, cardHex: 0x1C1633, surfaceHex: 0x282047, borderHex: 0x413570,
                    accentHex: 0xC084FC, secondaryHex: 0x38BDF8, warnHex: 0xFDE047, dangerHex: 0xF43F5E,
                    textHex: 0xFAF5FF, textSecHex: 0xD8B4FE,
                    imageUrl: usman + "static/characters/lofi-boy-neon-art-3840x2160-15155.jpg",
                    animatedUrl: redyf + "lofi.gif",
                    videoUrl: usman + "animated/misc/cozy-bedroom-at-night.1920x1080.mp4",
                    videoTitle: "Cozy Night Room · 1080p", soundPack: "dreamy"),

        GitHubTheme(id: "japan_art_4k", name: "Japan Sunset Train 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .animePixel, isLight: false, isCustom: false,
                    bgHex: 0x1A0F14, cardHex: 0x291820, surfaceHex: 0x38212C, borderHex: 0x593546,
                    accentHex: 0xFB923C, secondaryHex: 0xF472B6, warnHex: 0xFDE047, dangerHex: 0xEF4444,
                    textHex: 0xFFF7ED, textSecHex: 0xFED7AA,
                    imageUrl: usman + "static/scenery/japan-artistic-3840x2160-25406.jpg",
                    animatedUrl: daoist + "Pixel%20Art/animated-street-evening.gif",
                    videoUrl: usman + "animated/scenery/anime-train-at-sunset.1920x1080.mp4",
                    videoTitle: "Sunset Train · 1080p", soundPack: "dreamy"),

        GitHubTheme(id: "edgerunners_4k", name: "Edgerunners Neon 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .animePixel, isLight: false, isCustom: false,
                    bgHex: 0x0A121C, cardHex: 0x121F2E, surfaceHex: 0x1B2D42, borderHex: 0x2C4869,
                    accentHex: 0x38BDF8, secondaryHex: 0xFACC15, warnHex: 0xFB923C, dangerHex: 0xF43F5E,
                    textHex: 0xF0F9FF, textSecHex: 0xBAE6FD,
                    imageUrl: sayim + "wallpapers/Anime/anime-edgerunners-01.png",
                    animatedUrl: daoist + "Pixel%20Art/animated-street-night.gif",
                    videoUrl: usman + "animated/scenery/night-railway.1920x1080.mp4",
                    videoTitle: "Night Railway · 1080p", soundPack: "scifi"),

        GitHubTheme(id: "ghibli_sky_4k", name: "Floating Sky Café 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .animePixel, isLight: false, isCustom: false,
                    bgHex: 0x10191C, cardHex: 0x18262B, surfaceHex: 0x22363D, borderHex: 0x35545E,
                    accentHex: 0x4ADE80, secondaryHex: 0x38BDF8, warnHex: 0xFDE047, dangerHex: 0xF87171,
                    textHex: 0xF0FDF4, textSecHex: 0xBBF7D0,
                    imageUrl: usman + "static/characters/totoro-minimalist-3840x2160-20906.png",
                    animatedUrl: ladybug + "chill.gif",
                    videoUrl: usman + "animated/scenery/flying-cafe.1920x1080.mp4",
                    videoTitle: "Flying Café · 1080p", soundPack: "organic"),

        GitHubTheme(id: "pixel_retro_room", name: "Pixel Chillhop Room", author: "JoshuaThadi", repoSlug: "JoshuaThadi/Wall-E-Desk",
                    category: .animePixel, isLight: false, isCustom: false,
                    bgHex: 0x14111F, cardHex: 0x201B30, surfaceHex: 0x2C2642, borderHex: 0x463D69,
                    accentHex: 0xF472B6, secondaryHex: 0xA78BFA, warnHex: 0xFDE047, dangerHex: 0xF43F5E,
                    textHex: 0xFDF2F8, textSecHex: 0xFBCFE8,
                    imageUrl: walle + "landscape-anime/echoes_of_sinnoh.png",
                    animatedUrl: walle + "Pixel-Art/cat%20run.gif",
                    videoUrl: usman + "animated/characters/mario-pixel-room.1920x1080.mp4",
                    videoTitle: "Pixel Room · 1080p", soundPack: "arcade"),

        // --- Siêu xe 8K & Gaming 4K (5) ---
        GitHubTheme(id: "gtr_nismo_8k", name: "Nissan GT-R Nismo 8K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .autoGaming, isLight: false, isCustom: false,
                    bgHex: 0x120B0D, cardHex: 0x1E1316, surfaceHex: 0x2B1C20, borderHex: 0x472E34,
                    accentHex: 0xEF4444, secondaryHex: 0x38BDF8, warnHex: 0xFBBF24, dangerHex: 0xF43F5E,
                    textHex: 0xFEF2F2, textSecHex: 0xFCA5A5,
                    imageUrl: usman + "static/automotive/nissan-gt-r-nismo-7680x4320-16686.jpg",
                    animatedUrl: ladybug + "nord_car_live.gif",
                    videoUrl: usman + "animated/cars/anime-jdm.1920x1080.mp4",
                    videoTitle: "JDM Night Drift · 1080p", soundPack: "cinematic"),

        GitHubTheme(id: "audi_concept_8k", name: "Audi R26 Concept 8K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .autoGaming, isLight: false, isCustom: false,
                    bgHex: 0x0E1014, cardHex: 0x171B22, surfaceHex: 0x222833, borderHex: 0x384152,
                    accentHex: 0xF97316, secondaryHex: 0x94A3B8, warnHex: 0xFBBF24, dangerHex: 0xEF4444,
                    textHex: 0xF8FAFC, textSecHex: 0xCBD5E1,
                    imageUrl: usman + "static/automotive/audi-r26-concept-8k-7680x4320-24660.jpg",
                    animatedUrl: ladybug + "retro2_live.gif",
                    videoUrl: usman + "animated/cars/bmw-m3-legend.1920x1080.mp4",
                    videoTitle: "M3 Night Legend · 1080p", soundPack: "mechanical"),

        GitHubTheme(id: "ducati_v4_4k", name: "Ducati Panigale V4 4K", author: "usman-369", repoSlug: "usman-369/wallpapers",
                    category: .autoGaming, isLight: false, isCustom: false,
                    bgHex: 0x14090A, cardHex: 0x210F11, surfaceHex: 0x301619, borderHex: 0x4F2429,
                    accentHex: 0xF43F5E, secondaryHex: 0xF59E0B, warnHex: 0xFDE047, dangerHex: 0xEF4444,
                    textHex: 0xFFF1F2, textSecHex: 0xFDA4AF,
                    imageUrl: usman + "static/automotive/ducati-panigale-v4-3840x2160-23803.jpg",
                    animatedUrl: wallz + "Animated/06.%20Animated.gif",
                    videoUrl: usman + "animated/cars/motorcycle-parked.1920x1080.mp4",
                    videoTitle: "Superbike Night · 1080p", soundPack: "cinematic"),

        GitHubTheme(id: "rog_cyber_4k", name: "ROG Cyberspace 4K", author: "MilesCorporate", repoSlug: "MilesCorporate/The-Wallpaper-Collection",
                    category: .autoGaming, isLight: false, isCustom: false,
                    bgHex: 0x0B0A14, cardHex: 0x141224, surfaceHex: 0x1F1C36, borderHex: 0x342E59,
                    accentHex: 0xFF0055, secondaryHex: 0x00F0FF, warnHex: 0xFACC15, dangerHex: 0xEF4444,
                    textHex: 0xF8FAFC, textSecHex: 0xE2E8F0,
                    imageUrl: miles + "2018-2020%20Wallpaper/ROG_wallpaper_Cyberspace_3840x2160.jpg",
                    animatedUrl: wallz + "Animated/02.%20Animated.gif",
                    videoUrl: usman + "animated/cars/cyberpunk-nissan-r31.1920x1080.mp4",
                    videoTitle: "Cyberpunk R31 · 1080p", soundPack: "arcade"),

        GitHubTheme(id: "gaming_retro_4k", name: "Retro Gaming Arena 4K", author: "sayimburak", repoSlug: "sayimburak/wallpapers",
                    category: .autoGaming, isLight: false, isCustom: false,
                    bgHex: 0x0D0F1C, cardHex: 0x15192E, surfaceHex: 0x202542, borderHex: 0x343C6B,
                    accentHex: 0x6366F1, secondaryHex: 0x22D3EE, warnHex: 0xFACC15, dangerHex: 0xF43F5E,
                    textHex: 0xEEF2FF, textSecHex: 0xC7D2FE,
                    imageUrl: sayim + "wallpapers/Gaming/game-retro-console-02.jpg",
                    animatedUrl: redyf + "programmer.gif",
                    videoUrl: usman + "animated/characters/hollow-knight-adventure.1920x1080.mp4",
                    videoTitle: "Hollow Adventure · 1080p", soundPack: "arcade"),

        // --- GitHub Code Classics (21) ---
        GitHubTheme(id: "github_dark", name: "GitHub Dark", author: "GitHub Primer", repoSlug: "primer/primitives",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x0D1117, cardHex: 0x161B22, surfaceHex: 0x21262D, borderHex: 0x30363D,
                    accentHex: 0x58A6FF, secondaryHex: 0x3FB950, warnHex: 0xD29922, dangerHex: 0xF85149,
                    textHex: 0xF0F6FC, textSecHex: 0x8B949E,
                    imageUrl: wallz + "Graphite%20Mono/04.%20Graphite%20Mono.png",
                    animatedUrl: walle + "Pixel-Art/codes.gif",
                    videoUrl: usman + "animated/misc/galaxy-room.1920x1080.mp4",
                    videoTitle: "Galaxy Desk · 1080p", soundPack: "minimal"),

        GitHubTheme(id: "github_dimmed", name: "GitHub Dimmed", author: "GitHub Primer", repoSlug: "primer/primitives",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1C2128, cardHex: 0x22272E, surfaceHex: 0x2D333B, borderHex: 0x444C56,
                    accentHex: 0x539BF5, secondaryHex: 0x57AB5A, warnHex: 0xC69026, dangerHex: 0xE5534B,
                    textHex: 0xADBAC7, textSecHex: 0x768390,
                    imageUrl: wallz + "Lucid%20Aurora/17.%20Lucid%20Aurora.jpg",
                    animatedUrl: walle + "Pixel-Art/lost.gif",
                    videoUrl: usman + "animated/scenery/night-railway.1920x1080.mp4",
                    videoTitle: "Night Railway · 1080p", soundPack: "minimal"),

        GitHubTheme(id: "github_light", name: "GitHub Light", author: "GitHub Primer", repoSlug: "primer/primitives",
                    category: .githubCode, isLight: true, isCustom: false,
                    bgHex: 0xF6F8FA, cardHex: 0xFFFFFF, surfaceHex: 0xEAEEF2, borderHex: 0xD0D7DE,
                    accentHex: 0x0969DA, secondaryHex: 0x1A7F37, warnHex: 0x9A6700, dangerHex: 0xCF222E,
                    textHex: 0x1F2328, textSecHex: 0x59636E,
                    imageUrl: wallz + "Frosted%20Glass/01.%20Frosted%20Glass.png",
                    animatedUrl: walle + "Pixel-Art/pink%20day.gif",
                    videoUrl: usman + "animated/scenery/cloudscape.1920x1080.mp4",
                    videoTitle: "Cloudscape · 1080p", soundPack: "glass"),

        GitHubTheme(id: "tokyo_night", name: "Tokyo Night", author: "enkia", repoSlug: "enkia/tokyo-night-vscode-theme",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1A1B26, cardHex: 0x24283B, surfaceHex: 0x292E42, borderHex: 0x3B4261,
                    accentHex: 0x7AA2F7, secondaryHex: 0xBB9AF7, warnHex: 0xE0AF68, dangerHex: 0xF7768E,
                    textHex: 0xC0CAF5, textSecHex: 0x9AA5CE,
                    imageUrl: wallz + "Sci-fi/12.%20Sci-fi.jpg",
                    animatedUrl: daoist + "Pixel%20Art/animated-street-night.gif",
                    videoUrl: usman + "animated/scenery/night-railway.1920x1080.mp4",
                    videoTitle: "Tokyo Night Rail · 1080p", soundPack: "scifi"),

        GitHubTheme(id: "catppuccin_mocha", name: "Catppuccin Mocha", author: "Catppuccin", repoSlug: "catppuccin/catppuccin",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1E1E2E, cardHex: 0x26263A, surfaceHex: 0x313244, borderHex: 0x45475A,
                    accentHex: 0xCBA6F7, secondaryHex: 0x89B4FA, warnHex: 0xF9E2AF, dangerHex: 0xF38BA8,
                    textHex: 0xCDD6F4, textSecHex: 0xA6ADC8,
                    imageUrl: wallz + "Catppuccin%20Mocha/20.%20Catppuccin%20Mocha.jpg",
                    animatedUrl: walle + "Pixel-Art/cat%20run.gif",
                    videoUrl: usman + "animated/misc/galaxy-room.1920x1080.mp4",
                    videoTitle: "Lo-Fi Galaxy · 1080p", soundPack: "dreamy"),

        GitHubTheme(id: "catppuccin_latte", name: "Catppuccin Latte", author: "Catppuccin", repoSlug: "catppuccin/catppuccin",
                    category: .githubCode, isLight: true, isCustom: false,
                    bgHex: 0xEFF1F5, cardHex: 0xFFFFFF, surfaceHex: 0xE6E9EF, borderHex: 0xCCD0DA,
                    accentHex: 0x8839EF, secondaryHex: 0x1E66F5, warnHex: 0xDF8E1D, dangerHex: 0xD20F39,
                    textHex: 0x4C4F69, textSecHex: 0x6C6F85,
                    imageUrl: wallz + "Catppuccin%20Latte/07.%20Catppuccin%20Latte.jpg",
                    animatedUrl: walle + "Pixel-Art/pink%20day.gif",
                    videoUrl: usman + "animated/scenery/cloudscape.1920x1080.mp4",
                    videoTitle: "Bright Cloudscape · 1080p", soundPack: "soft"),

        GitHubTheme(id: "dracula", name: "Dracula Official", author: "Dracula", repoSlug: "dracula/dracula-theme",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x282A36, cardHex: 0x313444, surfaceHex: 0x3B3F54, borderHex: 0x44475A,
                    accentHex: 0xBD93F9, secondaryHex: 0x50FA7B, warnHex: 0xF1FA8C, dangerHex: 0xFF5555,
                    textHex: 0xF8F8F2, textSecHex: 0xB8C0E0,
                    imageUrl: draculaW + "first-collection/base-vertical.png",
                    animatedUrl: walle + "Pixel-Art/the%20outsiders.gif",
                    videoUrl: usman + "animated/characters/infinity-castle.1920x1080.mp4",
                    videoTitle: "Infinity Castle · 1080p", soundPack: "cinematic"),

        GitHubTheme(id: "nord", name: "Nord Polar", author: "Nord Theme", repoSlug: "nordtheme/nord",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x2E3440, cardHex: 0x3B4252, surfaceHex: 0x434C5E, borderHex: 0x4C566A,
                    accentHex: 0x88C0D0, secondaryHex: 0x81A1C1, warnHex: 0xEBCB8B, dangerHex: 0xBF616A,
                    textHex: 0xECEFF4, textSecHex: 0xD8DEE9,
                    imageUrl: nordic + "dynamic-wallpapers/FluidifiedST/ign_FluidifiedST-2.png",
                    animatedUrl: walle + "Pixel-Art/alone.gif",
                    videoUrl: walle + "Live%20Wallpapers/snowlight-horizon.960x540.mp4",
                    videoTitle: "Snowlight Horizon", soundPack: "zen"),

        GitHubTheme(id: "one_dark_pro", name: "One Dark Pro", author: "Binaryify", repoSlug: "Binaryify/OneDark-Pro",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x21252B, cardHex: 0x282C34, surfaceHex: 0x313640, borderHex: 0x3E4451,
                    accentHex: 0x61AFEF, secondaryHex: 0x98C379, warnHex: 0xE5C07B, dangerHex: 0xE06C75,
                    textHex: 0xABB2BF, textSecHex: 0x828997,
                    imageUrl: wallz + "One%20Dark/04.%20One%20Dark.png",
                    animatedUrl: walle + "Pixel-Art/drink.gif",
                    videoUrl: usman + "animated/misc/cassette.1920x1080.mp4",
                    videoTitle: "Retro Cassette · 1080p", soundPack: "mechanical"),

        GitHubTheme(id: "gruvbox_dark", name: "Gruvbox Dark", author: "morhetz", repoSlug: "morhetz/gruvbox",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1D2021, cardHex: 0x282828, surfaceHex: 0x32302F, borderHex: 0x504945,
                    accentHex: 0xFE8019, secondaryHex: 0xB8BB26, warnHex: 0xFABD2F, dangerHex: 0xFB4934,
                    textHex: 0xEBDBB2, textSecHex: 0xBDAE93,
                    imageUrl: wallz + "Gruvbox%20Retro/03.%20Gruvbox%20Retro.jpg",
                    animatedUrl: walle + "Pixel-Art/bored%20pub.gif",
                    videoUrl: usman + "animated/scenery/sunset-over-silent-horizon.1920x1080.mp4",
                    videoTitle: "Warm Horizon · 1080p", soundPack: "mechanical"),

        GitHubTheme(id: "rose_pine", name: "Rosé Pine", author: "Rosé Pine", repoSlug: "rose-pine/vscode",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x191724, cardHex: 0x1F1D2E, surfaceHex: 0x26233A, borderHex: 0x403D52,
                    accentHex: 0xEBBCBA, secondaryHex: 0xC4A7E7, warnHex: 0xF6C177, dangerHex: 0xEB6F92,
                    textHex: 0xE0DEF4, textSecHex: 0x908CAA,
                    imageUrl: wallz + "Ros%C3%A9%20Pine/15.%20Ros%C3%A9%20Pine.jpg",
                    animatedUrl: walle + "Pixel-Art/spring%20evening.gif",
                    videoUrl: usman + "animated/scenery/anime-train-at-sunset.1920x1080.mp4",
                    videoTitle: "Sunset Train · 1080p", soundPack: "dreamy"),

        GitHubTheme(id: "kanagawa_wave", name: "Kanagawa Wave", author: "rebelot", repoSlug: "rebelot/kanagawa.nvim",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1F1F28, cardHex: 0x2A2A37, surfaceHex: 0x363646, borderHex: 0x54546D,
                    accentHex: 0x7E9CD8, secondaryHex: 0x957FB8, warnHex: 0xE6C384, dangerHex: 0xC34043,
                    textHex: 0xDCD7BA, textSecHex: 0xA6A69C,
                    imageUrl: wallz + "Abyssal%20Wave/08.%20Abyssal%20Wave.png",
                    animatedUrl: walle + "Pixel-Art/boat%20house%20dark.gif",
                    videoUrl: usman + "animated/scenery/night-railway.1920x1080.mp4",
                    videoTitle: "Kanagawa Night Coast · 1080p", soundPack: "zen"),

        GitHubTheme(id: "night_owl", name: "Night Owl", author: "Sarah Drasner", repoSlug: "sdras/night-owl-vscode-theme",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x011627, cardHex: 0x0B253A, surfaceHex: 0x13334C, borderHex: 0x1D4463,
                    accentHex: 0x82AAFF, secondaryHex: 0x7FDBCA, warnHex: 0xADDB67, dangerHex: 0xEF5350,
                    textHex: 0xD6DEEB, textSecHex: 0x8CA6C2,
                    imageUrl: wallz + "Rain%20Dark/02.%20Rain%20Dark.jpg",
                    animatedUrl: daoist + "Pixel%20Art/animated-street-night.gif",
                    videoUrl: usman + "animated/scenery/night-railway.1920x1080.mp4",
                    videoTitle: "Midnight Rail · 1080p", soundPack: "scifi"),

        GitHubTheme(id: "ayu_mirage", name: "Ayu Mirage", author: "Ayu Theme", repoSlug: "ayu-theme/vscode-ayu",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1F2430, cardHex: 0x252B39, surfaceHex: 0x2F3748, borderHex: 0x3E485E,
                    accentHex: 0xFFCC66, secondaryHex: 0x73D0FF, warnHex: 0xBAE67E, dangerHex: 0xF28779,
                    textHex: 0xCBCCC6, textSecHex: 0x8A95A5,
                    imageUrl: wallz + "Solar%20Pulse/05.%20Solar%20Pulse.jpg",
                    animatedUrl: daoist + "Pixel%20Art/animated-street-evening.gif",
                    videoUrl: usman + "animated/scenery/sunset-over-silent-horizon.1920x1080.mp4",
                    videoTitle: "Golden Horizon · 1080p", soundPack: "studio"),

        GitHubTheme(id: "everforest_dark", name: "Everforest Dark", author: "sainnhe", repoSlug: "sainnhe/everforest",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x232A2E, cardHex: 0x2D353B, surfaceHex: 0x374247, borderHex: 0x475258,
                    accentHex: 0xA7C080, secondaryHex: 0x7FBBB3, warnHex: 0xDBBC7F, dangerHex: 0xE67E80,
                    textHex: 0xD3C6AA, textSecHex: 0x9DA9A0,
                    imageUrl: wallz + "Greenify/01.%20Greenify.jpg",
                    animatedUrl: walle + "Pixel-Art/scene.gif",
                    videoUrl: usman + "animated/scenery/anime-mountain-landscape.1920x1080.mp4",
                    videoTitle: "Forest Mountain · 1080p", soundPack: "organic"),

        GitHubTheme(id: "poimandres", name: "Poimandres", author: "drcmda", repoSlug: "drcmda/poimandres-theme",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x1B1E28, cardHex: 0x232735, surfaceHex: 0x2D3244, borderHex: 0x3D445C,
                    accentHex: 0x5DE4C7, secondaryHex: 0xADD7FF, warnHex: 0xFFFAC2, dangerHex: 0xD0679D,
                    textHex: 0xE4F0FB, textSecHex: 0xA6ACCD,
                    imageUrl: wallz + "Lucid%20Aurora/17.%20Lucid%20Aurora.jpg",
                    animatedUrl: adiamb + ".previews_gif/not_yet_categorized/kling_video_seamless_loop.gif",
                    videoUrl: adiamb + "not_yet_categorized/kling_video_seamless_loop.mp4",
                    videoTitle: "Seamless Nebula · 1080p", soundPack: "glass"),

        GitHubTheme(id: "vitesse_dark", name: "Vitesse Dark", author: "Anthony Fu", repoSlug: "antfu/vscode-theme-vitesse",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x121212, cardHex: 0x1A1A1A, surfaceHex: 0x242424, borderHex: 0x333333,
                    accentHex: 0x4D9375, secondaryHex: 0x80A665, warnHex: 0xE6CC77, dangerHex: 0xCB7676,
                    textHex: 0xDBD7CA, textSecHex: 0x8E908C,
                    imageUrl: wallz + "Graphite%20Mono/04.%20Graphite%20Mono.png",
                    animatedUrl: walle + "Pixel-Art/codes.gif",
                    videoUrl: usman + "animated/misc/playstation-controlle.1920x1080.mp4",
                    videoTitle: "Minimal Glow · 1080p", soundPack: "minimal"),

        GitHubTheme(id: "palenight", name: "Palenight", author: "whizkydee", repoSlug: "whizkydee/vscode-material-palenight",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x212433, cardHex: 0x292D3E, surfaceHex: 0x34394E, borderHex: 0x444B66,
                    accentHex: 0xC792EA, secondaryHex: 0x82AAFF, warnHex: 0xFFCB6B, dangerHex: 0xFF5370,
                    textHex: 0xE0E5F5, textSecHex: 0x959DCB,
                    imageUrl: wallz + "Paranoid%20Sweet/22.%20Paranoid%20Sweet.jpg",
                    animatedUrl: adiamb + ".previews_gif/abstract/47-test.gif",
                    videoUrl: usman + "animated/cars/retro-nissan.1920x1080.mp4",
                    videoTitle: "Retro Synth Drive · 1080p", soundPack: "dreamy"),

        GitHubTheme(id: "monokai_pro", name: "Monokai Pro", author: "Monokai", repoSlug: "monokai/monokai-pro",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x221F22, cardHex: 0x2D2A2E, surfaceHex: 0x383539, borderHex: 0x4D494E,
                    accentHex: 0xFFD866, secondaryHex: 0x78DCE8, warnHex: 0xA9DC76, dangerHex: 0xFF6188,
                    textHex: 0xFCFCFA, textSecHex: 0xA59FA8,
                    imageUrl: wallz + "Monokai/05.%20Monokai.jpg",
                    animatedUrl: walle + "Pixel-Art/salon.gif",
                    videoUrl: colorful + "wallpapers-animated/Cyberpunk-2077-City-Live-Wallpaper.mp4",
                    videoTitle: "Night City · 1080p", soundPack: "arcade"),

        GitHubTheme(id: "solarized_dark", name: "Solarized Dark", author: "Ethan Schoonover", repoSlug: "altercation/solarized",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x00212B, cardHex: 0x002B36, surfaceHex: 0x073642, borderHex: 0x144B59,
                    accentHex: 0x2AA198, secondaryHex: 0x268BD2, warnHex: 0xB58900, dangerHex: 0xDC322F,
                    textHex: 0xE6EFEF, textSecHex: 0x93A1A1,
                    imageUrl: wallz + "Solarized%20Dark/17.%20Solarized%20Dark.png",
                    animatedUrl: walle + "Pixel-Art/boat%20house%20dark.gif",
                    videoUrl: usman + "animated/scenery/anime-train-at-sunset.1920x1080.mp4",
                    videoTitle: "Ocean Rail · 1080p", soundPack: "zen"),

        GitHubTheme(id: "oxocarbon_dark", name: "IBM Oxocarbon", author: "Nyoom", repoSlug: "nyoom-engineering/oxocarbon.nvim",
                    category: .githubCode, isLight: false, isCustom: false,
                    bgHex: 0x161616, cardHex: 0x202020, surfaceHex: 0x2B2B2B, borderHex: 0x3D3D3D,
                    accentHex: 0x78A9FF, secondaryHex: 0xFF7EB6, warnHex: 0x42BE65, dangerHex: 0xEE5396,
                    textHex: 0xF2F4F8, textSecHex: 0xDDE1E6,
                    imageUrl: redyf + "oxocarbon/oxocarbon.png",
                    animatedUrl: wallz + "Animated/01.%20Animated.gif",
                    videoUrl: usman + "animated/misc/stray-midtown.1920x1080.mp4",
                    videoTitle: "IBM Cyber · 1080p", soundPack: "scifi"),
    ]

    public static func theme(byID id: String, custom: [GitHubTheme]) -> GitHubTheme {
        if let found = builtInThemes.first(where: { $0.id == id }) { return found }
        if let found = custom.first(where: { $0.id == id }) { return found }
        return builtInThemes[0]
    }

    /// Live GitHub VS Code JSON / Raw Media Importer (supports .json, .mp4, .gif, .png, .jpg, .webp)
    public static func importFromGitHubURL(_ rawInput: String) async throws -> GitHubTheme {
        let normalized = rawInput
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "https://github.com/", with: "https://raw.githubusercontent.com/")
            .replacingOccurrences(of: "/blob/", with: "/")
        guard let url = URL(string: normalized) else {
            throw NSError(domain: "ThemeCatalog", code: 1, userInfo: [NSLocalizedDescriptionKey: "URL GitHub không hợp lệ"])
        }
        let low = normalized.lowercased()
        let base = builtInThemes[0]
        let fileName = url.deletingPathExtension().lastPathComponent.removingPercentEncoding ?? "GitHub Custom"
        let id = "custom_\(abs(normalized.hashValue))"

        if low.hasSuffix(".mp4") || low.hasSuffix(".mov") {
            return GitHubTheme(
                id: id, name: fileName, author: "GitHub", repoSlug: extractRepoSlug(normalized),
                category: .imported, isLight: false, isCustom: true,
                bgHex: base.bgHex, cardHex: base.cardHex, surfaceHex: base.surfaceHex, borderHex: base.borderHex,
                accentHex: base.accentHex, secondaryHex: base.secondaryHex, warnHex: base.warnHex, dangerHex: base.dangerHex,
                textHex: base.textHex, textSecHex: base.textSecHex,
                imageUrl: base.imageUrl, animatedUrl: base.animatedUrl, videoUrl: normalized,
                videoTitle: fileName, soundPack: "studio"
            )
        }
        if low.hasSuffix(".gif") || low.hasSuffix(".webp") {
            return GitHubTheme(
                id: id, name: fileName, author: "GitHub", repoSlug: extractRepoSlug(normalized),
                category: .imported, isLight: false, isCustom: true,
                bgHex: base.bgHex, cardHex: base.cardHex, surfaceHex: base.surfaceHex, borderHex: base.borderHex,
                accentHex: base.accentHex, secondaryHex: base.secondaryHex, warnHex: base.warnHex, dangerHex: base.dangerHex,
                textHex: base.textHex, textSecHex: base.textSecHex,
                imageUrl: base.imageUrl, animatedUrl: normalized, videoUrl: base.videoUrl,
                videoTitle: base.videoTitle, soundPack: "dreamy"
            )
        }
        if low.hasSuffix(".png") || low.hasSuffix(".jpg") || low.hasSuffix(".jpeg") {
            return GitHubTheme(
                id: id, name: fileName, author: "GitHub", repoSlug: extractRepoSlug(normalized),
                category: .imported, isLight: false, isCustom: true,
                bgHex: base.bgHex, cardHex: base.cardHex, surfaceHex: base.surfaceHex, borderHex: base.borderHex,
                accentHex: base.accentHex, secondaryHex: base.secondaryHex, warnHex: base.warnHex, dangerHex: base.dangerHex,
                textHex: base.textHex, textSecHex: base.textSecHex,
                imageUrl: normalized, animatedUrl: base.animatedUrl, videoUrl: base.videoUrl,
                videoTitle: base.videoTitle, soundPack: "glass"
            )
        }

        // Parse VS Code / GitHub JSON Theme Colors
        let (data, _) = try await URLSession.shared.data(from: url)
        let stripped = String(data: data, encoding: .utf8)?
            .replacingOccurrences(of: "//[^\n]*", with: "", options: .regularExpression) ?? "{}"
        let jsonObj = (try? JSONSerialization.jsonObject(with: Data(stripped.utf8)) as? [String: Any]) ?? [:]
        let colors = (jsonObj["colors"] as? [String: String]) ?? [:]

        let bg = parseHex(colors["editor.background"] ?? colors["sideBar.background"]) ?? 0x0D1117
        let card = parseHex(colors["sideBar.background"] ?? colors["activityBar.background"]) ?? 0x161B22
        let accent = parseHex(colors["button.background"] ?? colors["focusBorder"] ?? colors["textLink.foreground"]) ?? 0x58A6FF
        let sec = parseHex(colors["textLink.activeForeground"] ?? colors["terminal.ansiCyan"]) ?? 0x38BDF8
        let txt = parseHex(colors["editor.foreground"] ?? colors["foreground"]) ?? ContrastMath.onColorHex(for: bg)
        let isLight = ContrastMath.relativeLuminance(bg) > 0.45
        let name = (jsonObj["name"] as? String)?.isEmpty == false ? (jsonObj["name"] as! String) : fileName

        return GitHubTheme(
            id: id, name: name, author: "GitHub", repoSlug: extractRepoSlug(normalized),
            category: .imported, isLight: isLight, isCustom: true,
            bgHex: bg, cardHex: card, surfaceHex: isLight ? 0xE5EAF0 : 0x222733, borderHex: isLight ? 0xCBD5E1 : 0x333B4D,
            accentHex: accent, secondaryHex: sec, warnHex: 0xFBBF24, dangerHex: 0xF87171,
            textHex: txt, textSecHex: isLight ? 0x59636E : 0x94A3B8,
            imageUrl: base.imageUrl, animatedUrl: base.animatedUrl, videoUrl: base.videoUrl,
            videoTitle: base.videoTitle, soundPack: "studio"
        )
    }

    private static func parseHex(_ s: String?) -> UInt32? {
        guard var raw = s?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        if raw.hasPrefix("#") { raw.removeFirst() }
        if raw.count >= 6 { raw = String(raw.prefix(6)) }
        return UInt32(raw, radix: 16)
    }

    private static func extractRepoSlug(_ url: String) -> String {
        if let range = url.range(of: "raw.githubusercontent.com/") {
            let parts = url[range.upperBound...].split(separator: "/")
            if parts.count >= 2 { return "\(parts[0])/\(parts[1])" }
        }
        return "github/theme"
    }
}
