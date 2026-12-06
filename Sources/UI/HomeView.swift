import SwiftUI

public struct HomeView: View {
    @EnvironmentObject var state: AppState

    public var body: some View {
        let t = state.currentTheme
        let glass = state.glassOpacity.opacity
        let rad = state.buttonShape.radius

        VStack(spacing: 11) {
            // Top Brand Header
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(t.accent.opacity(0.22))
                        .frame(width: 38, height: 38)
                    Image(systemName: "bolt.shield.fill")
                        .font(.title3.bold())
                        .foregroundColor(t.accent)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text("TRANHOADEV")
                        .font(.headline.bold())
                        .foregroundColor(t.text)
                        .lineLimit(1)
                    Text("Bảo vệ kết nối · © TranHoaDev iOS")
                        .font(.caption2)
                        .foregroundColor(t.textSec)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                Button {
                    state.showThemeStudio = true
                } label: {
                    Image(systemName: "paintpalette.fill")
                        .font(.subheadline)
                        .foregroundColor(t.secondary)
                        .frame(width: 36, height: 36)
                        .background(t.card.opacity(glass))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(t.border, lineWidth: 1))
                }
            }
            .padding(.top, 6)

            // Main Connection Status Card
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: state.vpn.isConnected ? "checkmark.shield.fill" : "shield.slash")
                        .font(.title2)
                        .foregroundColor(state.vpn.isConnected ? .green : t.textSec)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(state.vpn.statusMessage)
                            .font(.title3.bold())
                            .foregroundColor(t.text)
                        Text(state.vpn.isConnected ? "Đường hầm Xray đang mã hoá lưu lượng" : "Lưu lượng đang đi trực tiếp, chưa qua máy chủ")
                            .font(.caption)
                            .foregroundColor(t.textSec)
                    }
                    Spacer()
                }

                // Active Server Selector Card
                HStack {
                    Image(systemName: "globe.asia.australia.fill")
                        .foregroundColor(t.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Máy chủ hiện tại · \(state.selectedServer?.protocolType ?? "VLESS")")
                            .font(.caption2)
                            .foregroundColor(t.textSec)
                        Text(state.selectedServer?.remarks ?? "Chưa thêm máy chủ (vào tab Máy chủ)")
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)
                            .lineLimit(1)
                    }
                    Spacer()
                    if let p = state.selectedServer?.lastPingMs, p > 0 {
                        Text("\(p) ms")
                            .font(.caption.bold())
                            .foregroundColor(p < 90 ? .green : t.warn)
                    }
                }
                .padding(11)
                .background(t.surface.opacity(glass))
                .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .padding(14)
            .background(t.card.opacity(glass))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(t.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 20))

            Spacer() // Open hero viewport for 4K/3D/GIF/Video backdrop!

            // Mode & Quick Keys Dock (matches Android TranHoaDevHomeModeBar!)
            VStack(spacing: 9) {
                HStack(spacing: 5) {
                    Circle().fill(t.accent).frame(width: 7, height: 7)
                    Text("Chế độ")
                        .font(.caption.bold())
                        .foregroundColor(t.textSec)
                    Spacer()

                    quickChip("Thu gọn", color: t.text, bg: t.surface.opacity(0.8), stroke: t.accent.opacity(0.6)) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state.homeShowcaseCollapsed = true
                        }
                    }
                    quickChip(state.adBlock.masterEnabled ? "Chặn QC" : "QC Tắt",
                              color: state.adBlock.masterEnabled ? t.accent : t.textSec,
                              bg: t.accent.opacity(0.16), stroke: t.accent.opacity(0.7)) {
                        state.showAdBlockStudio = true
                    }
                    quickChip("Theme", color: t.secondary, bg: t.secondary.opacity(0.16), stroke: t.secondary.opacity(0.7)) {
                        state.showThemeStudio = true
                    }
                }

                // Segmented Chơi Game / Mạng Xã Hội track
                HStack(spacing: 6) {
                    modeSegment(.game, accent: t.accent, onAccent: t.onAccent, rad: rad, t: t)
                    modeSegment(.social, accent: t.secondary, onAccent: Color(hex: ContrastMath.onColorHex(for: t.secondaryHex)), rad: rad, t: t)
                }
                .padding(4)
                .background(t.bg.opacity(0.68))
                .clipShape(RoundedRectangle(cornerRadius: min(rad + 4, 24)))
            }
            .padding(12)
            .background(t.card.opacity(glass))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(state.buttonStyle == .neon ? t.accent.opacity(0.7) : t.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 22))

            // Primary Connect / Disconnect Button
            Button {
                Task { await state.toggleVPN() }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "power")
                        .font(.headline.bold())
                    Text(state.vpn.isConnected ? "Ngắt kết nối" : "Kết nối")
                        .font(.headline.bold())
                }
                .foregroundColor(state.vpn.isConnected ? .white : t.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(state.vpn.isConnected ? Color.red.opacity(0.9) : t.accent)
                .clipShape(Capsule())
            }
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
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(bg)
                .overlay(Capsule().stroke(stroke, lineWidth: state.buttonStyle == .neon ? 1.2 : 0.8))
                .clipShape(Capsule())
        }
    }

    private func modeSegment(_ mode: ConnectionMode, accent: Color, onAccent: Color, rad: CGFloat, t: GitHubTheme) -> some View {
        let active = (state.connectionMode == mode)
        return Button {
            state.connectionMode = mode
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
                        .opacity(0.85)
                }
            }
            .foregroundColor(active ? (state.buttonStyle == .neon || state.buttonStyle == .soft ? accent : onAccent) : t.text)
            .frame(maxWidth: .infinity)
            .padding(.vertical, state.compactModeButtons ? 10 : 8)
            .background(active ? activeBg(accent: accent, t: t) : Color.clear)
            .overlay(RoundedRectangle(cornerRadius: rad).stroke(active && state.buttonStyle == .neon ? accent : .clear, lineWidth: 1.6))
            .clipShape(RoundedRectangle(cornerRadius: rad))
        }
    }

    private func activeBg(accent: Color, t: GitHubTheme) -> Color {
        switch state.buttonStyle {
        case .solid: return accent
        case .glass: return accent.opacity(0.32)
        case .neon: return t.bg.opacity(0.86)
        case .soft: return accent.opacity(0.20)
        }
    }
}
