import Foundation
import Network

// MARK: - 1. AutoBestEngine: 1D Kalman Filter + Holt Trend + UCB1 Bandit + Multi-Burst TCP Prober

public actor AutoBestEngine {
    public struct ProbeMetrics: Sendable {
        public let alive: Bool
        public let medianMs: Int
        public let p95Ms: Int
        public let jitterMs: Int
        public let lossPct: Int
        public let gameScore: Int
    }

    public func probeNode(_ node: ServerNode, bursts: Int = 3) async -> ProbeMetrics {
        var rtts: [Int] = []
        let count = max(1, min(5, bursts))
        for i in 0..<count {
            if let ms = await tcpPingOnce(host: node.host, port: node.port, timeoutSec: 2.8) {
                rtts.append(ms)
            }
            if i + 1 < count { try? await Task.sleep(nanoseconds: 45_000_000) }
        }
        guard !rtts.isEmpty else {
            return ProbeMetrics(alive: false, medianMs: -1, p95Ms: -1, jitterMs: 0, lossPct: 100, gameScore: 0)
        }
        var sumDiff = 0
        if rtts.count >= 2 {
            for i in 1..<rtts.count { sumDiff += abs(rtts[i] - rtts[i - 1]) }
        }
        let jitter = rtts.count >= 2 ? Int(round(Double(sumDiff) / Double(rtts.count - 1))) : 0
        let sorted = rtts.sorted()
        let med = sorted[sorted.count / 2]
        let p95 = sorted.last ?? med
        let loss = ((count - rtts.count) * 100) / count
        let score = computeGameScore(medianMs: med, p95Ms: p95, jitterMs: jitter, lossPct: loss)
        return ProbeMetrics(alive: true, medianMs: med, p95Ms: p95, jitterMs: jitter, lossPct: loss, gameScore: score)
    }

    /// Updates a ServerNode with 1D Kalman Filter + Holt Linear Trend + UCB1 sample count.
    public func applyKalmanUpdate(node: inout ServerNode, res: ProbeMetrics) {
        node.probeCount += 1
        guard res.alive else {
            node.lastPingMs = -1
            node.lossPct = 100
            node.gameScore = 0
            return
        }
        let curRtt = Double(res.medianMs)
        if node.kalmanRttMs <= 0 {
            node.kalmanRttMs = curRtt
            node.kalmanVarP = max(16.0, Double(res.jitterMs * res.jitterMs))
            node.trendSlopeMs = 0
        } else {
            let prev = node.kalmanRttMs
            let pPred = node.kalmanVarP + 4.0 // Q = 4.0
            let rNoise = max(9.0, Double(res.jitterMs * res.jitterMs) + Double(res.lossPct) * 4.0)
            let kGain = pPred / (pPred + rNoise)
            let est = prev + kGain * (curRtt - prev)
            node.kalmanRttMs = est
            node.kalmanVarP = (1.0 - kGain) * pPred
            node.trendSlopeMs = 0.25 * (est - prev) + 0.75 * node.trendSlopeMs
        }
        node.lastPingMs = res.medianMs
        node.jitterMs = res.jitterMs
        node.lossPct = res.lossPct
        let rampPenalty = node.trendSlopeMs > 8.0 ? min(20, Int(node.trendSlopeMs * 0.9)) : 0
        node.gameScore = max(1, res.gameScore - rampPenalty)
    }

    /// Selects the best candidate combining Kalman score + UCB1 Multi-Armed Bandit exploration bonus.
    public func pickBestNode(from nodes: [ServerNode], totalCycles: Int) -> ServerNode? {
        let alive = nodes.filter { $0.lastPingMs > 0 && $0.lossPct < 100 }
        guard !alive.isEmpty else { return nil }
        let lnN = log(Double(max(2, totalCycles + 1)))
        return alive.max { a, b in
            let ucbA = Double(a.gameScore) / 100.0 + 0.15 * sqrt(lnN / Double(max(1, a.probeCount)))
            let ucbB = Double(b.gameScore) / 100.0 + 0.15 * sqrt(lnN / Double(max(1, b.probeCount)))
            return ucbA < ucbB
        }
    }

    private func computeGameScore(medianMs: Int, p95Ms: Int, jitterMs: Int, lossPct: Int) -> Int {
        let cost = Double(medianMs) + Double(jitterMs) * 2.4 + Double(max(0, p95Ms - medianMs)) * 0.7 + Double(lossPct) * 3.5
        let raw = 100.0 - max(0.0, (cost - 18.0) * 0.36)
        return max(1, min(100, Int(round(raw))))
    }

    private func tcpPingOnce(host: String, port: Int, timeoutSec: Double) async -> Int? {
        guard let nwPort = NWEndpoint.Port(rawValue: UInt16(clamping: port)) else { return nil }
        return await withCheckedContinuation { cont in
            let conn = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: .tcp)
            let start = CFAbsoluteTimeGetCurrent()
            let lock = NSLock()
            var finished = false
            func finish(_ val: Int?) {
                lock.lock()
                defer { lock.unlock() }
                guard !finished else { return }
                finished = true
                conn.cancel()
                cont.resume(returning: val)
            }
            conn.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    let ms = max(1, Int((CFAbsoluteTimeGetCurrent() - start) * 1000.0))
                    finish(ms)
                case .failed, .cancelled:
                    finish(nil)
                default:
                    break
                }
            }
            conn.start(queue: .global(qos: .userInitiated))
            DispatchQueue.global().asyncAfter(deadline: .now() + timeoutSec) { finish(nil) }
        }
    }
}

