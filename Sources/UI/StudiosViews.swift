import SwiftUI
import UIKit

// MARK: - 1. Servers Studio (Import Sub/URI, Safe Port 80/443 Dedupe, Kalman Ping, iOS Client Export)

public struct ServersView: View {
    @EnvironmentObject var state: AppState
    @State private var importText: String = ""
    @State private var isImporting: Bool = false

    public var body: some View {
        let t = state.currentTheme
        let glass = state.glassOpacity.opacity

        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack(alignment: .center, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Máy chủ (\(state.servers.count))")
                            .font(.title3.bold())
                            .foregroundColor(t.text)
                            .lineLimit(1)
                        Text("VLESS · VMess · Trojan · SS · Link Sub")
                            .font(.caption2)
                            .foregroundColor(t.textSec)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 4)
                    Button {
                        state.hapticLight()
                        state.dismissKeyboard()
                        Task { await state.runKalmanAutoBestScan(autoSelectBest: true) }
                    } label: {
                        HStack(spacing: 5) {
                            if state.isScanningServers {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                                    .scaleEffect(0.78)
                            } else {
                                Image(systemName: "waveform.path.ecg")
                                    .font(.caption.bold())
                            }
                            Text(state.isScanningServers ? "Đang đo…" : "Quét Kalman")
                                .font(.caption.bold())
                                .lineLimit(1)
                        }
                        .foregroundColor(t.onAccent)
                        .padding(.horizontal, 12)
                        .frame(minHeight: 34)
                        .background(t.accent)
                        .clipShape(Capsule())
                        .contentShape(Capsule())
                    }
                    .buttonStyle(TactilePressStyle())
                    .disabled(state.isScanningServers)
                }

