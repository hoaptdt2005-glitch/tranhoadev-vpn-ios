import SwiftUI

public struct HomeView: View {
    @EnvironmentObject var state: AppState

    public var body: some View {
        let t = state.currentTheme
        let glass = state.glassOpacity.opacity
        let rad = min(state.buttonShape.radius, 22)
        let isConnecting = (state.vpn.status == .connecting || state.vpn.status == .reasserting)

        VStack(spacing: 12) {
            // 1. Top Brand Header
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [t.accent.opacity(0.32), t.secondary.opacity(0.18)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(t.accent.opacity(0.55), lineWidth: 1)
                        )
                    Image(systemName: "bolt.shield.fill")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(t.accent)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("TRANHOADEV")
                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                        .foregroundColor(t.text)
                        .lineLimit(1)
                    Text("Bảo vệ kết nối · Xray iOS 1.15.24")
                        .font(.caption2)
                        .foregroundColor(t.textSec)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)

                // Live Mode Status Pill + Quick Theme Circle
                Button {
                    state.hapticLight()
                    state.showThemeStudio = true
                } label: {
                    Image(systemName: "paintpalette.fill")
                        .font(.subheadline.bold())
                        .foregroundColor(t.secondary)
                        .frame(width: 40, height: 40)
                        .glassCard(theme: t, opacity: glass, radius: 20, borderColor: t.secondary.opacity(0.45))
                }
                .buttonStyle(TactilePressStyle())
            }
            .padding(.top, 8)