// MARK: - 2. GamePingEngine: RFC 6298 SRTT/RTTVAR/RTO + Gilbert-Elliott 2-State Burst-Loss + DNS Race

public struct LinkStabilityReport: Sendable {
    public let srttMs: Double
    public let rttVarMs: Double
    public let rtoMs: Double
    public let burstLossProb: Double
    public let grade: String
    public let recommendedMtu: Int
}

public struct DnsRaceEntry: Identifiable, Sendable {
    public let id: String
    public let label: String
    public let medianMs: Int
    public let jitterMs: Int
    public let reachable: Bool
}

public enum GamePingEngine {
    public static let dnsResolvers: [(String, String)] = [
        ("1.1.1.1", "Cloudflare 1.1.1.1"),
        ("1.0.0.1", "Cloudflare 1.0.0.1"),
        ("8.8.8.8", "Google 8.8.8.8"),
        ("8.8.4.4", "Google 8.8.4.4"),
        ("9.9.9.9", "Quad9 9.9.9.9"),
        ("94.140.14.14", "AdGuard DNS"),
        ("223.5.5.5", "AliDNS Asia"),
    ]

    /// Runs a 6-packet RFC 6298 + Gilbert-Elliott 2-state Markov stability probe.
    public static func analyzeLinkStability(dnsIP: String = "1.1.1.1") async -> LinkStabilityReport {
        var srtt = 0.0
        var rttvar = 0.0
        var hasFirst = false
        var lost = 0
        var prevLost = false
        var badToBad = 0
        var badToGood = 0
        let total = 6

        for i in 0..<total {
            if let r = await probeUdpDnsOnce(ip: dnsIP) {
                if prevLost { badToGood += 1 }
                prevLost = false
                if !hasFirst {
                    srtt = Double(r)
                    rttvar = Double(r) / 2.0
                    hasFirst = true
                } else {
                    rttvar = 0.75 * rttvar + 0.25 * abs(srtt - Double(r))
                    srtt = 0.875 * srtt + 0.125 * Double(r)
                }
            } else {
                lost += 1
                if prevLost { badToBad += 1 }
                prevLost = true
            }
            if i + 1 < total { try? await Task.sleep(nanoseconds: 25_000_000) }
        }
        let lossRate = Double(lost) / Double(total)
        let badSteps = badToBad + badToGood
        let burstProb = badSteps > 0 ? Double(badToBad) / Double(badSteps) : lossRate
        let rto = hasFirst ? max(100.0, srtt + 4.0 * rttvar) : 1000.0
        let grade: String
        if !hasFirst || lossRate >= 0.33 { grade = "Nghẽn / Mất gói" }
        else if burstProb >= 0.20 || rttvar >= 25.0 { grade = "Rung gói (Burst)" }
        else if srtt <= 45.0 && rttvar <= 8.0 { grade = "Esport S+" }
        else if srtt <= 85.0 && rttvar <= 15.0 { grade = "Ổn định A" }
        else { grade = "Trung bình B" }
        let mtu = (burstProb >= 0.15 || rttvar >= 28.0) ? 1360 : 1420
        return LinkStabilityReport(srttMs: srtt, rttVarMs: rttvar, rtoMs: rto, burstLossProb: burstProb, grade: grade, recommendedMtu: mtu)
    }

