# TranHoaDev VPN iOS (.ipa) — SwiftUI + NEPacketTunnelProvider + Xray-core

Dự án iOS gốc (Swift 5.9, SwiftUI, iOS 15.0+) đồng bộ đầy đủ với bản Android `TranHoaDev VPN v1.15.24`:
- **Chế độ Thu gọn Trang chủ (>82% toàn cảnh)**: chạm nền trống ẩn toàn bộ thanh kính mờ sang toàn cảnh 100%, thanh kính mờ đỉnh hiện máy chủ + ping, thanh tác vụ đáy 1 chạm `Kết nối / Ngắt VPN`, `Game ↔ MXH`, `QC`, `Theme`, `Mở`.
- **Kho 49 Theme nguyên bản 100% từ GitHub**: 6 lĩnh vực (`3D & 4K`, `Phong cảnh 4K`, `Cyber & Vũ trụ`, `Anime & Pixel`, `Siêu xe & Game`, `GitHub Code`), tải thumbnail 4K thật bất đồng bộ, phát `Video HD` lặp mượt bằng `AVPlayerLooper`, `Ảnh động GIF` bằng `CGImageSource`, ảnh `4K/8K` chống tràn RAM + LRU cache 200 MB.
- **5 Thuật toán lõi mạng**: 1D Kalman Filter + Holt Trend + UCB1 Bandit (`AutoBestEngine`), RFC 6298 SRTT/RTTVAR/RTO + Gilbert-Elliott 2-State Burst-Loss + đua DNS 7 máy chủ (`GamePingEngine`), và 65,536-bit 3-Hash Bloom Filter + Reversed-Label Trie + Shannon & Markov DGA + đồng bộ `AbpVN` & `OISD` (`AdBlockEngine`).
- **Tương thích cả Apple ID miễn phí & Chứng chỉ VPN / TrollStore**:
  - Có chứng chỉ Apple Developer bật `NetworkExtension` + `App Groups` (`group.com.tranhoadev.vpn`) hoặc cài qua **TrollStore**: bật VPN native `NEPacketTunnelProvider` + `LibXray.xcframework` ngay trong app.
  - Apple ID miễn phí (Sideloadly / AltStore): chạy đủ UI, quét ping Kalman, quản lý máy chủ, kho 49 theme và bấm **Xuất Shadowrocket/URI** để chuyển 1 chạm sang Shadowrocket / Streisand / Karing.

## Cách build ra file `.ipa` trực tiếp từ Windows (không cần máy Mac)
1. Đẩy thư mục dự án (`c:\Users\Admin\myproject`) lên 1 repo GitHub (public hoặc private đều chạy miễn phí GitHub Actions `macos-15`).
2. Vào tab **Actions** → chọn **Build TranHoaDev VPN iOS (.ipa)** → bấm **Run workflow**.
3. Sau ~3 phút, tải file **`TranHoaDevVPN_iOS_1.15.24.ipa`** trong mục **Artifacts**.
4. Cài lên iPhone bằng **TrollStore** (cài thẳng không cần ký) hoặc ký bằng chứng chỉ `.p12` + `.mobileprovision` qua **Sideloadly / Feather / ESign**.

## Hoặc build trực tiếp trên máy Mac có Xcode
```bash
bash ios_app/scripts/build_ipa_macos.sh
```
File xuất tại `ios_app/dist/TranHoaDevVPN_iOS_1.15.24.ipa`.
