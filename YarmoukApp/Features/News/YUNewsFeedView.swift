import SwiftUI

// MARK: - Tab 3: الأخبار (Authentic Native Instagram + Facebook Editorial Feed)
// Full-bleed photography, crisp hairline dividers, underline tabs, clean outline SF Symbols, zero emojis.

struct YUNewsFeedView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedFilter: FeedTab = .forYou
    @State private var autoRefreshTask: Task<Void, Never>?
    @Namespace private var tabLineNamespace

    enum FeedTab: String, CaseIterable, Identifiable {
        case forYou    = "لك"
        case official  = "الرسمية"
        case faculties = "الكليات"
        case students  = "الطلاب"

        var id: String { rawValue }

        func matches(_ post: YUNewsPost) -> Bool {
            switch self {
            case .forYou:    return true
            case .official:  return post.sourceKind == .official
            case .faculties: return post.sourceKind == .faculty || post.sourceKind == .event
            case .students:  return post.sourceKind == .community
            }
        }
    }

    private var filteredPosts: [YUNewsPost] {
        appState.newsPosts.filter { selectedFilter.matches($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Clean Native Top Bar (Instagram / Facebook Style)
            HStack(alignment: .center) {
                Text("أخبار اليرموك")
                    .font(YUTheme.Typography.titleLarge)
                    .foregroundStyle(YUTheme.Colors.textPrimary)

                Spacer()

                HStack(spacing: 14) {
                    Button {
                        YUHaptics.light()
                        appState.showPortalsDirectorySheet = true
                    } label: {
                        Image(systemName: "square.grid.2x2")
                            .font(.system(size: 19, weight: .regular))
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                    }

                    Button {
                        YUHaptics.light()
                        appState.showNotificationsSheet = true
                    } label: {
                        ZStack(alignment: .topLeading) {
                            Image(systemName: "bell")
                                .font(.system(size: 19, weight: .regular))
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            if appState.unreadNotificationsCount > 0 {
                                Circle()
                                    .fill(YUTheme.Colors.danger)
                                    .frame(width: 7.5, height: 7.5)
                                    .offset(x: -1, y: -1)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.vertical, 10)
            .background(YUTheme.Colors.canvas)

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    // Minimal Highlights / Campus Shortcuts Strip (Instagram Highlights Aesthetic)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(YUPortalLink.all.prefix(8)) { portal in
                                Button {
                                    YUHaptics.light()
                                    appState.activeWebPortal = portal.webDestination
                                } label: {
                                    VStack(spacing: 6) {
                                        ZStack {
                                            Circle()
                                                .fill(YUTheme.Colors.card)
                                                .frame(width: 60, height: 60)
                                                .overlay(
                                                    Circle()
                                                        .strokeBorder(YUTheme.Colors.border, lineWidth: 1.2)
                                                )
                                            Image(systemName: portal.iconName)
                                                .font(.system(size: 20, weight: .light))
                                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                        }
                                        Text(shortHighlightName(portal.id))
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(YUTheme.Colors.textSecondary)
                                            .lineLimit(1)
                                    }
                                    .frame(width: 64)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                        .padding(.vertical, 10)
                    }

                    // Clean Underline Feed Filter Tabs (Instagram / Threads / X Style)
                    HStack(spacing: 0) {
                        ForEach(FeedTab.allCases) { tab in
                            let active = selectedFilter == tab
                            Button {
                                YUHaptics.selection()
                                withAnimation(YUTheme.Motion.tabSpring) { selectedFilter = tab }
                            } label: {
                                VStack(spacing: 9) {
                                    Text(tab.rawValue)
                                        .font(.system(size: 14, weight: active ? .semibold : .regular))
                                        .foregroundStyle(active ? YUTheme.Colors.textPrimary : YUTheme.Colors.textSecondary)

                                    ZStack {
                                        Rectangle()
                                            .fill(YUTheme.Colors.separator)
                                            .frame(height: 0.5)
                                        if active {
                                            Rectangle()
                                                .fill(YUTheme.Colors.textPrimary)
                                                .frame(height: 1.8)
                                                .matchedGeometryEffect(id: "NEWS_TAB_LINE", in: tabLineNamespace)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.top, 2)

                    // Full-Bleed Editorial Feed Posts (Zero Nested Box Clutter!)
                    ForEach(filteredPosts) { post in
                        editorialPostView(post)
                        Rectangle()
                            .fill(YUTheme.Colors.separator)
                            .frame(height: 0.5)
                    }

                    Color.clear.frame(height: YUTheme.Spacing.floatingBarClearance)
                }
            }
            .refreshable {
                await appState.refreshNewsFeed()
            }
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            startAutoRefreshLoop()
        }
        .onDisappear {
            autoRefreshTask?.cancel()
        }
    }

    // MARK: - Full-Bleed Instagram / Facebook Post Component
    private func editorialPostView(_ post: YUNewsPost) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Post Author Header
            HStack(spacing: 10) {
                if post.sourceKind == .official {
                    YULogoBadge(size: 38, showSurfaceRing: true)
                } else {
                    ZStack {
                        Circle()
                            .fill(YUTheme.Colors.cardSecondary)
                            .frame(width: 38, height: 38)
                        Image(systemName: post.sourceKind == .community ? "person.2" : "building.columns")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                    }
                }

                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 4) {
                        Text(post.sourceName)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                            .lineLimit(1)
                        if post.isVerified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                        }
                    }
                    Text("\(post.publishedLabel ?? YUFormatters.arabicRelativeTimestamp(for: post.publishedAt)) · \(post.sourceKind.rawValue)")
                        .font(.system(size: 12))
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }

                Spacer()

                Menu {
                    Button {
                        appState.activeWebPortal = WebPortalDestination(
                            id: post.id,
                            title: post.sourceName,
                            subtitle: post.sourceHandle,
                            urlString: post.articleURL
                        )
                    } label: {
                        Label("فتح المصدر", systemImage: "safari")
                    }
                    Button {
                        appState.toggleSaveNewsPost(id: post.id)
                    } label: {
                        Label(post.isSaved ? "إزالة من المحفوظات" : "حفظ الخبر", systemImage: post.isSaved ? "bookmark.slash" : "bookmark")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .padding(6)
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)

            // Post Copy (Clean natural editorial typography)
            Button {
                YUHaptics.light()
                appState.activeWebPortal = WebPortalDestination(
                    id: post.id,
                    title: post.sourceName,
                    subtitle: post.sourceHandle,
                    urlString: post.articleURL
                )
            } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Text(post.title)
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                        .multilineTextAlignment(.leading)

                    Text(post.summary)
                        .font(.system(size: 14))
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .lineSpacing(3)
                        .multilineTextAlignment(.leading)
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            // Full-Bleed Crisp Photography (Real Live YU Images via AsyncImage!)
            if let remote = post.remoteImageURL, let url = URL(string: remote) {
                Button {
                    appState.activeWebPortal = WebPortalDestination(
                        id: post.id,
                        title: post.sourceName,
                        subtitle: post.sourceHandle,
                        urlString: post.articleURL
                    )
                } label: {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFill()
                        case .empty:
                            Rectangle().fill(YUTheme.Colors.cardSecondary).overlay(ProgressView())
                        default:
                            EmptyView()
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipped()
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            } else if let imageName = post.imageName {
                Button {
                    appState.activeWebPortal = WebPortalDestination(
                        id: post.id,
                        title: post.sourceName,
                        subtitle: post.sourceHandle,
                        urlString: post.articleURL
                    )
                } label: {
                    Image(imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 250)
                        .clipped()
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }

            // Native Instagram/Facebook Action Bar (Clean Outline SF Symbols)
            HStack(spacing: 20) {
                Button {
                    YUHaptics.light()
                    appState.toggleLikeNewsPost(id: post.id)
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: post.isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundStyle(post.isLiked ? YUTheme.Colors.danger : YUTheme.Colors.textPrimary)
                        Text("\(post.likesCount)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                            .tabularNumbers()
                    }
                }

                HStack(spacing: 5) {
                    Image(systemName: "bubble.right")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text("\(post.commentsCount)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .tabularNumbers()
                }

                Button {
                    appState.activeWebPortal = WebPortalDestination(
                        id: post.id,
                        title: post.sourceName,
                        subtitle: post.sourceHandle,
                        urlString: post.articleURL
                    )
                } label: {
                    Image(systemName: "paperplane")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                }

                Spacer()

                Button {
                    YUHaptics.selection()
                    appState.toggleSaveNewsPost(id: post.id)
                } label: {
                    Image(systemName: post.isSaved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                }
            }
            .buttonStyle(.plain)
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, 2)
        }
        .padding(.vertical, 14)
        .background(YUTheme.Colors.canvas)
    }

    private func startAutoRefreshLoop() {
        autoRefreshTask?.cancel()
        autoRefreshTask = Task {
            if appState.newsPosts.isEmpty {
                await appState.refreshNewsFeed()
            }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 600_000_000_000)
                if !Task.isCancelled {
                    await appState.refreshNewsFeed()
                }
            }
        }
    }

    private func shortHighlightName(_ id: String) -> String {
        switch id {
        case "yu-main":     return "الرئيسي"
        case "yu-sis":      return "الطلبة"
        case "yu-elearn":   return "التعلّم"
        case "yu-adm":      return "التسجيل"
        case "yu-qubul":    return "القبول"
        case "yu-students": return "الأنشطة"
        case "yu-adminsis": return "الخدمات"
        case "yu-news":     return "الأخبار"
        default:            return "اليرموك"
        }
    }
}
