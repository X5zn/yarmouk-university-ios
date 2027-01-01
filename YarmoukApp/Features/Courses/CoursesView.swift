import SwiftUI

// MARK: - Tab 3: موادي (My Courses This Semester — «موادي هالفصل»)
struct CoursesView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = CoursesViewModel()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(YUStrings.Courses.title)
                            .font(YUTheme.Typography.displayMed)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Text(appState.profile?.currentSemesterLabel ?? "")
                            .font(YUTheme.Typography.subheadline)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }
                    Spacer()
                    YUStatusPill(text: "\(appState.courses.count) مواد", icon: "books.vertical.fill", style: .emeraldSoft)
                }

                // Search bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                    TextField("ابحث باسم المادة أو الرمز أو الدكتور...", text: $viewModel.searchText)
                        .font(YUTheme.Typography.body)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))

                let filtered = viewModel.filteredCourses(from: appState.courses)

                if appState.demoRenderMode == .loading {
                    YULoadingSkeletonView()
                } else if appState.demoRenderMode == .error {
                    YUErrorStateView { appState.demoRenderMode = .normal }
                } else if filtered.isEmpty {
                    YUEmptyStateView(icon: "books.vertical", title: "لا توجد مواد مطابقة للبحث")
                } else {
                    LazyVStack(spacing: 14) {
                        ForEach(filtered) { course in
                            NavigationLink {
                                CourseDetailView(course: course)
                            } label: {
                                courseCard(course)
                            }
                            .buttonStyle(YUScaleButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private func courseCard(_ course: Course) -> some View {
        let firstLecture = course.lectures.first
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Color(hex: course.accentHex))
                        .frame(width: 10, height: 10)
                    Text(course.code)
                        .font(YUTheme.Typography.captionSmall)
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(YUTheme.Colors.emeraldSoft, in: Capsule())
                }

                Spacer()

                if course.hasUnreadBadge {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(YUTheme.Colors.danger)
                            .frame(width: 7, height: 7)
                        Text("\(course.unreadAnnouncementsCount + course.pendingAssignmentsCount) جديد")
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.danger)
                            .tabularNumbers()
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(YUTheme.Colors.dangerBg, in: Capsule())
                }

                YUStatusPill(
                    text: YUFormatters.percentage(course.gradeBreakdown.projectedPercentage, decimals: 0),
                    style: course.gradeBreakdown.projectedPercentage >= 84 ? .goldHonor : .muted
                )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(course.title)
                    .font(YUTheme.Typography.title)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                    .multilineTextAlignment(.leading)

                Text(course.professorName)
                    .font(YUTheme.Typography.subheadline)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
            }

            Divider().overlay(YUTheme.Colors.separator)

            HStack(spacing: 12) {
                Label("\(course.scheduleDaysLabel) · \(firstLecture?.startTimeText ?? "")", systemImage: "clock")
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .lineLimit(1)
                Spacer()
                Label(course.roomCode, systemImage: "mappin")
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                    .lineLimit(1)
            }
        }
        .yuCard(cornerRadius: YUTheme.Radii.card, padding: 16)
    }
}
