import SwiftUI
import UIKit

public struct ThemeStudioView: View {
    @EnvironmentObject var state: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab: Int = 0
    @State private var selectedCategory: ThemeCategory = .all
    @State private var importURLText: String = ""
    @State private var importing: Bool = false
    @State private var importStatus: String = ""
    @State private var extractingKMeans: Bool = false

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    public var body: some View {
        let t = state.currentTheme
        VStack(spacing: 10) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Theme GitHub")
                        .font(.title3.bold())
                        .foregroundColor(t.text)
                    Text("\(t.name) · \(t.repoSlug)")
                        .font(.caption)
                        .foregroundColor(t.textSec)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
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

            // 4-Way Live Backdrop Switcher Card
            VStack(spacing: 9) {
                HStack(spacing: 10) {
                    Text(state.backdropMode.badge)
                        .font(.caption2.bold())
                        .foregroundColor(t.accent)
                        .frame(width: 36, height: 36)
                        .background(t.accent.opacity(0.16))
                        .overlay(Circle().stroke(t.accent, lineWidth: 1.5))
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t.name)
                            .font(.subheadline.bold())
                            .foregroundColor(t.text)
                            .lineLimit(1)
                        Text(state.mediaStatusText)
                            .font(.caption2)
                            .foregroundColor(t.textSec)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 4)
                }