                // Import card with 1-tap Clipboard Paste
                VStack(alignment: .leading, spacing: 9) {
                    HStack(spacing: 8) {
                        TextField("Dán link Sub (https://...) hoặc vless:// / vmess:// / trojan://", text: $importText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .onSubmit { triggerImport() }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 10)
                            .background(t.surface.opacity(0.92))
                            .foregroundColor(t.text)
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(t.border.opacity(0.65), lineWidth: 0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        Button {
                            state.hapticLight()
                            if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !clip.isEmpty {
                                importText = clip
                                state.showToast("Đã dán từ Clipboard")
                            } else {
                                state.showToast("Clipboard đang trống")
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "doc.on.clipboard")
                                    .font(.caption.bold())
                                Text("Dán")
                                    .font(.caption.bold())
                                    .lineLimit(1)
                            }
                            .foregroundColor(t.accent)
                            .padding(.horizontal, 11)
                            .frame(minHeight: 40)
                            .background(t.accent.opacity(0.16))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(t.accent.opacity(0.55), lineWidth: 0.9))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(TactilePressStyle())
                    }

                    HStack(spacing: 8) {
                        Button {
                            triggerImport()
                        } label: {
                            HStack(spacing: 6) {
                                if isImporting {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                                        .scaleEffect(0.8)
                                }
                                Text(isImporting ? "Đang nhập…" : "Nhập máy chủ")
                                    .font(.caption.bold())
                                    .lineLimit(1)
                            }
                            .foregroundColor(t.onAccent)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 38)
                            .background(t.accent)
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                        }
                        .buttonStyle(TactilePressStyle())
                        .disabled(isImporting)

                        Button {
                            state.hapticLight()
                            state.dismissKeyboard()
                            let n = state.deduplicateServersSafe()
                            state.showToast(n > 0 ? "Đã xoá \(n) máy chủ trùng (giữ cổng 80/443)" : "Không có máy chủ trùng")
                        } label: {
                            Text("Xoá trùng (80/443)")
                                .font(.caption.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .foregroundColor(t.text)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 38)
                                .background(t.surface.opacity(0.92))
                                .overlay(Capsule().stroke(t.border.opacity(0.75), lineWidth: 0.8))
                                .clipShape(Capsule())
                                .contentShape(Capsule())
                        }
                        .buttonStyle(TactilePressStyle())
                    }
                }
                .padding(13)
                .glassCard(theme: t, opacity: glass, radius: 18)

                // Empty State or Server List
                if state.servers.isEmpty {
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(t.accent.opacity(0.16))
                                .frame(width: 52, height: 52)
                            Image(systemName: "server.rack")
                                .font(.title2.bold())
                                .foregroundColor(t.accent)
                        }
                        Text("Chưa có máy chủ nào")
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)
                        Text("Dán link Sub (https://...) hoặc chuỗi VLESS / VMess / Trojan / Shadowsocks để bắt đầu kết nối Xray.")
                            .font(.caption)
                            .foregroundColor(t.textSec)
                            .multilineTextAlignment(.center)
                        Button {
                            state.hapticMedium()
                            if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !clip.isEmpty {
                                importText = clip
                                triggerImport()
                            } else {
                                state.showToast("Hãy sao chép link Sub hoặc URI trước rồi bấm lại")
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "doc.on.clipboard.fill")
                                    .font(.caption.bold())
                                Text("Dán từ Clipboard & Nhập ngay")
                                    .font(.caption.bold())
                            }
                            .foregroundColor(t.onAccent)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 40)
                            .background(t.accent)
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                        }
                        .buttonStyle(TactilePressStyle())
                        .padding(.top, 2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 22)
                    .padding(.horizontal, 16)
                    .glassCard(theme: t, opacity: glass, radius: 18)
                } else {
                    ForEach(state.servers) { node in
                        let sel = node.id == state.selectedServer?.id
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(node.remarks)
                                        .font(.subheadline.bold())
                                        .foregroundColor(sel ? t.accent : t.text)
                                        .lineLimit(1)
                                    Text("\(node.protocolType) · \(node.host):\(node.port) · \(node.subName)")
                                        .font(.caption2)
                                        .foregroundColor(t.textSec)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 4)
                                if node.lastPingMs > 0 {
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("\(node.lastPingMs) ms")
                                            .font(.caption.bold())
                                            .foregroundColor(node.lastPingMs < 90 ? .green : t.warn)
                                            .padding(.horizontal, 7)
                                            .padding(.vertical, 2)
                                            .background((node.lastPingMs < 90 ? Color.green : t.warn).opacity(0.15))
                                            .clipShape(Capsule())
                                        Text("Điểm \(node.gameScore) · J \(node.jitterMs)ms")
                                            .font(.system(size: 9.5))
                                            .foregroundColor(t.textSec)
                                    }
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                state.hapticLight()
                                state.selectedServerID = node.id
                                state.showToast("Đã chọn \(node.remarks)")
                            }

                            HStack(spacing: 8) {
                                Button {
                                    state.hapticLight()
                                    state.selectedServerID = node.id
                                    state.showToast("Đã chọn \(node.remarks)")
                                } label: {
                                    Text(sel ? "✓ Đang chọn" : "Chọn")
                                        .font(.caption2.bold())
                                        .foregroundColor(sel ? t.onAccent : t.text)
                                        .padding(.horizontal, 12)
                                        .frame(minHeight: 32)
                                        .background(sel ? t.accent : t.surface.opacity(0.92))
                                        .clipShape(Capsule())
                                        .contentShape(Capsule())
                                }
                                .buttonStyle(TactilePressStyle())

                                Button {
                                    state.hapticLight()
                                    let msg = state.vpn.exportToExternalIOSClient(node: node)
                                    state.showToast(msg)
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "square.and.arrow.up")
                                            .font(.system(size: 10, weight: .bold))
                                        Text("Xuất Shadowrocket/URI")
                                            .font(.caption2.bold())
                                            .lineLimit(1)
                                    }
                                    .foregroundColor(t.secondary)
                                    .padding(.horizontal, 10)
                                    .frame(minHeight: 32)
                                    .background(t.secondary.opacity(0.16))
                                    .clipShape(Capsule())
                                    .contentShape(Capsule())
                                }
                                .buttonStyle(TactilePressStyle())

                                Spacer()
                                Button {
                                    state.hapticMedium()
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        state.servers.removeAll { $0.id == node.id }
                                    }
                                    state.showToast("Đã xoá \(node.remarks)")
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.caption.bold())
                                        .foregroundColor(t.danger)
                                        .frame(width: 34, height: 34)
                                        .background(t.danger.opacity(0.14))
                                        .clipShape(Circle())
                                        .contentShape(Circle())
                                }
                                .buttonStyle(TactilePressStyle(scale: 0.92))
                            }
                        }
                        .padding(12)
                        .glassCard(
                            theme: t,
                            opacity: glass,
                            radius: 16,
                            borderColor: sel ? t.accent : nil,
                            borderWidth: sel ? 1.6 : 1
                        )
                    }
                }

                Color.clear.frame(height: 6)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
    }

    private func triggerImport() {
        guard !isImporting else { return }
        state.hapticMedium()
        state.dismissKeyboard()
        isImporting = true
        Task {
            let msg = await state.importServersFromInput(importText)
            if msg.contains("Đã nhập") {
                importText = ""
                state.hapticSuccess()
            }
            isImporting = false
            state.showToast(msg)
        }
    }
}

