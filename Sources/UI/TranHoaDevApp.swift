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

struct RootContainerView: View {
    @EnvironmentObject var state: AppState
    @State private var selectedTab: Int = 0
    @State private var pureCinemaHiddenHUD: Bool = false

    var body: some View {
        let t = state.currentTheme

        ZStack {
            // Layer 1: Normal 4-Tab Interface (100% transparent over live backdrop!) vs Showcase Mode
            if state.homeShowcaseCollapsed && selectedTab == 0 {
                HomeShowcaseOverlayView(pureCinemaHiddenHUD: $pureCinemaHiddenHUD)
                    .transition(.opacity)
            } else {
                VStack(spacing: 0) {
                    // Active Tab Content (strictly bounded to viewport width — zero TabView opaque UIKit cover!)
                    Group {
                        switch selectedTab {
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

                    // Sleek Custom Theme-Aware Floating Bottom Tab Bar
                    CustomBottomTabBar(selectedTab: $selectedTab, theme: t, glassOpacity: state.glassOpacity.opacity)
                }
            }

            // Toast banner
            if let toast = state.toastBanner {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(t.text)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(t.card.opacity(0.94))
                        .overlay(Capsule().stroke(t.accent.opacity(0.75), lineWidth: 1))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.35), radius: 8, y: 3)
                        .padding(.horizontal, 20)
                        .padding(.bottom, state.homeShowcaseCollapsed ? 86 : 78)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .allowsHitTesting(false)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Layer 0: Placed via .background() so landscape 4K images/GIFs/Videos NEVER expand root layout width!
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

// MARK: - Custom Transparent Theme-Aware Bottom Tab Bar (Zero Opaque UIKit Hosting Layer)

struct CustomBottomTabBar: View {
    @Binding var selectedTab: Int
    let theme: GitHubTheme
    let glassOpacity: Double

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
                    withAnimation(.easeInOut(duration: 0.16)) {
                        selectedTab = item.idx
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 16, weight: active ? .bold : .medium))
                        Text(item.title)
                            .font(.system(size: 10.5, weight: active ? .bold : .medium))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundColor(active ? theme.accent : theme.textSec)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(active ? theme.accent.opacity(0.15) : Color.clear)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(theme.card.opacity(max(0.84, glassOpacity)))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(theme.border.opacity(0.9), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.28), radius: 12, y: 4)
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
                t.bg

                if state.backdropMode == .image4K, let img = state.loadedBackdropImage {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: state.videoFitMode == .original ? .fit : .fill)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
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

                // Adaptive contrast scrim (lifted cleanly in Showcase Mode!)
                if state.backdropMode != .gradient {
                    t.bg.opacity(clear ? 0.04 : state.scrimLevel.opacity)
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
                    withAnimation(.easeInOut(duration: 0.2)) {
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
                        Button("Mở rộng") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.homeShowcaseCollapsed = false
                            }
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.text)
                        .lineLimit(1)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(t.surface.opacity(0.88))
                        .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .background(t.card.opacity(0.76))
                    .overlay(RoundedRectangle(cornerRadius: rad, style: .continuous).stroke(t.accent.opacity(0.65), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()

                // Bottom floating ultra-compact action dock
                if !pureCinemaHiddenHUD {
                    HStack(spacing: 6) {
                        Button {
                            Task { await state.toggleVPN() }
                        } label: {
                            Text(state.vpn.isConnected ? "Ngắt VPN" : "Kết nối")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .foregroundColor(state.vpn.isConnected ? .white : (state.buttonStyle == .neon ? t.accent : t.onAccent))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(state.vpn.isConnected ? Color.red.opacity(0.88)
                                            : (state.buttonStyle == .neon ? t.bg.opacity(0.85) : t.accent))
                                .overlay(RoundedRectangle(cornerRadius: rad, style: .continuous).stroke(t.accent, lineWidth: state.buttonStyle == .neon ? 1.5 : 0))
                                .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                        }

                        Button(state.connectionMode == .game ? "Game" : "MXH") {
                            state.connectionMode = (state.connectionMode == .game) ? .social : .game
                            state.showToast("Đã chuyển sang \(state.connectionMode.title)")
                        }
                        .font(.caption.bold())
                        .lineLimit(1)
                        .foregroundColor(t.accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(t.accent.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))

                        Button(state.adBlock.masterEnabled ? "QC" : "QC Tắt") {
                            state.showAdBlockStudio = true
                        }
                        .font(.caption.bold())
                        .lineLimit(1)
                        .foregroundColor(state.adBlock.masterEnabled ? t.accent : t.textSec)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 10)
                        .background(t.surface.opacity(0.82))
                        .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))

                        Button("Theme") {
                            state.showThemeStudio = true
                        }
                        .font(.caption.bold())
                        .lineLimit(1)
                        .foregroundColor(t.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(t.secondary.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))

                        Button("Mở") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.homeShowcaseCollapsed = false
                            }
                        }
                        .font(.caption.bold())
                        .lineLimit(1)
                        .foregroundColor(t.text)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(t.surface.opacity(0.86))
                        .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                    }
                    .padding(8)
                    .background(t.card.opacity(0.78))
                    .overlay(RoundedRectangle(cornerRadius: rad, style: .continuous).stroke(t.accent.opacity(0.65), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