            // 2. Main Frosted Connection Status & Interactive Server Card
            VStack(alignment: .leading, spacing: 11) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill((state.vpn.isConnected ? Color.green : t.accent).opacity(0.16))
                            .frame(width: 44, height: 44)
                        Image(systemName: state.vpn.isConnected ? "checkmark.shield.fill" : "shield.lefthalf.filled")
                            .font(.system(size: 21, weight: .semibold))
                            .foregroundColor(state.vpn.isConnected ? .green : t.accent)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(state.vpn.statusMessage)
                                .font(.headline.bold())
                                .foregroundColor(t.text)
                            if state.vpn.isConnected {
                                Text(state.connectionMode.title)
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.green)
                                    .padding(.horizontal, 7)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.16))
                                    .clipShape(Capsule())
                            }
                        }
                        Text(state.vpn.isConnected
                             ? "Lõi Xray CGoInvoke đang mã hoá toàn bộ lưu lượng"
                             : "Chạm Kết nối để bật đường hầm Xray bảo mật")
                            .font(.caption)
                            .foregroundColor(t.textSec)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    Spacer(minLength: 2)
                }

                // Tappable Active Server Row -> jumps straight to Servers tab!
                Button {
                    state.hapticLight()
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                        state.selectedTab = 1
                    }
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "globe.asia.australia.fill")
                            .font(.body)
                            .foregroundColor(t.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Máy chủ hiện tại · \(state.selectedServer?.protocolType ?? "Chưa chọn")")
                                .font(.caption2)
                                .foregroundColor(t.textSec)
                            Text(state.selectedServer?.remarks ?? "Chạm để thêm hoặc dán link Sub")
                                .font(.subheadline.bold())
                                .foregroundColor(t.text)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        if let p = state.selectedServer?.lastPingMs, p > 0 {
                            Text("\(p) ms")
                                .font(.caption.bold())
                                .foregroundColor(p < 90 ? .green : t.warn)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background((p < 90 ? Color.green : t.warn).opacity(0.15))
                                .clipShape(Capsule())
                        }
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundColor(t.textSec)
                    }
                    .padding(11)
                    .background(t.surface.opacity(min(0.92, glass + 0.08)))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(t.border.opacity(0.65), lineWidth: 0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressStyle(scale: 0.98))
            }
            .padding(14)
            .glassCard(theme: t, opacity: glass, radius: 22, borderColor: state.vpn.isConnected ? Color.green.opacity(0.55) : nil)

            // Open Hero Viewport showing 4K / 3D / Animated GIF / 60fps Video Backdrop!
            Spacer(minLength: 16)

            // 3. Mode & Quick Keys Dock (matches Android TranHoaDevHomeModeBar!)
            VStack(spacing: 10) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(t.accent)
                        .frame(width: 7, height: 7)
                    Text("Chế độ")
                        .font(.caption.bold())
                        .foregroundColor(t.textSec)
                        .lineLimit(1)
                    Spacer(minLength: 4)

                    quickChip("Thu gọn", color: t.text, bg: t.surface.opacity(0.86), stroke: t.accent.opacity(0.55)) {
                        state.hapticLight()
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                            state.homeShowcaseCollapsed = true
                        }
                    }
                    quickChip(state.adBlock.masterEnabled ? "Chặn QC" : "QC Tắt",
                              color: state.adBlock.masterEnabled ? t.accent : t.textSec,
                              bg: t.accent.opacity(0.16), stroke: t.accent.opacity(0.65)) {
                        state.hapticLight()
                        state.showAdBlockStudio = true
                    }
                    quickChip("Theme", color: t.secondary, bg: t.secondary.opacity(0.16), stroke: t.secondary.opacity(0.65)) {
                        state.hapticLight()
                        state.showThemeStudio = true
                    }
                }

                // Segmented Chơi Game / Mạng Xã Hội track
                HStack(spacing: 6) {
                    modeSegment(.game, accent: t.accent, onAccent: t.onAccent, rad: rad, t: t)
                    modeSegment(.social, accent: t.secondary, onAccent: Color(hex: ContrastMath.onColorHex(for: t.secondaryHex)), rad: rad, t: t)
                }
                .padding(4)
                .background(t.bg.opacity(0.62))
                .overlay(RoundedRectangle(cornerRadius: min(rad + 4, 24), style: .continuous).stroke(t.border.opacity(0.55), lineWidth: 0.8))
                .clipShape(RoundedRectangle(cornerRadius: min(rad + 4, 24), style: .continuous))
            }
            .padding(12)
            .glassCard(
                theme: t,
                opacity: glass,
                radius: 22,
                borderColor: state.buttonStyle == .neon ? t.accent.opacity(0.72) : nil,
                borderWidth: state.buttonStyle == .neon ? 1.2 : 1
            )

            // 4. Primary Connect / Disconnect Pill Button (54pt Apple HIG hero button)
            Button {
                state.hapticMedium()
                Task { await state.toggleVPN() }
            } label: {
                HStack(spacing: 9) {
                    if isConnecting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: state.vpn.isConnected ? .white : t.onAccent))
                    } else {
                        Image(systemName: "power")
                            .font(.headline.bold())
                    }
                    Text(isConnecting ? "Đang kết nối…" : (state.vpn.isConnected ? "Ngắt kết nối" : "Kết nối"))
                        .font(.headline.bold())
                }
                .foregroundColor(state.vpn.isConnected ? .white : t.onAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    LinearGradient(
                        colors: state.vpn.isConnected
                            ? [Color.red, Color.red.opacity(0.82)]
                            : [t.accent, t.accent.opacity(0.84)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: (state.vpn.isConnected ? Color.red : t.accent).opacity(0.38), radius: 12, y: 4)
            }
            .buttonStyle(TactilePressStyle(scale: 0.97))
            .padding(.bottom, 6)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
    }

    private func quickChip(_ title: String, color: Color, bg: Color, stroke: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .foregroundColor(color)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(bg)
                .overlay(Capsule().stroke(stroke, lineWidth: state.buttonStyle == .neon ? 1.2 : 0.8))
                .clipShape(Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(TactilePressStyle(scale: 0.95))
    }

    private func modeSegment(_ mode: ConnectionMode, accent: Color, onAccent: Color, rad: CGFloat, t: GitHubTheme) -> some View {
        let active = (state.connectionMode == mode)
        return Button {
            state.hapticLight()
            withAnimation(.spring(response: 0.22, dampingFraction: 0.80)) {
                state.connectionMode = mode
            }
            state.showToast("\(mode.title) · \(mode.subtitle)")
        } label: {
            VStack(spacing: 2) {
                Text(mode.title)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                if !state.compactModeButtons {
                    Text(mode.subtitle)
                        .font(.caption2)
                        .lineLimit(1)
                        .minimumScaleFactor(0.80)
                        .opacity(0.86)
                }
            }
            .foregroundColor(active ? (state.buttonStyle == .neon || state.buttonStyle == .soft ? accent : onAccent) : t.text)
            .frame(maxWidth: .infinity)
            .frame(minHeight: state.compactModeButtons ? 40 : 46)
            .background(active ? activeBg(accent: accent, t: t) : Color.clear)
            .overlay(RoundedRectangle(cornerRadius: rad, style: .continuous).stroke(active && state.buttonStyle == .neon ? accent : .clear, lineWidth: 1.5))
            .clipShape(RoundedRectangle(cornerRadius: rad, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressStyle(scale: 0.97))
    }

    private func activeBg(accent: Color, t: GitHubTheme) -> Color {
        switch state.buttonStyle {
        case .solid: return accent
        case .glass: return accent.opacity(0.32)
        case .neon: return t.bg.opacity(0.88)
        case .soft: return accent.opacity(0.20)
        }
    }
}
