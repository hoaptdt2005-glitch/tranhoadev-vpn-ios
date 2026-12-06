import SwiftUI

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
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Máy chủ (\(state.servers.count))")
                            .font(.title3.bold())
                            .foregroundColor(t.text)
                        Text("VLESS · VMess · Trojan · SS · Ngoài link Sub")
                            .font(.caption2)
                            .foregroundColor(t.textSec)
                    }
                    Spacer()
                    Button(state.isScanningServers ? "Đang đo…" : "Quét Kalman") {
                        Task { await state.runKalmanAutoBestScan(autoSelectBest: true) }
                    }
                    .font(.caption.bold())
                    .foregroundColor(t.onAccent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(t.accent)
                    .clipShape(Capsule())
                }

                // Import card
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Dán link Sub (https://...) hoặc vless:// / vmess:// / trojan://", text: $importText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(10)
                        .background(t.surface.opacity(0.9))
                        .foregroundColor(t.text)
                        .clipShape(RoundedRectangle(cornerRadius: 11))

                    HStack(spacing: 8) {
                        Button(isImporting ? "Đang nhập…" : "Nhập máy chủ") {
                            guard !isImporting else { return }
                            isImporting = true
                            Task {
                                let msg = await state.importServersFromInput(importText)
                                importText = ""
                                isImporting = false
                                state.showToast(msg)
                            }
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(t.accent)
                        .clipShape(Capsule())

                        Button("Xoá trùng (giữ 80/443)") {
                            let n = state.deduplicateServersSafe()
                            state.showToast(n > 0 ? "Đã xoá \(n) máy chủ trùng (bảo vệ cổng 80/443)" : "Không có máy chủ trùng")
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.text)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(t.surface)
                        .clipShape(Capsule())
                    }
                }
                .padding(12)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Server list
                ForEach(state.servers) { node in
                    let sel = node.id == state.selectedServer?.id
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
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
                            Spacer()
                            if node.lastPingMs > 0 {
                                VStack(alignment: .trailing, spacing: 1) {
                                    Text("\(node.lastPingMs) ms")
                                        .font(.caption.bold())
                                        .foregroundColor(node.lastPingMs < 90 ? .green : t.warn)
                                    Text("Điểm \(node.gameScore) · J \(node.jitterMs)ms")
                                        .font(.system(size: 9.5))
                                        .foregroundColor(t.textSec)
                                }
                            }
                        }
                        HStack(spacing: 8) {
                            Button(sel ? "✓ Đang chọn" : "Chọn") {
                                state.selectedServerID = node.id
                                state.showToast("Đã chọn \(node.remarks)")
                            }
                            .font(.caption2.bold())
                            .foregroundColor(sel ? t.onAccent : t.text)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(sel ? t.accent : t.surface)
                            .clipShape(Capsule())

                            Button("Xuất Shadowrocket/URI") {
                                let msg = state.vpn.exportToExternalIOSClient(node: node)
                                state.showToast(msg)
                            }
                            .font(.caption2.bold())
                            .foregroundColor(t.secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(t.secondary.opacity(0.16))
                            .clipShape(Capsule())

                            Spacer()
                            Button {
                                state.servers.removeAll { $0.id == node.id }
                            } label: {
                                Image(systemName: "trash")
                                    .font(.caption)
                                    .foregroundColor(t.danger)
                            }
                        }
                    }
                    .padding(11)
                    .background(t.card.opacity(glass))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(sel ? t.accent : t.border, lineWidth: sel ? 1.5 : 1))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(16)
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

        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                // Auto Best Kalman + UCB1 Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("Auto Best Server (Kalman Filter + Holt Trend + UCB1)")
                        .font(.subheadline.bold())
                        .foregroundColor(t.text)
                    Text(state.autoBestSummary)
                        .font(.caption)
                        .foregroundColor(t.accent)
                    Button(state.isScanningServers ? "Đang quét…" : "Quét & Chọn Máy Chủ Tốt Nhất Ngay") {
                        Task { await state.runKalmanAutoBestScan(autoSelectBest: true) }
                    }
                    .font(.caption.bold())
                    .foregroundColor(t.onAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(t.accent)
                    .clipShape(Capsule())
                }
                .padding(13)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // RFC 6298 + Gilbert-Elliott Burst-Loss Card
                VStack(alignment: .leading, spacing: 8) {
                    Text("Phân tích ổn định RFC 6298 + Gilbert-Elliott Burst")
                        .font(.subheadline.bold())
                        .foregroundColor(t.text)
                    if let rep = state.stabilityReport {
                        Text(String(format: "%@ · SRTT %.1fms · RTTVAR %.1fms · RTO %.0fms · Burst %.0f%% · MTU %d",
                                    rep.grade, rep.srttMs, rep.rttVarMs, rep.rtoMs, rep.burstLossProb * 100.0, rep.recommendedMtu))
                            .font(.caption.bold())
                            .foregroundColor(rep.burstLossProb >= 0.15 ? t.warn : .green)
                    } else {
                        Text("Đo 6 gói UDP/53 liên tiếp để tính SRTT, RTTVAR, RTO và tự chọn MTU chống phân mảnh.")
                            .font(.caption)
                            .foregroundColor(t.textSec)
                    }
                    Button(testingStability ? "Đang đo 6 gói RFC 6298…" : "Đo RFC 6298 + Burst Loss") {
                        testingStability = true
                        Task {
                            let rep = await GamePingEngine.analyzeLinkStability()
                            state.stabilityReport = rep
                            state.recommendedMtu = rep.recommendedMtu
                            testingStability = false
                        }
                    }
                    .font(.caption.bold())
                    .foregroundColor(t.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(t.secondary.opacity(0.18))
                    .clipShape(Capsule())
                }
                .padding(13)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Live 7-Resolver DNS Race
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Đua DNS UDP/53 trực tiếp (7 máy chủ)")
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)
                        Spacer()
                        Button(racingDns ? "Đang đua…" : "Chạy đua") {
                            racingDns = true
                            Task {
                                state.dnsRaceResults = await GamePingEngine.runDnsRace()
                                racingDns = false
                            }
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.onAccent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(t.accent)
                        .clipShape(Capsule())
                    }
                    ForEach(state.dnsRaceResults) { r in
                        HStack {
                            Text(r.label)
                                .font(.caption.bold())
                                .foregroundColor(t.text)
                            Spacer()
                            Text(r.reachable ? "\(r.medianMs) ms (J \(r.jitterMs)ms)" : "Timeout")
                                .font(.caption)
                                .foregroundColor(r.reachable ? .green : t.danger)
                        }
                        .padding(.vertical, 3)
                    }
                }
                .padding(13)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(16)
        }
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
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.footnote.bold())
                            .foregroundColor(t.textSec)
                            .frame(width: 32, height: 32)
                            .background(t.surface)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 6)
            }

            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Toggle("Lá chắn Chặn Quảng Cáo Pro", isOn: Binding(
                            get: { eng.masterEnabled },
                            set: { eng.masterEnabled = $0; eng.rebuildIndex() }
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

                    Button(syncing ? "Đang đồng bộ AbpVN + OISD…" : "Cập nhật bộ lọc GitHub (AbpVN + OISD)") {
                        syncing = true
                        Task {
                            let msg = await eng.syncGitHubFilters()
                            syncing = false
                            state.showToast(msg)
                        }
                    }
                    .font(.caption.bold())
                    .foregroundColor(t.onAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(t.accent)
                    .clipShape(Capsule())
                }
                .padding(13)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // 6 independent layers
                VStack(spacing: 8) {
                    layerSwitch("1. Quảng cáo App & Game SDK", binding: Binding(get: { eng.shieldAppSdk }, set: { eng.shieldAppSdk = $0; eng.rebuildIndex() }), t: t)
                    layerSwitch("2. Video & Mạng Xã Hội Ads", binding: Binding(get: { eng.shieldSocialVideo }, set: { eng.shieldSocialVideo = $0; eng.rebuildIndex() }), t: t)
                    layerSwitch("3. Mạng Quảng Cáo Việt Nam", binding: Binding(get: { eng.shieldVietnamAds }, set: { eng.shieldVietnamAds = $0; eng.rebuildIndex() }), t: t)
                    layerSwitch("4. Tracker & Telemetry SDK", binding: Binding(get: { eng.shieldTrackers }, set: { eng.shieldTrackers = $0; eng.rebuildIndex() }), t: t)
                    layerSwitch("5. AI Shannon Entropy + Markov DGA", binding: Binding(get: { eng.shieldHeuristic }, set: { eng.shieldHeuristic = $0; eng.rebuildIndex() }), t: t)
                    layerSwitch("6. Chặn UDP/443 QUIC Ads + AdGuard DNS", binding: Binding(get: { eng.shieldDnsQuic }, set: { eng.shieldDnsQuic = $0; eng.rebuildIndex() }), t: t)
                }
                .padding(13)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))

                // Real-time Host Inspector
                VStack(alignment: .leading, spacing: 8) {
                    Text("Kiểm tra tên miền tức thì (Bloom + Trie + AI)")
                        .font(.subheadline.bold())
                        .foregroundColor(t.text)
                    HStack(spacing: 8) {
                        TextField("vd: ads.tiktok.com", text: $probeHost)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(9)
                            .background(t.surface)
                            .foregroundColor(t.text)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        Button("Kiểm tra") {
                            probeResult = eng.evaluateHost(probeHost)
                        }
                        .font(.caption.bold())
                        .foregroundColor(t.onAccent)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(t.accent)
                        .clipShape(Capsule())
                    }
                    if let r = probeResult {
                        Text("\(r.blocked ? "ĐÃ CHẶN" : "CHO PHÉP") · \(r.category) · \(r.layer) · \(r.micros) µs")
                            .font(.caption.bold())
                            .foregroundColor(r.blocked ? t.danger : .green)
                    }
                }
                .padding(13)
                .background(t.card.opacity(glass))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
                .padding(16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isModalSheet ? t.bg.ignoresSafeArea() : Color.clear.ignoresSafeArea())
    }

    private func layerSwitch(_ title: String, binding: Binding<Bool>, t: GitHubTheme) -> some View {
        Toggle(title, isOn: binding)
            .tint(t.accent)
            .font(.caption.bold())
            .foregroundColor(t.text)
    }
}
