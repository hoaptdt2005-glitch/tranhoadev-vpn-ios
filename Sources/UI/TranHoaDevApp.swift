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
            // Layer 0: Full-bleed hardware 4K / 3D / Animated GIF / 60fps Video backdrop
            LiveBackdropLayerView()
                .ignoresSafeArea()

            // Layer 1: Normal 4-Tab Interface vs Home Collapse Showcase Mode (>82% open backdrop!)
            if state.homeShowcaseCollapsed && selectedTab == 0 {
                HomeShowcaseOverlayView(pureCinemaHiddenHUD: $pureCinemaHiddenHUD)
                    .transition(.opacity)
            } else {
                TabView(selection: $selectedTab) {
                    HomeView()
                        .tabItem { Label("Trang chủ", systemImage: "house.fill") }
                        .tag(0)
                    ServersView()
                        .tabItem { Label("Máy chủ", systemImage: "server.rack") }
                        .tag(1)
                    GameBoostView()
                        .tabItem { Label("Game & AI", systemImage: "bolt.shield.fill") }
                        .tag(2)
                    AdBlockView()
                        .tabItem { Label("Chặn QC", systemImage: "shield.lefthalf.filled") }
                        .tag(3)
                }
                .accentColor(t.accent)
            }

            // Toast banner
            if let toast = state.toastBanner {
                VStack {
                    Spacer()
                    Text(toast)
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(t.text)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(t.card.opacity(0.92))
                        .overlay(Capsule().stroke(t.accent.opacity(0.75), lineWidth: 1))
                        .clipShape(Capsule())
                        .padding(.bottom, 92)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $state.showThemeStudio) {
            ThemeStudioView().environmentObject(state)
        }
        .sheet(isPresented: $state.showAdBlockStudio) {
            AdBlockView().environmentObject(state)
        }
    }
}

// MARK: - Hardware 4K / GIF / 60fps Video Backdrop Layer

struct LiveBackdropLayerView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        let t = state.currentTheme
        let clear = state.homeShowcaseCollapsed
        ZStack {
            t.bg
            if state.backdropMode == .image4K, let img = state.loadedBackdropImage {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(contentMode: state.videoFitMode == .original ? .fit : .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            } else if state.backdropMode == .animatedGIF, let gifURL = state.loadedGifFileURL {
                AnimatedGIFBackdropView(fileURL: gifURL, fitMode: state.videoFitMode)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if state.backdropMode == .videoHD, let vidURL = state.loadedVideoFileURL {
                VideoBackdropView(
                    fileURL: vidURL,
                    fitMode: clear ? .fill : state.videoFitMode,
                    speedRate: state.videoSpeedMode.rate,
                    muted: state.videoMuted,
                    showcaseClear: clear
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Adaptive scrim (lifted to pure cinema clarity in Showcase Mode!)
            if state.backdropMode != .gradient {
                t.bg.opacity(clear ? 0.04 : state.scrimLevel.opacity)
            }
        }
    }
}

// MARK: - Home Collapse Showcase Mode (>82% Unobstructed 4K / 3D / GIF / Video View)

struct HomeShowcaseOverlayView: View {
    @EnvironmentObject var state: AppState
    @Binding var pureCinemaHiddenHUD: Bool

    var body: some View {
        let t = state.currentTheme
        let rad = state.buttonShape.radius

        ZStack {
            // Transparent center canvas: tap anywhere to toggle 100% Pure Cinema view!
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        pureCinemaHiddenHUD.toggle()
                    }
                }

            VStack {
                // Top floating frosted status capsule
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
                        Spacer()
                        Button("Mở rộng") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.homeShowcaseCollapsed = false
                            }
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.text)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(t.surface.opacity(0.85))
                        .clipShape(RoundedRectangle(cornerRadius: rad))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(t.card.opacity(0.72))
                    .overlay(RoundedRectangle(cornerRadius: rad).stroke(t.accent.opacity(0.65), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: rad))
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()

                // Bottom floating ultra-compact action dock
                if !pureCinemaHiddenHUD {
                    HStack(spacing: 7) {
                        Button {
                            Task { await state.toggleVPN() }
                        } label: {
                            Text(state.vpn.isConnected ? "Ngắt VPN" : "Kết nối")
                                .font(.caption.bold())
                                .foregroundColor(state.vpn.isConnected ? .white : (state.buttonStyle == .neon ? t.accent : t.onAccent))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(state.vpn.isConnected ? Color.red.opacity(0.88)
                                            : (state.buttonStyle == .neon ? t.bg.opacity(0.85) : t.accent))
                                .overlay(RoundedRectangle(cornerRadius: rad).stroke(t.accent, lineWidth: state.buttonStyle == .neon ? 1.5 : 0))
                                .clipShape(RoundedRectangle(cornerRadius: rad))
                        }

                        Button(state.connectionMode == .game ? "Game" : "MXH") {
                            state.connectionMode = (state.connectionMode == .game) ? .social : .game
                            state.showToast("Đã chuyển sang \(state.connectionMode.title)")
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.accent)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 10)
                        .background(t.accent.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: rad))

                        Button(state.adBlock.masterEnabled ? "QC" : "QC Tắt") {
                            state.showAdBlockStudio = true
                        }
                        .font(.caption.bold())
                        .foregroundColor(state.adBlock.masterEnabled ? t.accent : t.textSec)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 10)
                        .background(t.surface.opacity(0.78))
                        .clipShape(RoundedRectangle(cornerRadius: rad))

                        Button("Theme") {
                            state.showThemeStudio = true
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.secondary)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 10)
                        .background(t.secondary.opacity(0.18))
                        .clipShape(RoundedRectangle(cornerRadius: rad))

                        Button("Mở") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.homeShowcaseCollapsed = false
                            }
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.text)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 10)
                        .background(t.surface.opacity(0.82))
                        .clipShape(RoundedRectangle(cornerRadius: rad))
                    }
                    .padding(8)
                    .background(t.card.opacity(0.74))
                    .overlay(RoundedRectangle(cornerRadius: rad).stroke(t.accent.opacity(0.65), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: rad))
                    .padding(.horizontal, 14)
                    .padding(.bottom, 12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}