    public static func runDnsRace() async -> [DnsRaceEntry] {
        await withTaskGroup(of: DnsRaceEntry.self) { group in
            for (ip, label) in dnsResolvers {
                group.addTask {
                    var samples: [Int] = []
                    for _ in 0..<3 {
                        if let ms = await probeUdpDnsOnce(ip: ip) { samples.append(ms) }
                    }
                    guard !samples.isEmpty else {
                        return DnsRaceEntry(id: ip, label: label, medianMs: -1, jitterMs: 0, reachable: false)
                    }
                    var jSum = 0
                    if samples.count >= 2 {
                        for k in 1..<samples.count { jSum += abs(samples[k] - samples[k - 1]) }
                    }
                    let jit = samples.count >= 2 ? jSum / (samples.count - 1) : 0
                    let s = samples.sorted()
                    return DnsRaceEntry(id: ip, label: label, medianMs: s[s.count / 2], jitterMs: jit, reachable: true)
                }
            }
            var out: [DnsRaceEntry] = []
            for await r in group { out.append(r) }
            return out.sorted {
                if $0.reachable != $1.reachable { return $0.reachable }
                return ($0.medianMs + $0.jitterMs * 2) < ($1.medianMs + $1.jitterMs * 2)
            }
        }
    }

    private static func probeUdpDnsOnce(ip: String) async -> Int? {
        await withCheckedContinuation { cont in
            let conn = NWConnection(host: NWEndpoint.Host(ip), port: 53, using: .udp)
            let start = CFAbsoluteTimeGetCurrent()
            let lock = NSLock()
            var done = false
            func finish(_ val: Int?) {
                lock.lock(); defer { lock.unlock() }
                guard !done else { return }
                done = true
                conn.cancel()
                cont.resume(returning: val)
            }
            let tx = UInt16.random(in: 1...65534)
            let query = Data([
                UInt8(tx >> 8), UInt8(tx & 0xFF), 0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
                10, 0x63, 0x6c, 0x6f, 0x75, 0x64, 0x66, 0x6c, 0x61, 0x72, 0x65,
                3, 0x63, 0x6f, 0x6d, 0x00, 0x00, 0x01, 0x00, 0x01,
            ])
            conn.stateUpdateHandler = { st in
                if case .ready = st {
                    conn.send(content: query, completion: .contentProcessed { err in
                        if err != nil { finish(nil); return }
                        conn.receiveMessage { data, _, _, rErr in
                            if rErr == nil, let d = data, d.count >= 12 {
                                finish(max(1, Int((CFAbsoluteTimeGetCurrent() - start) * 1000.0)))
                            } else {
                                finish(nil)
                            }
                        }
                    })
                } else if case .failed = st {
                    finish(nil)
                }
            }
            conn.start(queue: .global(qos: .userInitiated))
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.9) { finish(nil) }
        }
    }
}

// MARK: - 3. AdBlockEngine: 65,536-bit 3-Hash Bloom Filter + Reversed-Label Trie + Shannon & Markov DGA

public final class AdBlockEngine: ObservableObject {
    public struct EvalResult {
        public let host: String
        public let blocked: Bool
        public let layer: String
        public let category: String
        public let entropy: Double
        public let score: Int
        public let micros: Int
    }

    private final class TrieNode {
        var children: [String: TrieNode] = [:]
        var category: String?
    }

    @Published public var masterEnabled: Bool = true
    @Published public var shieldAppSdk: Bool = true
    @Published public var shieldSocialVideo: Bool = true
    @Published public var shieldVietnamAds: Bool = true
    @Published public var shieldTrackers: Bool = true
    @Published public var shieldHeuristic: Bool = true
    @Published public var shieldDnsQuic: Bool = false
    @Published public var sensitivityLevel: Int = 1 // 0=Std, 1=Deep, 2=Max
    @Published public var totalBlocked: Int = 0
    @Published public var compiledCount: Int = 0
    @Published public var communitySummary: String = "Chưa tải danh sách GitHub"
    @Published public var autoUpdateWeekly: Bool = true {
        didSet { UserDefaults.standard.set(autoUpdateWeekly, forKey: "th_adblock_auto_weekly") }
    }

    public static let abpVnURL = "https://raw.githubusercontent.com/abpvn/abpvn/master/filter/abpvn_adguard.txt"
    public static let oisdSmallURL = "https://small.oisd.nl/domainswild2"

