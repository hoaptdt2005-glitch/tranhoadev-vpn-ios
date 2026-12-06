import SwiftUI

@main
public struct TranHoaDevApp: App {
    @StateObject private var state = AppState()

    public init() {}

    public var body: some Scene {
        WindowGroup {
            RootContainerView()
                .environmentObject(state)
                .preferredColorScheme(state.currentTheme.isLight ? .light : .dark)
        }
    }
}

// MARK: - Shared Premium Press ButtonStyle & Frosted Glass Card Modifier

public struct TactilePressStyle: ButtonStyle {
    public var scale: CGFloat = 0.97

    public init(scale: CGFloat = 0.97) {
        self.scale = scale
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .opacity(configuration.isPressed ? 0.90 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

public extension View {
    /// Layered native iOS frosted glass surface: real .ultraThinMaterial blur + theme card tint + crisp border.
    func glassCard(theme: GitHubTheme, opacity: Double, radius: CGFloat = 20, borderColor: Color? = nil, borderWidth: CGFloat = 1) -> some View {
        self
            .background(
                ZStack {
                    Rectangle().fill(.ultraThinMaterial)
                    theme.card.opacity(max(0.45, opacity * 0.82))
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(borderColor ?? theme.border.opacity(0.85), lineWidth: borderWidth)
            )
            .shadow(color: Color.black.opacity(theme.isLight ? 0.08 : 0.24), radius: 12, y: 4)
    }
}

struct RootContainerView: View {
    @EnvironmentObject var state: AppState
    @State private var pureCinemaHiddenHUD: Bool = false

    var body: some View {
        let t = state.currentTheme

        ZStack {
            if state.homeShowcaseCollapsed && state.selectedTab == 0 {
                HomeShowcaseOverlayView(pureCinemaHiddenHUD: $pureCinemaHiddenHUD)
                    .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    // Active Tab Content (transparent over live 4K/GIF/Video backdrop, strictly viewport-bounded)
                    Group {
                        switch state.selectedTab {
                        case 0:
                            HomeView()
                        case 1:
                            ServersView()
                        case 2:
                            GameBoostView()
                        default:
                            AdBlockView(isModalSheet: false)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    // Sleek Frosted Floating Bottom Tab Bar
                    CustomBottomTabBar(
                        selectedTab: $state.selectedTab,
                        theme: t,
                        glassOpacity: state.glassOpacity.opacity,
                        onSelect: { state.hapticLight() }
                    )
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
            }

            // Floating Toast Pill
            if let toast = state.toastBanner {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(t.text)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            ZStack {
                                Capsule().fill(.ultraThinMaterial)
                                Capsule().fill(t.card.opacity(0.88))
                            }
                        )
                        .overlay(Capsule().stroke(t.accent.opacity(0.75), lineWidth: 1))
                        .shadow(color: .black.opacity(0.32), radius: 10, y: 4)
                        .padding(.horizontal, 20)
                        .padding(.bottom, state.homeShowcaseCollapsed ? 90 : 84)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Layer 0 via .background(): landscape 4K/8K/GIF/Video NEVER expands SwiftUI root width!
        .background(
            LiveBackdropLayerView()
                .ignoresSafeArea()
        )
        .sheet(isPresented: $state.showThemeStudio) {
            ThemeStudioView()
                .environmentObject(state)
                .preferredColorScheme(state.currentTheme.isLight ? .light : .dark)
        }
        .sheet(isPresented: $state.showAdBlockStudio) {
            AdBlockView(isModalSheet: true)
                .environmentObject(state)
                .preferredColorScheme(state.currentTheme.isLight ? .light : .dark)
        }
    }
}

// MARK: - Custom Frosted Theme-Aware Floating Bottom Tab Bar

struct CustomBottomTabBar: View {
    @Binding var selectedTab: Int
    let theme: GitHubTheme
    let glassOpacity: Double
    let onSelect: () -> Void

    private let items: [(idx: Int, title: String, icon: String)] = [
        (0, "Trang chủ", "house.fill"),
        (1, "Máy chủ", "server.rack"),
        (2, "Game & AI", "bolt.shield.fill"),
        (3, "Chặn QC", "shield.lefthalf.filled"),
    ]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items, id: \.idx) { item in
                let active = (selectedTab == item.idx)
                Button {
                    if selectedTab != item.idx {
                        onSelect()
                        withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                            selectedTab = item.idx
                        }
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 16.5, weight: active ? .bold : .medium))
                        Text(item.title)
                            .font(.system(size: 10.5, weight: active ? .bold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundColor(active ? theme.accent : theme.textSec)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .background(active ? theme.accent.opacity(0.16) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressStyle(scale: 0.94))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .glassCard(theme: theme, opacity: max(0.82, glassOpacity), radius: 24)
        .padding(.horizontal, 14)
        .padding(.top, 4)
        .padding(.bottom, 6)
    }
}

// MARK: - GeometryReader-Locked Full-Bleed 4K / GIF / 60fps Video Backdrop Layer

struct LiveBackdropLayerView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        let t = state.currentTheme
        let clear = state.homeShowcaseCollapsed

        GeometryReader { geo in
            ZStack {
                // Smooth themed fallback canvas (never flat harsh black before 4K image finishes downloading)
                LinearGradient(
                    colors: [
                        t.bg,
                        t.card.opacity(0.92),
                        t.accent.opacity(t.isLight ? 0.14 : 0.20),
                        t.bg,
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                if state.backdropMode == .image4K, let img = state.loadedBackdropImage {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: state.videoFitMode == .original ? .fit : .fill)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .transition(.opacity)
                } else if state.backdropMode == .animatedGIF, let gifURL = state.loadedGifFileURL {
                    AnimatedGIFBackdropView(fileURL: gifURL, fitMode: state.videoFitMode)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else if state.backdropMode == .videoHD, let vidURL = state.loadedVideoFileURL {
                    VideoBackdropView(
                        fileURL: vidURL,
                        fitMode: clear ? .fill : state.videoFitMode,
                        speedRate: state.videoSpeedMode.rate,
                        muted: state.videoMuted,
                        showcaseClear: clear
                    )
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                }

                // Adaptive contrast scrim + subtle top/bottom edge vignette for crisp legibility
                if state.backdropMode != .gradient {
                    t.bg.opacity(clear ? 0.04 : state.scrimLevel.opacity)
                    if !clear {
                        LinearGradient(
                            colors: [t.bg.opacity(0.45), .clear, .clear, t.bg.opacity(0.55)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
    }
}

// MARK: - Home Collapse Showcase Mode (>82% Unobstructed 4K / 3D / GIF / Video View)

struct HomeShowcaseOverlayView: View {
    @EnvironmentObject var state: AppState
    @Binding var pureCinemaHiddenHUD: Bool

    var body: some View {
        let t = state.currentTheme
        let rad = min(state.buttonShape.radius, 22)

        ZStack {
            // Transparent center canvas: tap anywhere to toggle 100% Pure Cinema view!
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    state.hapticLight()
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                        pureCinemaHiddenHUD.toggle()
                    }
                }

            VStack(spacing: 0) {
                // Top floating frosted status capsule (respects Dynamic Island / Notch safe area)
                if !pureCinemaHiddenHUD {
                    HStack(spacing: 10) {
                        Circle()
                            .fill(state.vpn.isConnected ? Color.green : t.accent)
                            .frame(width: 9, height: 9)
                            .shadow(color: (state.vpn.isConnected ? Color.green : t.accent).opacity(0.75), radius: 5)
                        VStack(alignment: .leading, spacing: 1) {
                            let pingTxt = (state.selectedServer?.lastPingMs ?? -1) > 0
                                ? " · \(state.selectedServer!.lastPingMs) ms" : ""
                            Text("\(state.vpn.statusMessage) · \(state.connectionMode.title)\(pingTxt)")
                                .font(.caption.bold())
                                .foregroundColor(state.vpn.isConnected ? .green : t.text)
                                .lineLimit(1)
                            Text("\(state.selectedServer?.remarks ?? "Chưa chọn máy chủ") · \(t.name)")
                                .font(.caption2)
                                .foregroundColor(t.textSec)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        Button {
                            state.hapticLight()
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                state.homeShowcaseCollapsed = false
                            }
                        } label: {
                            Text("Mở rộng")
                                .font(.caption.bold())
                                .foregroundColor(t.text)
                                .lineLimit(1)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(t.surface.opacity(0.88))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .glassCard(theme: t, opacity: 0.72, radius: rad, borderColor: t.accent.opacity(0.65))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()

                // Bottom floating ultra-compact action dock
                if !pureCinemaHiddenHUD {
                    HStack(spacing: 6) {
                        Button {
                            state.hapticMedium()
                            Task { await state.toggleVPN() }
                        } label: {
                            Text(state.vpn.isConnected ? "Ngắt VPN" : "Kết nối")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundColor(state.vpn.isConnected ? .white : (state.buttonStyle == .neon ? t.accent : t.onAccent))
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 40)
                                .background(state.vpn.isConnected ? Color.red.opacity(0.88)
                                            : (state.buttonStyle == .neon ? t.bg.opacity(0.85) : t.accent))
                                .overlay(RoundedRectangle(cornerRadius: rad, style: .continuous).stroke(t.accent, lineWidth: state.buttonStyle == .neon ? 1.5 : 0))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())

                        Button {
                            state.hapticLight()
                            state.connectionMode = (state.connectionMode == .game) ? .social : .game
                            state.showToast("Đã chuyển sang \(state.connectionMode.title)")
                        } label: {
                            Text(state.connectionMode == .game ? "Game" : "MXH")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundColor(t.accent)
                                .padding(.horizontal, 10)
                                .frame(minHeight: 40)
                                .background(t.accent.opacity(0.18))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())

                        Button {
                            state.hapticLight()
                            state.showAdBlockStudio = true
                        } label: {
                            Text(state.adBlock.masterEnabled ? "QC" : "QC Tắt")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundColor(state.adBlock.masterEnabled ? t.accent : t.textSec)
                                .padding(.horizontal, 9)
                                .frame(minHeight: 40)
                                .background(t.surface.opacity(0.82))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())

                        Button {
                            state.hapticLight()
                            state.showThemeStudio = true
                        } label: {
                            Text("Theme")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundColor(t.secondary)
                                .padding(.horizontal, 10)
                                .frame(minHeight: 40)
                                .background(t.secondary.opacity(0.18))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())

                        Button {
                            state.hapticLight()
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                state.homeShowcaseCollapsed = false
                            }
                        } label: {
                            Text("Mở")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundColor(t.text)
                                .padding(.horizontal, 10)
                                .frame(minHeight: 40)
                                .background(t.surface.opacity(0.86))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())
                    }
                    .padding(8)
                    .glassCard(theme: t, opacity: 0.74, radius: rad, borderColor: t.accent.opacity(0.65))
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