// MARK: - 2. Game Boost & Network Algorithms Studio (Kalman + UCB1 + RFC 6298 + Gilbert-Elliott + DNS Race)

public struct GameBoostView: View {
    @EnvironmentObject var state: AppState
    @State private var testingStability: Bool = false
    @State private var racingDns: Bool = false

    public var body: some View {
        let t = state.currentTheme
        let glass = state.glassOpacity.opacity
        let bestDnsId = state.dnsRaceResults.first(where: { $0.reachable })?.id

        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Game & AI Boost")
                            .font(.title3.bold())
                            .foregroundColor(t.text)
                        Text("Kalman · UCB1 · RFC 6298 · Gilbert-Elliott · DNS Race")
                            .font(.caption2)
                            .foregroundColor(t.textSec)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text("MTU \(state.recommendedMtu)")
                        .font(.caption2.bold())
                        .foregroundColor(t.accent)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(t.accent.opacity(0.16))
                        .overlay(Capsule().stroke(t.accent.opacity(0.55), lineWidth: 0.8))
                        .clipShape(Capsule())
                }

                // Auto Best Kalman + UCB1 Card
                VStack(alignment: .leading, spacing: 9) {
                    Text("Auto Best Server (Kalman Filter + Holt Trend + UCB1)")
                        .font(.subheadline.bold())
                        .foregroundColor(t.text)
                    Text(state.autoBestSummary)
                        .font(.caption)
                        .foregroundColor(t.accent)
                    Button {
                        state.hapticMedium()
                        Task {
                            await state.runKalmanAutoBestScan(autoSelectBest: true)
                            state.hapticSuccess()
                        }
                    } label: {
                        HStack(spacing: 7) {
                            if state.isScanningServers {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                                    .scaleEffect(0.82)
                            } else {
                                Image(systemName: "bolt.fill")
                                    .font(.caption.bold())
                            }
                            Text(state.isScanningServers ? "Đang quét máy chủ…" : "Quét & Chọn Máy Chủ Tốt Nhất Ngay")
                                .font(.caption.bold())
                                .lineLimit(1)
                        }
                        .foregroundColor(t.onAccent)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 40)
                        .background(t.accent)
                        .clipShape(Capsule())
                        .contentShape(Capsule())
                    }
                    .buttonStyle(TactilePressStyle())
                    .disabled(state.isScanningServers)
                }
                .padding(14)
                .glassCard(theme: t, opacity: glass, radius: 18)

                // RFC 6298 + Gilbert-Elliott Burst-Loss Card
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("Ổn định mạng RFC 6298 + Gilbert-Elliott")
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)
                        Spacer()
                        if let rep = state.stabilityReport {
                            Text(rep.grade)
                                .font(.caption2.bold())
                                .foregroundColor(rep.burstLossProb >= 0.15 ? t.warn : .green)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background((rep.burstLossProb >= 0.15 ? t.warn : Color.green).opacity(0.16))
                                .clipShape(Capsule())
                        }
                    }

                    if let rep = state.stabilityReport {
                        HStack(spacing: 6) {
                            metricBadge(title: "SRTT", value: String(format: "%.0fms", rep.srttMs), color: t.accent, t: t)
                            metricBadge(title: "RTTVAR", value: String(format: "%.0fms", rep.rttVarMs), color: t.secondary, t: t)
                            metricBadge(title: "Burst", value: String(format: "%.0f%%", rep.burstLossProb * 100.0), color: rep.burstLossProb >= 0.15 ? t.warn : .green, t: t)
                            metricBadge(title: "MTU", value: "\(rep.recommendedMtu)", color: t.text, t: t)
                        }
                    } else {
                        Text("Đo 6 gói UDP/53 liên tiếp để tính SRTT, RTTVAR, RTO và tự chọn MTU chống phân mảnh.")
                            .font(.caption)
                            .foregroundColor(t.textSec)
                    }

                    Button {
                        guard !testingStability else { return }
                        state.hapticLight()
                        testingStability = true
                        Task {
                            let rep = await GamePingEngine.analyzeLinkStability()
                            state.stabilityReport = rep
                            state.recommendedMtu = rep.recommendedMtu
                            testingStability = false
                            state.hapticSuccess()
                        }
                    } label: {
                        HStack(spacing: 7) {
                            if testingStability {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: t.secondary))
                                    .scaleEffect(0.82)
                            } else {
                                Image(systemName: "waveform.path")
                                    .font(.caption.bold())
                            }
                            Text(testingStability ? "Đang đo 6 gói RFC 6298…" : "Đo RFC 6298 + Burst Loss")
                                .font(.caption.bold())
                                .lineLimit(1)
                        }
                        .foregroundColor(t.secondary)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 40)
                        .background(t.secondary.opacity(0.18))
                        .overlay(Capsule().stroke(t.secondary.opacity(0.45), lineWidth: 0.9))
                        .clipShape(Capsule())
                        .contentShape(Capsule())
                    }
                    .buttonStyle(TactilePressStyle())
                    .disabled(testingStability)
                }
                .padding(14)
                .glassCard(theme: t, opacity: glass, radius: 18)

                // Live 7-Resolver DNS Race
                VStack(alignment: .leading, spacing: 9) {
                    HStack {
                        Text("Đua DNS UDP/53 trực tiếp (7 máy chủ)")
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Spacer(minLength: 4)
                        Button {
                            guard !racingDns else { return }
                            state.hapticLight()
                            racingDns = true
                            Task {
                                state.dnsRaceResults = await GamePingEngine.runDnsRace()
                                racingDns = false
                                state.hapticSuccess()
                            }
                        } label: {
                            HStack(spacing: 5) {
                                if racingDns {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                                        .scaleEffect(0.75)
                                }
                                Text(racingDns ? "Đang đua…" : "Chạy đua")
                                    .font(.caption.bold())
                                    .lineLimit(1)
                            }
                            .foregroundColor(t.onAccent)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 32)
                            .background(t.accent)
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                        }
                        .buttonStyle(TactilePressStyle())
                        .disabled(racingDns)
                    }

                    if state.dnsRaceResults.isEmpty {
                        Text("Nhấn Chạy đua để đo thực tế độ trễ & jitter của Cloudflare, Google, Quad9, AdGuard, VNPT…")
                            .font(.caption)
                            .foregroundColor(t.textSec)
                    } else {
                        ForEach(state.dnsRaceResults) { r in
                            let isBest = (r.id == bestDnsId)
                            HStack(spacing: 6) {
                                Text(r.label)
                                    .font(.caption.bold())
                                    .foregroundColor(isBest ? .green : t.text)
                                    .lineLimit(1)
                                if isBest {
                                    Text("Nhanh nhất")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.green)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.green.opacity(0.16))
                                        .clipShape(Capsule())
                                }
                                Spacer(minLength: 4)
                                Text(r.reachable ? "\(r.medianMs) ms (J \(r.jitterMs)ms)" : "Timeout")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(r.reachable ? (isBest ? .green : t.text) : t.danger)
                            }
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(isBest ? Color.green.opacity(0.10) : t.surface.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                }
                .padding(14)
                .glassCard(theme: t, opacity: glass, radius: 18)

                Color.clear.frame(height: 6)
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
    }

    private func metricBadge(title: String, value: String, color: Color, t: GitHubTheme) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundColor(t.textSec)
            Text(value)
                .font(.caption.bold())
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .background(t.surface.opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: - 3. AdBlock Pro Studio (Bloom 65K-bit O(1) + Prefix Trie + Markov DGA + AbpVN/OISD)

public struct AdBlockView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss
    public var isModalSheet: Bool = false
    @State private var probeHost: String = "ads.tiktok.com"
    @State private var probeResult: AdBlockEngine.EvalResult?
    @State private var syncing: Bool = false

    private let quickProbeHosts: [String] = [
        "ads.tiktok.com",
        "admicro.vn",
        "x8k9q2m4.adserv.demo.io",
        "vietcombank.com.vn",
    ]

    public init(isModalSheet: Bool = false) {
        self.isModalSheet = isModalSheet
    }

    public var body: some View {
        let t = state.currentTheme
        let glass = state.glassOpacity.opacity
        let eng = state.adBlock

        VStack(spacing: 0) {
            if isModalSheet {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Chặn Quảng Cáo Pro")
                            .font(.title3.bold())
                            .foregroundColor(t.text)
                        Text("Bloom 65K-bit + Prefix Trie + Markov DGA")
                            .font(.caption2)
                            .foregroundColor(t.textSec)
                    }
                    Spacer()
                    Button {
                        state.hapticLight()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.footnote.bold())
                            .foregroundColor(t.textSec)
                            .frame(width: 36, height: 36)
                            .background(t.surface)
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(TactilePressStyle(scale: 0.92))
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 6)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    if !isModalSheet {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Chặn Quảng Cáo Pro")
                                    .font(.title3.bold())
                                    .foregroundColor(t.text)
                                Text("Bloom 65K-bit · Prefix Trie · Markov DGA")
                                    .font(.caption2)
                                    .foregroundColor(t.textSec)
                            }
                            Spacer()
                            Text("\(eng.totalBlocked) đã chặn")
                                .font(.caption2.bold())
                                .foregroundColor(eng.masterEnabled ? t.accent : t.textSec)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 5)
                                .background(t.accent.opacity(0.16))
                                .overlay(Capsule().stroke(t.accent.opacity(0.55), lineWidth: 0.8))
                                .clipShape(Capsule())
                        }
                    }

                    // Master Shield + Auto-Weekly Sync Card
                    VStack(alignment: .leading, spacing: 9) {
                        Toggle("Lá chắn Chặn Quảng Cáo Pro", isOn: Binding(
                            get: { eng.masterEnabled },
                            set: { state.hapticLight(); eng.masterEnabled = $0; eng.rebuildIndex() }
                        ))
                        .tint(t.accent)
                        .font(.subheadline.bold())
                        .foregroundColor(t.text)

                        Text("Bloom 65K-bit O(1) + Reversed-Label Trie + Markov DGA + Xray Ruleset · \(eng.compiledCount) mẫu")
                            .font(.caption2)
                            .foregroundColor(t.accent)
                        Text(eng.communitySummary)
                            .font(.caption2)
                            .foregroundColor(t.textSec)

                        Toggle("Tự động cập nhật bộ lọc mỗi 7 ngày", isOn: Binding(
                            get: { eng.autoUpdateWeekly },
                            set: { state.hapticLight(); eng.autoUpdateWeekly = $0 }
                        ))
                        .tint(t.accent)
                        .font(.caption.bold())
                        .foregroundColor(t.text)

                        Button {
                            guard !syncing else { return }
                            state.hapticMedium()
                            syncing = true
                            Task {
                                let msg = await eng.syncGitHubFilters()
                                syncing = false
                                if msg.contains("Đã đồng bộ") { state.hapticSuccess() }
                                state.showToast(msg)
                            }
                        } label: {
                            HStack(spacing: 7) {
                                if syncing {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                                        .scaleEffect(0.82)
                                } else {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.caption.bold())
                                }
                                Text(syncing ? "Đang đồng bộ AbpVN + OISD…" : "Cập nhật bộ lọc GitHub (AbpVN + OISD)")
                                    .font(.caption.bold())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                            }
                            .foregroundColor(t.onAccent)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 40)
                            .background(t.accent)
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                        }
                        .buttonStyle(TactilePressStyle())
                        .disabled(syncing)
                    }
                    .padding(14)
                    .glassCard(theme: t, opacity: glass, radius: 18)

                    // 6 independent layers
                    VStack(spacing: 9) {
                        layerSwitch("1. Quảng cáo App & Game SDK", binding: Binding(get: { eng.shieldAppSdk }, set: { state.hapticLight(); eng.shieldAppSdk = $0; eng.rebuildIndex() }), t: t)
                        layerSwitch("2. Video & Mạng Xã Hội Ads", binding: Binding(get: { eng.shieldSocialVideo }, set: { state.hapticLight(); eng.shieldSocialVideo = $0; eng.rebuildIndex() }), t: t)
                        layerSwitch("3. Mạng Quảng Cáo Việt Nam", binding: Binding(get: { eng.shieldVietnamAds }, set: { state.hapticLight(); eng.shieldVietnamAds = $0; eng.rebuildIndex() }), t: t)
                        layerSwitch("4. Tracker & Telemetry SDK", binding: Binding(get: { eng.shieldTrackers }, set: { state.hapticLight(); eng.shieldTrackers = $0; eng.rebuildIndex() }), t: t)
                        layerSwitch("5. AI Shannon Entropy + Markov DGA", binding: Binding(get: { eng.shieldHeuristic }, set: { state.hapticLight(); eng.shieldHeuristic = $0; eng.rebuildIndex() }), t: t)
                        layerSwitch("6. Chặn UDP/443 QUIC Ads + AdGuard DNS", binding: Binding(get: { eng.shieldDnsQuic }, set: { state.hapticLight(); eng.shieldDnsQuic = $0; eng.rebuildIndex() }), t: t)
                    }
                    .padding(14)
                    .glassCard(theme: t, opacity: glass, radius: 18)

                    // Real-time Host Inspector with 1-tap sample chips
                    VStack(alignment: .leading, spacing: 9) {
                        Text("Kiểm tra tên miền tức thì (Bloom + Trie + AI)")
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)

                        HStack(spacing: 8) {
                            TextField("vd: ads.tiktok.com", text: $probeHost)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.search)
                                .onSubmit { runProbe(eng: eng) }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 9)
                                .background(t.surface.opacity(0.92))
                                .foregroundColor(t.text)
                                .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(t.border.opacity(0.65), lineWidth: 0.8))
                                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                            Button {
                                runProbe(eng: eng)
                            } label: {
                                Text("Kiểm tra")
                                    .font(.caption.bold())
                                    .foregroundColor(t.onAccent)
                                    .padding(.horizontal, 13)
                                    .frame(minHeight: 38)
                                    .background(t.accent)
                                    .clipShape(Capsule())
                                    .contentShape(Capsule())
                            }
                            .buttonStyle(TactilePressStyle())
                        }

                        // 1-tap quick test chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(quickProbeHosts, id: \.self) { sample in
                                    Button {
                                        probeHost = sample
                                        runProbe(eng: eng)
                                    } label: {
                                        Text(sample)
                                            .font(.system(size: 10.5, weight: .semibold))
                                            .lineLimit(1)
                                            .foregroundColor(probeHost == sample ? t.accent : t.textSec)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(probeHost == sample ? t.accent.opacity(0.16) : t.surface.opacity(0.75))
                                            .overlay(Capsule().stroke(probeHost == sample ? t.accent.opacity(0.65) : t.border.opacity(0.6), lineWidth: 0.8))
                                            .clipShape(Capsule())
                                            .contentShape(Capsule())
                                    }
                                    .buttonStyle(TactilePressStyle(scale: 0.95))
                                }
                            }
                        }

                        if let r = probeResult {
                            HStack(spacing: 8) {
                                Image(systemName: r.blocked ? "xmark.shield.fill" : "checkmark.shield.fill")
                                    .font(.subheadline)
                                    .foregroundColor(r.blocked ? t.danger : .green)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text("\(r.blocked ? "ĐÃ CHẶN" : "CHO PHÉP") · \(r.category)")
                                        .font(.caption.bold())
                                        .foregroundColor(r.blocked ? t.danger : .green)
                                    Text("\(r.layer) · \(r.micros) µs")
                                        .font(.caption2)
                                        .foregroundColor(t.textSec)
                                }
                                Spacer()
                            }
                            .padding(9)
                            .background((r.blocked ? t.danger : Color.green).opacity(0.12))
                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke((r.blocked ? t.danger : Color.green).opacity(0.45), lineWidth: 0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                        }
                    }
                    .padding(14)
                    .glassCard(theme: t, opacity: glass, radius: 18)

                    Color.clear.frame(height: 6)
                }
                .padding(.horizontal, 16)
                .padding(.top, isModalSheet ? 6 : 10)
                .padding(.bottom, 12)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isModalSheet ? t.bg.ignoresSafeArea() : Color.clear.ignoresSafeArea())
    }

    private func runProbe(eng: AdBlockEngine) {
        state.hapticLight()
        state.dismissKeyboard()
        withAnimation(.easeInOut(duration: 0.18)) {
            probeResult = eng.evaluateHost(probeHost)
        }
    }

    private func layerSwitch(_ title: String, binding: Binding<Bool>, t: GitHubTheme) -> some View {
        Toggle(title, isOn: binding)
            .tint(t.accent)
            .font(.caption.bold())
            .foregroundColor(t.text)
    }
}