    public static let safeWhitelist: [String] = [
        "graph.facebook.com", "fcm.googleapis.com", "accounts.google.com", "googlevideo.com", "ytimg.com",
        "zalo.me", "zaloapp.com", "momo.vn", "vnpay.vn", "vietcombank.com.vn", "techcombank.com.vn",
        "mbbank.com.vn", "shopee.vn", "github.com", "raw.githubusercontent.com", "garena.vn", "riotgames.com",
    ]
    public static let appSdkDomains: [String] = [
        "doubleclick.net", "googlesyndication.com", "googleadservices.com", "adservice.google.com", "admob.com",
        "unityads.unity3d.com", "applovin.com", "applvn.com", "vungle.com", "ironsrc.com", "adcolony.com",
        "pangle-global.com", "mintegral.com", "inmobi.com", "chartboost.com", "adnxs.com", "criteo.com", "taboola.com",
    ]
    public static let socialVideoDomains: [String] = [
        "an.facebook.com", "ads.facebook.com", "pixel.facebook.com", "ads.tiktok.com", "ads-sg.tiktok.com",
        "analytics.tiktok.com", "log-va.tiktokv.com", "mon-va.tiktokv.com", "ads.youtube.com", "ads.twitter.com",
    ]
    public static let vietnamAdDomains: [String] = [
        "admicro.vn", "vcmedia.vn", "eclick.vn", "ants.vn", "adtima.vn", "novanet.vn", "yomedia.vn",
        "blueseed.tv", "mgid.com", "ads.zalo.me", "za.zdn.vn", "ads.zing.vn", "ads.fptplay.net", "ads.vieon.vn",
    ]
    public static let trackerDomains: [String] = [
        "app-measurement.com", "firebaselogging-pa.googleapis.com", "appsflyer.com", "adjust.com", "branch.io",
        "amplitude.com", "mixpanel.com", "segment.io", "hotjar.com", "scorecardresearch.com", "metrics.icloud.com",
    ]
    public static let popupDomains: [String] = [
        "propellerads.com", "popads.net", "popcash.net", "exoclick.com", "adsterra.com", "hilltopads.net", "clickadu.com",
    ]

    private static let tokenWeights: [String: Int] = [
        "adserver": 55, "adservice": 55, "adsystem": 55, "adclick": 55, "pagead": 60, "pubads": 60,
        "doubleclick": 65, "popunder": 65, "popads": 65, "prebid": 50, "ads": 42, "adx": 45, "banner": 38,
        "telemetry": 48, "analytics": 44, "tracker": 48, "tracking": 46, "metrics": 42, "beacon": 44, "pixel": 42,
    ]

    private var bloom = [UInt64](repeating: 0, count: 1024) // 65,536-bit 3-hash Bloom Filter
    private var blockTrie = TrieNode()
    private var whiteTrie = TrieNode()
    private var communityDomains: [String] = []

    public init() {
        if UserDefaults.standard.object(forKey: "th_adblock_auto_weekly") != nil {
            self.autoUpdateWeekly = UserDefaults.standard.bool(forKey: "th_adblock_auto_weekly")
        }
        rebuildIndex()
    }

