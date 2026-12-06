import SwiftUI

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
        NavigationView {
            ZStack {
                t.bg.ignoresSafeArea()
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

                    // 4-Way Live Backdrop Switcher Card
                    VStack(spacing: 9) {
                        HStack(spacing: 10) {
                            Text(state.backdropMode.badge)
                                .font(.caption2.bold())
                                .foregroundColor(t.accent)
                                .frame(width: 34, height: 34)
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
                            Spacer()
                        }

                        HStack(spacing: 4) {
                            ForEach(BackdropMode.allCases) { m in
                                let active = state.backdropMode == m
                                Button(m.label) { state.backdropMode = m }
                                    .font(.caption.bold())
                                    .foregroundColor(active ? t.onAccent : t.textSec)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(active ? t.accent : Color.clear)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(3)
                        .background(t.surface)
                        .clipShape(Capsule())
                    }
                    .padding(11)
                    .background(t.card)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(t.border, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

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
                .padding(.top, 10)
            }
            .navigationBarHidden(true)
        }
    }

    private func tabPill(_ label: String, idx: Int, t: GitHubTheme) -> some View {
        let sel = selectedTab == idx
        return Button(label) { selectedTab = idx }
            .font(.caption.bold())
            .foregroundColor(sel ? t.onAccent : t.textSec)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(sel ? t.accent : Color.clear)
            .clipShape(Capsule())
    }

    // MARK: - Tab 1: 49+ Pure GitHub Themes with Real 4K Thumbnails & Domain Chips

    @ViewBuilder
    private func galleryBody(t: GitHubTheme) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(ThemeCategory.allCases) { cat in
                    let cnt = countForCategory(cat)
                    let sel = selectedCategory == cat
                    Button("\(cat.title) (\(cnt))") { selectedCategory = cat }
                        .font(.caption.bold())
                        .foregroundColor(sel ? t.accent : t.textSec)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(sel ? t.accent.opacity(0.18) : t.card)
                        .overlay(Capsule().stroke(sel ? t.accent : t.border, lineWidth: 1))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.bottom, 6)

        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(filteredThemes) { item in
                let isActive = item.id == state.activeThemeID
                VStack(alignment: .leading, spacing: 6) {
                    ZStack(alignment: .topTrailing) {
                        ThemeThumbnailView(imageUrl: item.imageUrl, fallbackBg: item.bg)
                            .frame(height: 82)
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
                            .clipShape(RoundedRectangle(cornerRadius: 10))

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

                    Button(isActive ? "✓ Đang dùng" : "Áp dụng") {
                        state.applyTheme(item)
                    }
                    .font(.caption2.bold())
                    .foregroundColor(isActive ? t.onAccent : t.text)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(isActive ? t.accent : t.surface)
                    .clipShape(Capsule())
                }
                .padding(8)
                .background(t.card)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(isActive ? t.accent : t.border, lineWidth: isActive ? 1.8 : 1))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(.bottom, 22)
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
            TextField("https://raw.githubusercontent.com/...", text: $importURLText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(11)
                .background(t.surface)
                .foregroundColor(t.text)
                .clipShape(RoundedRectangle(cornerRadius: 11))

            Button(importing ? "Đang tải từ GitHub…" : "Tải & Áp dụng ngay") {
                guard !importing, !importURLText.isEmpty else { return }
                importing = true
                Task {
                    do {
                        let imported = try await ThemeCatalog.importFromGitHubURL(importURLText)
                        state.customThemes.removeAll { $0.id == imported.id }
                        state.customThemes.insert(imported, at: 0)
                        state.applyTheme(imported)
                        if importURLText.lowercased().hasSuffix(".mp4") { state.backdropMode = .videoHD }
                        else if importURLText.lowercased().hasSuffix(".gif") { state.backdropMode = .animatedGIF }
                        else if importURLText.lowercased().hasSuffix(".png") || importURLText.lowercased().hasSuffix(".jpg") {
                            state.backdropMode = .image4K
                        }
                        importStatus = "Đã nhập thành công: \(imported.name)"
                    } catch {
                        importStatus = "Lỗi: \(error.localizedDescription)"
                    }
                    importing = false
                }
            }
            .font(.subheadline.bold())
            .foregroundColor(t.onAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(t.accent)
            .clipShape(Capsule())

            if !importStatus.isEmpty {
                Text(importStatus)
                    .font(.caption)
                    .foregroundColor(t.accent)
            }
        }
        .padding(14)
        .background(t.card)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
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
                    .font(.caption.bold())
                    .foregroundColor(t.text)
            }

            sectionBox("Tuỳ biến Phím chức năng & Thu gọn Trang chủ", t: t) {
                pickerStrip(ButtonStyleKind.allCases, selected: state.buttonStyle, label: { $0.label }, t: t) { state.buttonStyle = $0 }
                pickerStrip(ButtonShapeKind.allCases, selected: state.buttonShape, label: { $0.label }, t: t) { state.buttonShape = $0 }
                pickerStrip(GlassOpacityKind.allCases, selected: state.glassOpacity, label: { $0.label }, t: t) { state.glassOpacity = $0 }
                Toggle("Chế độ Thu gọn Trang chủ (Toàn cảnh 4K/Video)", isOn: $state.homeShowcaseCollapsed)
                    .font(.caption.bold())
                    .foregroundColor(t.text)
                Toggle("Nút Chơi Game / MXH siêu gọn 1 dòng", isOn: $state.compactModeButtons)
                    .font(.caption.bold())
                    .foregroundColor(t.text)
            }

            sectionBox("Trích xuất bảng màu AI (K-Means++ k=5)", t: t) {
                Text("Tự động phân tích 5 cụm màu từ Ảnh 4K, GIF hoặc khung Video nền hiện tại và tổng hợp giao diện đạt chuẩn tương phản WCAG 2.1.")
                    .font(.caption2)
                    .foregroundColor(t.textSec)
                Button(extractingKMeans ? "Đang phân tích K-Means++…" : "Trích xuất bảng màu từ Ảnh / Video nền") {
                    guard !extractingKMeans else { return }
                    extractingKMeans = true
                    Task {
                        if let synth = await KMeansPaletteExtractor.synthesizeTheme(from: t, backdropMode: state.backdropMode) {
                            state.customThemes.removeAll { $0.id == synth.id }
                            state.customThemes.insert(synth, at: 0)
                            state.applyTheme(synth)
                            state.showToast("Đã trích xuất bảng màu AI K-Means++ & áp dụng!")
                        } else {
                            state.showToast("Chưa tải được khung hình Ảnh/Video để phân tích")
                        }
                        extractingKMeans = false
                    }
                }
                .font(.caption.bold())
                .foregroundColor(t.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(t.accent)
                .clipShape(Capsule())
                .disabled(extractingKMeans)
            }

            Button("Dọn bộ đệm ảnh, GIF & Video (200 MB LRU)") {
                MediaCacheManager.shared.clearAll()
                state.showToast("Đã dọn bộ đệm đa phương tiện")
            }
            .font(.caption.bold())
            .foregroundColor(t.danger)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 11)
            .background(t.danger.opacity(0.14))
            .clipShape(Capsule())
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
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(t.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func pickerStrip<T: Identifiable & Equatable>(
        _ items: [T], selected: T, label: @escaping (T) -> String, t: GitHubTheme, onPick: @escaping (T) -> Void
    ) -> some View {
        HStack(spacing: 6) {
            ForEach(items) { it in
                let sel = it == selected
                Button(label(it)) { onPick(it) }
                    .font(.caption2.bold())
                    .foregroundColor(sel ? t.onAccent : t.textSec)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(sel ? t.accent : t.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
}
