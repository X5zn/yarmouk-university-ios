import SwiftUI

// MARK: - Complete Searchable Directory of All 30 Official Yarmouk University Websites
struct YUPortalsDirectoryView: View {
    var isPresentedAsSheet: Bool = true
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var searchText = ""
    @State private var selectedCategory: YUPortalLink.Category? = nil

    private var filtered: [YUPortalLink] {
        YUPortalLink.all.filter { item in
            let matchesCat = selectedCategory == nil || item.category == selectedCategory
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesQ = q.isEmpty ||
                item.title.localizedCaseInsensitiveContains(q) ||
                item.subtitle.localizedCaseInsensitiveContains(q) ||
                item.shortDomain.localizedCaseInsensitiveContains(q)
            return matchesCat && matchesQ
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                // Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    TextField("ابحث عن كلية، عمادة، مركز، أو رابط yu.edu.jo...", text: $searchText)
                        .font(YUTheme.Typography.body)
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.top, 8)

                // Category Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        catChip("الكل (\(YUPortalLink.all.count))", nil)
                        ForEach(YUPortalLink.Category.allCases) { cat in
                            catChip(cat.rawValue, cat)
                        }
                    }
                    .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                }

                // Links List
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 10) {
                        ForEach(filtered) { portal in
                            Button {
                                YUHaptics.light()
                                dismiss()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    appState.activeWebPortal = portal.webDestination
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .fill(YUTheme.Colors.emeraldSoft)
                                            .frame(width: 44, height: 44)
                                        Image(systemName: portal.iconName)
                                            .font(.system(size: 17, weight: .semibold))
                                            .foregroundStyle(YUTheme.Colors.emeraldText)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 5) {
                                            Text(portal.title)
                                                .font(YUTheme.Typography.callout)
                                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                                .lineLimit(1)
                                            if portal.isOfficialVerified {
                                                Image(systemName: "checkmark.seal.fill")
                                                    .font(.system(size: 11))
                                                    .foregroundStyle(YUTheme.Colors.emeraldText)
                                            }
                                        }
                                        Text(portal.subtitle)
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(YUTheme.Colors.textSecondary)
                                            .lineLimit(1)
                                        Text(portal.shortDomain)
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(YUTheme.Colors.textTertiary)
                                            .environment(\.layoutDirection, .leftToRight)
                                    }

                                    Spacer(minLength: 4)

                                    Image(systemName: "arrow.up.left")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(YUTheme.Colors.emeraldText)
                                }
                                .yuCard(cornerRadius: 18, padding: 13)
                            }
                            .buttonStyle(YUScaleButtonStyle())
                        }
                    }
                    .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                    .padding(.bottom, 32)
                }
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("منصات جامعة اليرموك (\(YUPortalLink.all.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isPresentedAsSheet {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(YUStrings.Courses.close) { dismiss() }
                    }
                }
            }
        }
    }

    private func catChip(_ label: String, _ cat: YUPortalLink.Category?) -> some View {
        let active = selectedCategory == cat
        return Button {
            YUHaptics.selection()
            withAnimation(YUTheme.Motion.tabSpring) { selectedCategory = cat }
        } label: {
            Text(label)
                .font(YUTheme.Typography.captionSmall)
                .foregroundStyle(active ? .white : YUTheme.Colors.textSecondary)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(active ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.card, in: Capsule())
                .overlay(Capsule().strokeBorder(active ? .clear : YUTheme.Colors.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