    public func checkWeeklyAutoSyncIfDue() {
        guard masterEnabled, autoUpdateWeekly else { return }
        let last = UserDefaults.standard.double(forKey: "th_adblock_last_sync")
        let sevenDays: Double = 7 * 24 * 60 * 60
        if last > 0 && (Date().timeIntervalSince1970 - last) < sevenDays { return }
        Task {
            let msg = await syncGitHubFilters()
            if msg.contains("Đã đồng bộ") {
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "th_adblock_last_sync")
            }
        }
    }

    public func rebuildIndex() {
        let wl = TrieNode()
        for d in Self.safeWhitelist { insertReversed(wl, d, "Anti-Breakage") }
        let bl = TrieNode()
        var bf = [UInt64](repeating: 0, count: 1024)
        var cnt = 0
        func addAll(_ arr: [String], _ cat: String) {
            for d in arr {
                insertReversed(bl, d, cat)
                bloomAdd(&bf, d)
                cnt += 1
            }
        }
        if masterEnabled {
            if shieldAppSdk { addAll(Self.appSdkDomains, "App & Game SDK") }
            if shieldSocialVideo { addAll(Self.socialVideoDomains, "Video & MXH Ads") }
            if shieldVietnamAds { addAll(Self.vietnamAdDomains, "Quảng cáo VN") }
            if shieldTrackers { addAll(Self.trackerDomains, "Tracker & Telemetry") }
            if shieldHeuristic { addAll(Self.popupDomains, "Pop-up & Độc hại") }
            addAll(communityDomains, "GitHub Community")
        }
        whiteTrie = wl
        blockTrie = bl
        bloom = bf
        compiledCount = cnt
    }

    public func evaluateHost(_ raw: String) -> EvalResult {
        let t0 = CFAbsoluteTimeGetCurrent()
        let host = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard masterEnabled, !host.isEmpty else {
            return EvalResult(host: host, blocked: false, layer: "Tắt", category: "Cho phép", entropy: 0, score: 0, micros: 0)
        }
        if let wl = matchReversed(whiteTrie, host) {
            return EvalResult(host: host, blocked: false, layer: "Whitelist ưu tiên", category: wl, entropy: 0, score: 0, micros: elapsedMicros(t0))
        }
        if bloomMightMatch(host), let cat = matchReversed(blockTrie, host) {
            totalBlocked += 1
            return EvalResult(host: host, blocked: true, layer: "Bloom O(1) + Prefix Trie", category: cat, entropy: shannonEntropy(host), score: 100, micros: elapsedMicros(t0))
        }
        let ent = shannonEntropy(host)
        let score = heuristicScore(host, entropy: ent)
        let threshold = sensitivityLevel == 2 ? 45 : (sensitivityLevel == 1 ? 58 : 74)
        if shieldHeuristic && score >= threshold {
            totalBlocked += 1
            return EvalResult(host: host, blocked: true, layer: String(format: "AI Markov/DGA (H=%.2f · %dđ)", ent, score), category: "AI DGA / CNAME Ad", entropy: ent, score: score, micros: elapsedMicros(t0))
        }
        return EvalResult(host: host, blocked: false, layer: "Sạch · Không khớp mẫu QC", category: "Cho phép", entropy: ent, score: score, micros: elapsedMicros(t0))
    }

    public func syncGitHubFilters() async -> String {
        var collected = Set<String>()
        for link in [Self.abpVnURL, Self.oisdSmallURL] {
            guard let u = URL(string: link),
                  let (data, resp) = try? await URLSession.shared.data(from: u),
                  (resp as? HTTPURLResponse)?.statusCode == 200,
                  let text = String(data: data, encoding: .utf8) else { continue }
            for line in text.components(separatedBy: .newlines) {
                if collected.count >= 8000 { break }
                var l = line.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                if l.isEmpty || l.hasPrefix("!") || l.hasPrefix("#") || l.hasPrefix("@@") { continue }
                if l.hasPrefix("||") { l = String(l.dropFirst(2)) }
                if let caret = l.firstIndex(of: "^") { l = String(l[..<caret]) }
                if l.hasPrefix("*.") { l = String(l.dropFirst(2)) }
                if l.contains(".") && !l.contains("/") && !l.contains(" ") && l.count < 120 {
                    collected.insert(l)
                }
            }
        }
        guard !collected.isEmpty else { return "Không tải được danh sách GitHub" }
        await MainActor.run {
            self.communityDomains = Array(collected)
            self.rebuildIndex()
            self.communitySummary = "AbpVN + OISD: \(collected.count) tên miền"
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "th_adblock_last_sync")
        }
        return "Đã đồng bộ \(collected.count) tên miền AbpVN + OISD"
    }

    public func allActiveBlockedDomains() -> [String] {
        guard masterEnabled else { return [] }
        var set = Set<String>()
        if shieldAppSdk { set.formUnion(Self.appSdkDomains) }
        if shieldSocialVideo { set.formUnion(Self.socialVideoDomains) }
        if shieldVietnamAds { set.formUnion(Self.vietnamAdDomains) }
        if shieldTrackers { set.formUnion(Self.trackerDomains) }
        if shieldHeuristic { set.formUnion(Self.popupDomains) }
        set.formUnion(communityDomains.prefix(2500))
        return Array(set)
    }

    private func insertReversed(_ root: TrieNode, _ domain: String, _ cat: String) {
        let parts = domain.lowercased().split(separator: ".").map(String.init)
        var cur = root
        for lbl in parts.reversed() {
            if let nxt = cur.children[lbl] {
                cur = nxt
            } else {
                let n = TrieNode()
                cur.children[lbl] = n
                cur = n
            }
            if cur.category != nil { return }
        }
        cur.category = cat
    }

    private func matchReversed(_ root: TrieNode, _ host: String) -> String? {
        let parts = host.split(separator: ".").map(String.init)
        var cur = root
        for lbl in parts.reversed() {
            guard let nxt = cur.children[lbl] else { return nil }
            cur = nxt
            if let c = cur.category { return c }
        }
        return nil
    }

    private func bloomAdd(_ bits: inout [UInt64], _ s: String) {
        let h1 = fnv1a32(s)
        let h2 = djb232(s)
        for p in [h1 & 65535, (h1 &+ h2) & 65535, (h1 &+ h2 &* 3) & 65535] {
            bits[Int(p >> 6)] |= (1 << UInt64(p & 63))
        }
    }

    private func bloomMightMatch(_ host: String) -> Bool {
        var sub = host[...]
        while true {
            let s = String(sub)
            let h1 = fnv1a32(s)
            let h2 = djb232(s)
            let p1 = h1 & 65535, p2 = (h1 &+ h2) & 65535, p3 = (h1 &+ h2 &* 3) & 65535
            if ((bloom[Int(p1 >> 6)] >> UInt64(p1 & 63)) & 1) != 0 &&
               ((bloom[Int(p2 >> 6)] >> UInt64(p2 & 63)) & 1) != 0 &&
               ((bloom[Int(p3 >> 6)] >> UInt64(p3 & 63)) & 1) != 0 {
                return true
            }
            guard let dot = sub.firstIndex(of: ".") else { break }
            sub = sub[sub.index(after: dot)...]
            if !sub.contains(".") { break }
        }
        return false
    }

    private func fnv1a32(_ s: String) -> UInt32 {
        var h: UInt32 = 0x811C9DC5
        for b in s.utf8 { h ^= UInt32(b); h = h &* 0x01000193 }
        return h ^ (h >> 16)
    }

    private func djb232(_ s: String) -> UInt32 {
        var h: UInt32 = 5381
        for b in s.utf8 { h = ((h << 5) &+ h) ^ UInt32(b) }
        return h == 0 ? 1 : (h | 1)
    }

    private func shannonEntropy(_ host: String) -> Double {
        let parts = host.split(separator: ".")
        guard parts.count >= 3 else { return 0 }
        let sub = parts.dropLast(2).joined()
        guard sub.count >= 4 else { return 0 }
        var freq: [Character: Int] = [:]
        for ch in sub { freq[ch, default: 0] += 1 }
        let n = Double(sub.count)
        return freq.values.reduce(0.0) { acc, c in
            let p = Double(c) / n
            return acc - p * log2(p)
        }
    }

    private func heuristicScore(_ host: String, entropy: Double) -> Int {
        let labels = host.split(separator: ".").map(String.init)
        guard labels.count >= 2 else { return 0 }
        var score = 0
        var hits = 0
        for lbl in labels.dropLast() {
            if let w = Self.tokenWeights[lbl] { score += w; hits += 1; continue }
            for tk in lbl.split(separator: "-").map(String.init) {
                if let tw = Self.tokenWeights[tk] { score += max(18, tw - 6); hits += 1 }
            }
        }
        if labels.count >= 3 {
            let left = labels[0]
            let digits = left.filter { $0.isNumber }.count
            if left.count >= 8 && entropy >= 3.25 && digits >= 2 && hits > 0 { score += 28 }
            let markov = markovAnomaly(left)
            if markov >= 20 && hits > 0 { score += markov }
        }
        return min(100, score)
    }

    private func markovAnomaly(_ label: String) -> Int {
        guard label.count >= 6 else { return 0 }
        var maxCons = 0, curCons = 0, transitions = 0, hexChars = 0, prevKind = -1
        for ch in label {
            if ch.isHexDigit { hexChars += 1 }
            let kind: Int
            if ch.isNumber { kind = 2; curCons = 0 }
            else if "aeiou".contains(ch) { kind = 0; curCons = 0 }
            else if ch.isLetter { kind = 1; curCons += 1; maxCons = max(maxCons, curCons) }
            else { kind = -1; curCons = 0 }
            if prevKind >= 0 && kind >= 0 && ((prevKind == 2) != (kind == 2)) { transitions += 1 }
            prevKind = kind
        }
        var a = 0
        if maxCons >= 5 { a += 14 }
        if transitions >= 4 { a += 12 }
        if label.count >= 10 && hexChars == label.count { a += 16 }
        return min(30, a)
    }

    private func elapsedMicros(_ t0: CFAbsoluteTime) -> Int {
        max(1, Int((CFAbsoluteTimeGetCurrent() - t0) * 1_000_000))
    }
}