                HStack(spacing: 4) {
                    ForEach(BackdropMode.allCases) { m in
                        let active = state.backdropMode == m
                        Button {
                            state.hapticLight()
                            withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                                state.backdropMode = m
                            }
                        } label: {
                            Text(m.label)
                                .font(.caption.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.80)
                                .foregroundColor(active ? t.onAccent : t.textSec)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 34)
                                .background(active ? t.accent : Color.clear)
                                .clipShape(Capsule())
                                .contentShape(Capsule())
                        }
                        .buttonStyle(TactilePressStyle(scale: 0.95))
                    }
                }
                .padding(3)
                .background(t.surface)
                .clipShape(Capsule())
            }
            .padding(11)
            .background(t.card)
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(t.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

            // 3-Way Studio Tab Switcher
            HStack(spacing: 4) {
                tabPill("Kho Theme (\(state.allThemes.count))", idx: 0, t: t)
                tabPill("Tải GitHub", idx: 1, t: t)
                tabPill("Tinh chỉnh", idx: 2, t: t)
            }
            .padding(4)
            .background(t.card)
            .overlay(Capsule().stroke(t.border, lineWidth: 1))
            .clipShape(Capsule())

            // Tab Body
            ScrollView(showsIndicators: false) {
                if selectedTab == 0 {
                    galleryBody(t: t)
                } else if selectedTab == 1 {
                    importBody(t: t)
                } else {
                    tuneBody(t: t)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(t.bg.ignoresSafeArea())
    }

    private func tabPill(_ label: String, idx: Int, t: GitHubTheme) -> some View {
        let sel = selectedTab == idx
        return Button {
            state.hapticLight()
            withAnimation(.spring(response: 0.22, dampingFraction: 0.82)) {
                selectedTab = idx
            }
        } label: {
            Text(label)
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.80)
                .foregroundColor(sel ? t.onAccent : t.textSec)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 34)
                .background(sel ? t.accent : Color.clear)
                .clipShape(Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(TactilePressStyle(scale: 0.96))
    }

    // MARK: - Tab 1: 49+ Pure GitHub Themes with Real 4K Thumbnails & Domain Chips

    @ViewBuilder
    private func galleryBody(t: GitHubTheme) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(ThemeCategory.allCases) { cat in
                    let cnt = countForCategory(cat)
                    let sel = selectedCategory == cat
                    Button {
                        state.hapticLight()
                        withAnimation(.easeInOut(duration: 0.18)) {
                            selectedCategory = cat
                        }
                    } label: {
                        Text("\(cat.title) (\(cnt))")
                            .font(.caption.bold())
                            .lineLimit(1)
                            .foregroundColor(sel ? t.accent : t.textSec)
                            .padding(.horizontal, 11)
                            .frame(minHeight: 32)
                            .background(sel ? t.accent.opacity(0.18) : t.card)
                            .overlay(Capsule().stroke(sel ? t.accent : t.border, lineWidth: 1))
                            .clipShape(Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(TactilePressStyle(scale: 0.95))
                }
            }
        }
        .padding(.bottom, 6)

        if filteredThemes.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "sparkles.rectangle.stack")
                    .font(.title2)
                    .foregroundColor(t.textSec)
                Text("Chưa có theme tuỳ chỉnh nào")
                    .font(.subheadline.bold())
                    .foregroundColor(t.text)
                Text("Nhập link GitHub ở tab Tải GitHub hoặc dùng AI K-Means++ ở tab Tinh chỉnh để tạo theme mới.")
                    .font(.caption)
                    .foregroundColor(t.textSec)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(20)
            .background(t.card)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(t.border, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        } else {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(filteredThemes) { item in
                    let isActive = item.id == state.activeThemeID
                    VStack(alignment: .leading, spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            ThemeThumbnailView(imageUrl: item.imageUrl, fallbackBg: item.bg)
                                .frame(maxWidth: .infinity)
                                .frame(height: 84)
                                .clipped()
                                .overlay(
                                    LinearGradient(
                                        colors: [Color.black.opacity(0.12), Color.black.opacity(0.75)],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )
                                .overlay(alignment: .bottomLeading) {
                                    HStack(spacing: 4) {
                                        Capsule().fill(item.accent).frame(width: 18, height: 6)
                                        Circle().fill(item.secondary).frame(width: 6, height: 6)
                                        Circle().fill(item.warn).frame(width: 6, height: 6)
                                        Circle().fill(item.danger).frame(width: 6, height: 6)
                                    }
                                    .padding(6)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            Text(item.category.shortBadge)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.black.opacity(0.68))
                                .overlay(Capsule().stroke(item.accent, lineWidth: 0.8))
                                .clipShape(Capsule())
                                .padding(5)
                        }

                        Text(item.name)
                            .font(.caption.bold())
                            .foregroundColor(t.text)
                            .lineLimit(1)
                        Text("4K · GIF · Video · \(item.repoSlug)")
                            .font(.system(size: 9.5))
                            .foregroundColor(t.textSec)
                            .lineLimit(1)

                        HStack(spacing: 5) {
                            Button {
                                state.applyTheme(item)
                            } label: {
                                Text(isActive ? "✓ Đang dùng" : "Áp dụng")
                                    .font(.caption2.bold())
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                    .foregroundColor(isActive ? t.onAccent : t.text)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 30)
                                    .background(isActive ? t.accent : t.surface)
                                    .clipShape(Capsule())
                                    .contentShape(Capsule())
                            }
                            .buttonStyle(TactilePressStyle(scale: 0.95))

                            if item.isCustom {
                                Button {
                                    state.hapticMedium()
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        state.customThemes.removeAll { $0.id == item.id }
                                        if state.activeThemeID == item.id {
                                            state.activeThemeID = ThemeCatalog.defaultThemeID
                                        }
                                    }
                                    state.showToast("Đã xoá \(item.name)")
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(t.danger)
                                        .frame(width: 30, height: 30)
                                        .background(t.danger.opacity(0.15))
                                        .clipShape(Circle())
                                        .contentShape(Circle())
                                }
                                .buttonStyle(TactilePressStyle(scale: 0.90))
                            }
                        }
                    }
                    .padding(8)
                    .background(t.card)
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(isActive ? t.accent : t.border, lineWidth: isActive ? 1.8 : 1))
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(.bottom, 22)
        }
    }

    private var filteredThemes: [GitHubTheme] {
        state.allThemes.filter { item in
            switch selectedCategory {
            case .all: return true
            case .light: return item.isLight
            case .imported: return item.isCustom
            default: return !item.isCustom && item.category == selectedCategory
            }
        }
    }

    private func countForCategory(_ cat: ThemeCategory) -> Int {
        state.allThemes.filter { item in
            switch cat {
            case .all: return true
            case .light: return item.isLight
            case .imported: return item.isCustom
            default: return !item.isCustom && item.category == cat
            }
        }.count
    }

    // MARK: - Tab 2: Live GitHub Theme / 4K Image / GIF / Video Importer

    @ViewBuilder
    private func importBody(t: GitHubTheme) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Dán link GitHub Theme (.json) hoặc Ảnh 4K / GIF / Video (.mp4)")
                .font(.subheadline.bold())
                .foregroundColor(t.text)
            Text("Hỗ trợ trực tiếp link GitHub blob hoặc raw.githubusercontent.com.")
                .font(.caption)
                .foregroundColor(t.textSec)

            HStack(spacing: 8) {
                TextField("https://raw.githubusercontent.com/...", text: $importURLText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.go)
                    .onSubmit { triggerGitHubImport() }
                    .padding(11)
                    .background(t.surface)
                    .foregroundColor(t.text)
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(t.border.opacity(0.65), lineWidth: 0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))

                Button {
                    state.hapticLight()
                    if let clip = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !clip.isEmpty {
                        importURLText = clip
                        importStatus = "Đã dán URL từ Clipboard"
                    } else {
                        importStatus = "Clipboard đang trống"
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.on.clipboard")
                            .font(.caption.bold())
                        Text("Dán")
                            .font(.caption.bold())
                    }
                    .foregroundColor(t.accent)
                    .padding(.horizontal, 11)
                    .frame(minHeight: 42)
                    .background(t.accent.opacity(0.16))
                    .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).stroke(t.accent.opacity(0.55), lineWidth: 0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressStyle())
            }

            Button {
                triggerGitHubImport()
            } label: {
                HStack(spacing: 7) {
                    if importing {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.subheadline)
                    }
                    Text(importing ? "Đang tải từ GitHub…" : "Tải & Áp dụng ngay")
                        .font(.subheadline.bold())
                }
                .foregroundColor(t.onAccent)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .background(t.accent)
                .clipShape(Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(TactilePressStyle())
            .disabled(importing)

            if !importStatus.isEmpty {
                Text(importStatus)
                    .font(.caption)
                    .foregroundColor(importStatus.hasPrefix("Lỗi") ? t.danger : t.accent)
            }
        }
        .padding(14)
        .background(t.card)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(t.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func triggerGitHubImport() {
        let trimmed = importURLText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !importing, !trimmed.isEmpty else { return }
        state.hapticMedium()
        state.dismissKeyboard()
        importing = true
        Task {
            do {
                let imported = try await ThemeCatalog.importFromGitHubURL(trimmed)
                state.customThemes.removeAll { $0.id == imported.id }
                state.customThemes.insert(imported, at: 0)
                state.applyTheme(imported)
                if trimmed.lowercased().hasSuffix(".mp4") { state.backdropMode = .videoHD }
                else if trimmed.lowercased().hasSuffix(".gif") { state.backdropMode = .animatedGIF }
                else if trimmed.lowercased().hasSuffix(".png") || trimmed.lowercased().hasSuffix(".jpg") || trimmed.lowercased().hasSuffix(".webp") {
                    state.backdropMode = .image4K
                }
                importStatus = "Đã nhập thành công: \(imported.name)"
                state.hapticSuccess()
            } catch {
                importStatus = "Lỗi: \(error.localizedDescription)"
            }
            importing = false
        }
    }

    // MARK: - Tab 3: Deep Framing, Button Styles & Home Collapse Showcase Tuning

    @ViewBuilder
    private func tuneBody(t: GitHubTheme) -> some View {
        VStack(spacing: 12) {
            sectionBox("Khung hình Video & Ảnh động", t: t) {
                pickerStrip(VideoFitMode.allCases, selected: state.videoFitMode, label: { $0.label }, t: t) { state.videoFitMode = $0 }
                pickerStrip(VideoSpeedMode.allCases, selected: state.videoSpeedMode, label: { $0.label }, t: t) { state.videoSpeedMode = $0 }
                pickerStrip(ScrimLevel.allCases, selected: state.scrimLevel, label: { $0.label }, t: t) { state.scrimLevel = $0 }
                Toggle("Tắt tiếng nền Video", isOn: $state.videoMuted)
                    .tint(t.accent)
                    .font(.caption.bold())
                    .foregroundColor(t.text)
            }

            sectionBox("Tuỳ biến Phím chức năng & Thu gọn Trang chủ", t: t) {
                pickerStrip(ButtonStyleKind.allCases, selected: state.buttonStyle, label: { $0.label }, t: t) { state.buttonStyle = $0 }
                pickerStrip(ButtonShapeKind.allCases, selected: state.buttonShape, label: { $0.label }, t: t) { state.buttonShape = $0 }
                pickerStrip(GlassOpacityKind.allCases, selected: state.glassOpacity, label: { $0.label }, t: t) { state.glassOpacity = $0 }
                Toggle("Chế độ Thu gọn Trang chủ (Toàn cảnh 4K/Video)", isOn: $state.homeShowcaseCollapsed)
                    .tint(t.accent)
                    .font(.caption.bold())
                    .foregroundColor(t.text)
                Toggle("Nút Chơi Game / MXH siêu gọn 1 dòng", isOn: $state.compactModeButtons)
                    .tint(t.accent)
                    .font(.caption.bold())
                    .foregroundColor(t.text)
            }

            sectionBox("Trích xuất bảng màu AI (K-Means++ k=5)", t: t) {
                Text("Tự động phân tích 5 cụm màu từ Ảnh 4K, GIF hoặc khung Video nền hiện tại và tổng hợp giao diện đạt chuẩn tương phản WCAG 2.1.")
                    .font(.caption2)
                    .foregroundColor(t.textSec)
                Button {
                    guard !extractingKMeans else { return }
                    state.hapticMedium()
                    extractingKMeans = true
                    Task {
                        if let synth = await KMeansPaletteExtractor.synthesizeTheme(from: t, backdropMode: state.backdropMode) {
                            state.customThemes.removeAll { $0.id == synth.id }
                            state.customThemes.insert(synth, at: 0)
                            state.applyTheme(synth)
                            state.hapticSuccess()
                            state.showToast("Đã trích xuất bảng màu AI K-Means++ & áp dụng!")
                        } else {
                            state.showToast("Chưa tải được khung hình Ảnh/Video để phân tích")
                        }
                        extractingKMeans = false
                    }
                } label: {
                    HStack(spacing: 7) {
                        if extractingKMeans {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: t.onAccent))
                                .scaleEffect(0.82)
                        } else {
                            Image(systemName: "wand.and.stars")
                                .font(.caption.bold())
                        }
                        Text(extractingKMeans ? "Đang phân tích K-Means++…" : "Trích xuất bảng màu từ Ảnh / Video nền")
                            .font(.caption.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundColor(t.onAccent)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 42)
                    .background(t.accent)
                    .clipShape(Capsule())
                    .contentShape(Capsule())
                }
                .buttonStyle(TactilePressStyle())
                .disabled(extractingKMeans)
            }

            Button {
                state.hapticLight()
                MediaCacheManager.shared.clearAll()
                state.showToast("Đã dọn bộ đệm đa phương tiện")
            } label: {
                Text("Dọn bộ đệm ảnh, GIF & Video (200 MB LRU)")
                    .font(.caption.bold())
                    .foregroundColor(t.danger)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 42)
                    .background(t.danger.opacity(0.14))
                    .overlay(Capsule().stroke(t.danger.opacity(0.35), lineWidth: 0.9))
                    .clipShape(Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(TactilePressStyle())
        }
        .padding(.bottom, 24)
    }

    private func sectionBox<Content: View>(_ title: String, t: GitHubTheme, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundColor(t.text)
            content()
        }
        .padding(13)
        .background(t.card)
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(t.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func pickerStrip<T: Identifiable & Equatable>(
        _ items: [T], selected: T, label: @escaping (T) -> String, t: GitHubTheme, onPick: @escaping (T) -> Void
    ) -> some View {
        HStack(spacing: 6) {
            ForEach(items) { it in
                let sel = it == selected
                Button {
                    state.hapticLight()
                    withAnimation(.spring(response: 0.20, dampingFraction: 0.82)) {
                        onPick(it)
                    }
                } label: {
                    Text(label(it))
                        .font(.caption2.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.76)
                        .foregroundColor(sel ? t.onAccent : t.textSec)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 34)
                        .padding(.horizontal, 4)
                        .background(sel ? t.accent : t.surface)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressStyle(scale: 0.95))
            }
        }
    }
}
