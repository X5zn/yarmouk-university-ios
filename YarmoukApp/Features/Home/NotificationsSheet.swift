import SwiftUI

struct NotificationsSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: AppNotification.Category? = nil

    private var filtered: [AppNotification] {
        guard let selectedCategory else { return appState.notifications }
        return appState.notifications.filter { $0.category == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: YUTheme.Spacing.sm) {
                // Category Filter Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        filterChip(title: YUStrings.Notifications.allFilter, category: nil)
                        filterChip(title: YUStrings.Notifications.academicFilter, category: .academic)
                        filterChip(title: YUStrings.Notifications.coursesFilter, category: .course)
                        filterChip(title: YUStrings.Notifications.campusFilter, category: .campus)
                    }
                    .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                }
                .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    if filtered.isEmpty {
                        YUEmptyStateView(
                            icon: "bell.slash",
                            title: YUStrings.Notifications.empty,
                            subtitle: "ستصلك تنبيهات المحاضرات والإعلانات والعلامات هنا."
                        )
                        .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                        .padding(.top, 20)
                    } else {
                        LazyVStack(spacing: 12) {
                            ForEach(filtered) { item in
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(item.category == .academic ? YUTheme.Colors.heritageGoldBg : YUTheme.Colors.emeraldSoft)
                                            .frame(width: 42, height: 42)
                                        Image(systemName: item.category.iconName)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(item.category == .academic ? YUTheme.Colors.heritageGold : YUTheme.Colors.primaryEmerald)
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(item.title)
                                                .font(YUTheme.Typography.callout)
                                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                            Spacer()
                                            if !item.isRead {
                                                Circle()
                                                    .fill(YUTheme.Colors.danger)
                                                    .frame(width: 8, height: 8)
                                            }
                                        }
                                        Text(item.message)
                                            .font(YUTheme.Typography.subheadline)
                                            .foregroundStyle(YUTheme.Colors.textSecondary)
                                        Text(YUFormatters.arabicRelativeTimestamp(for: item.timestamp))
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(YUTheme.Colors.textTertiary)
                                    }
                                }
                                .yuCard(cornerRadius: 18, padding: 14)
                            }
                        }
                        .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                        .padding(.bottom, 24)
                    }
                }
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Notifications.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if appState.unreadNotificationsCount > 0 {
                        Button(YUStrings.Notifications.markAllRead) {
                            YUHaptics.light()
                            withAnimation { appState.markAllNotificationsRead() }
                        }
                        .font(YUTheme.Typography.caption)
                    }
                }
            }
        }
    }

    private func filterChip(title: String, category: AppNotification.Category?) -> some View {
        let active = selectedCategory == category
        return Button {
            YUHaptics.selection()
            withAnimation(YUTheme.Motion.tabSpring) { selectedCategory = category }
        } label: {
            Text(title)
                .font(YUTheme.Typography.caption)
                .foregroundStyle(active ? .white : YUTheme.Colors.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(active ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.card, in: Capsule())
                .overlay(Capsule().strokeBorder(active ? .clear : YUTheme.Colors.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}

struct EventDetailSheet: View {
    let event: CampusEvent
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: YUTheme.Spacing.md) {
                    ZStack(alignment: .bottomLeading) {
                        Image(event.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .frame(maxWidth: .infinity)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous))

                        RoundedRectangle(cornerRadius: YUTheme.Radii.card, style: .continuous)
                            .fill(YUTheme.Gradients.eventOverlay)
                            .frame(height: 220)

                        VStack(alignment: .leading, spacing: 6) {
                            YUStatusPill(text: event.timePill, icon: "clock.fill", style: .whiteOnDark)
                            Text(event.title)
                                .font(YUTheme.Typography.title)
                                .foregroundStyle(.white)
                        }
                        .padding(16)
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        Text(event.location)
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Spacer()
                        YUStatusPill(text: event.category, style: .emeraldSoft)
                    }
                    .yuCard(cornerRadius: 16, padding: 14)

                    Text(event.summary)
                        .font(YUTheme.Typography.body)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .lineSpacing(6)
                        .yuCard(cornerRadius: 18, padding: 16)
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("تفاصيل الفعالية")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}
