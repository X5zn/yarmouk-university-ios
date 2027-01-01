import SwiftUI

// MARK: - Tab 4: حسابي (Exact Video Match: Profile Card, 2x2 Stats, SIS List, Official WebView Actions, Dual Accounts, Tools, Feedback, Logout)
struct AccountView: View {
    @Environment(AppState.self) private var appState
    @State private var showLogoutConfirm = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: YUTheme.Spacing.md) {
                Text(YUStrings.Tabs.account)
                    .font(YUTheme.Typography.displayMed)
                    .foregroundStyle(YUTheme.Colors.textPrimary)

                if let profile = appState.profile {
                    // Profile Card w/ Official YU Emblem
                    HStack(spacing: 14) {
                        YULogoBadge(size: 56)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(profile.fullName)
                                .font(YUTheme.Typography.title)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Text(profile.id)
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                                .tabularNumbers()
                            Text("\(profile.major) · \(profile.faculty)")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 0)
                    }
                    .yuCard(cornerRadius: 22, padding: 14)

                    // 2x2 Stat Grid
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                        statBox(label: YUStrings.Home.cumulativeGPA, value: profile.cumulativeAverage > 0 ? String(format: "%.1f", profile.cumulativeAverage) : "—", accent: true)
                        statBox(label: "ساعات مجتازة", value: profile.completedHours > 0 ? "\(profile.completedHours)" : "—", accent: false)
                        statBox(label: "ضايلك", value: profile.remainingHours > 0 ? "\(profile.remainingHours) ساعة" : "—", accent: false)
                        statBox(label: "الرصيد المسجّل", value: profile.registeredHoursThisTerm > 0 ? "\(profile.registeredHoursThisTerm) ساعة" : "—", accent: false)
                    }
                }

                // Section: من نظام معلومات الطلبة (6 exact rows)
                sectionHeader(YUStrings.Companion.fromSISSection)
                VStack(spacing: 0) {
                    menuRow(title: YUStrings.Companion.studyPlan, icon: "map") { appState.showStudyPlanSheet = true }
                    rowDivider
                    menuRow(title: YUStrings.Services.transcript, icon: "doc.richtext") { appState.showTranscriptSheet = true }
                    rowDivider
                    menuRow(title: YUStrings.Companion.qaGrades, icon: "list.bullet.clipboard") { appState.showGradesOverviewSheet = true }
                    rowDivider
                    menuRow(title: YUStrings.Courses.title, icon: "books.vertical") {
                        if let first = appState.courses.first { appState.selectedCourseForDetail = first }
                    }
                    rowDivider
                    menuRow(title: "المالية", icon: "creditcard") { appState.showFinancialsSheet = true }
                    rowDivider
                    menuRow(title: "المعلومات الأساسية", icon: "person.text.rectangle") { appState.showBasicInfoSheet = true }
                }
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))

                // Section: إجراءات رسمية (Opens real University WebView inside app!)
                sectionHeader(YUStrings.Companion.officialProcedures)
                VStack(spacing: 0) {
                    menuRow(title: YUStrings.Companion.officialDropAdd, icon: "arrow.left.arrow.right.square") {
                        appState.activeWebPortal = WebPortalDestination(
                            id: "sis-reg",
                            title: YUStrings.Companion.officialDropAdd,
                            subtitle: "تسجيل رسمي داخل التطبيق",
                            urlString: "https://sis.yu.edu.jo"
                        )
                    }
                    rowDivider
                    menuRow(title: YUStrings.Companion.officialUpload, icon: "arrow.up.doc") {
                        appState.activeWebPortal = WebPortalDestination(
                            id: "moodle-upload",
                            title: YUStrings.Companion.officialUpload,
                            subtitle: "بوابة التعلم الإلكتروني",
                            urlString: "https://elearning.yu.edu.jo"
                        )
                    }
                }
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))

                Text(YUStrings.Companion.officialWebCaption)
                    .font(YUTheme.Typography.micro)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .padding(.horizontal, 6)

                // Section: الحسابات (Dual E-Learning + SIS status)
                sectionHeader(YUStrings.Companion.accountsSection)
                VStack(spacing: 0) {
                    accountStatusRow(
                        title: YUStrings.Companion.qaELearning,
                        subtitle: appState.eLearningConnected ? "محدّث \(YUFormatters.arabicRelativeTimestamp(for: appState.eLearningLastSync))" : "غير متصل",
                        connected: appState.eLearningConnected
                    ) { appState.showELearningRealLoginSheet = true }
                    rowDivider
                    accountStatusRow(
                        title: "SIS",
                        subtitle: appState.sisConnected ? "محدّث \(YUFormatters.arabicRelativeTimestamp(for: appState.sisLastSync))" : "غير متصل",
                        connected: appState.sisConnected
                    ) { appState.showSISRealLoginSheet = true }
                    rowDivider
                    menuRow(title: "الأمان والتحقق الثنائي", icon: "checkmark.shield") { appState.showOTPBridgeSheet = true }
                }
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))

                // Tools & Settings Group (Including «كم بدي بالفاينل؟» + Poetry Quiz + Digital ID + Campus Map!)
                VStack(spacing: 0) {
                    menuRow(title: YUStrings.Companion.settingsAndNotifs, icon: "gearshape") { appState.showSettingsSheet = true }
                    rowDivider
                    menuRow(title: YUStrings.Companion.verseAndQuiz, icon: "text.quote") { appState.showPoetryQuizSheet = true }
                    rowDivider
                    menuRow(title: YUStrings.Companion.finalCalcTitle, icon: "function") { appState.showFinalCalculatorSheet = true }
                    rowDivider
                    menuRow(title: "بطاقتي الجامعية (QR)", icon: "qrcode") { appState.showDigitalIDSheet = true }
                    rowDivider
                    menuRow(title: "مواقع وبوابات الجامعة", icon: "globe") { appState.showPortalsDirectorySheet = true }
                    rowDivider
                    menuRow(title: "خريطة الحرم والمكتبة", icon: "map") { appState.showCampusMapSheet = true }
                }
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))

                // Send Page to Developer
                Button {
                    appState.showDeveloperFeedbackSheet = true
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(YUTheme.Colors.emeraldText)
                        Text(YUStrings.Companion.sendPageToDev)
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.left")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(YUTheme.Colors.textTertiary)
                    }
                    .yuCard(cornerRadius: 18, padding: 14)
                }
                .buttonStyle(.plain)

                Text(YUStrings.Companion.sendPageCaption)
                    .font(YUTheme.Typography.micro)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .padding(.horizontal, 6)

                // Logout all accounts
                Button {
                    showLogoutConfirm = true
                } label: {
                    Text(YUStrings.Companion.logoutAll)
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.danger)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(YUTheme.Colors.dangerBg, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .confirmationDialog(YUStrings.Companion.logoutAll, isPresented: $showLogoutConfirm, titleVisibility: .visible) {
            Button(YUStrings.Companion.logoutAll, role: .destructive) {
                YUHaptics.warning()
                appState.signOut()
            }
            Button(YUStrings.Profile.cancel, role: .cancel) {}
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(YUTheme.Typography.caption)
            .foregroundStyle(YUTheme.Colors.textSecondary)
            .padding(.horizontal, 6)
            .padding(.top, 4)
    }

    private func statBox(label: String, value: String, accent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(YUTheme.Typography.micro)
                .foregroundStyle(YUTheme.Colors.textSecondary)
            Text(value)
                .font(YUTheme.Typography.title)
                .foregroundStyle(accent ? YUTheme.Colors.emeraldText : YUTheme.Colors.textPrimary)
                .tabularNumbers()
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .yuCard(cornerRadius: 18, padding: 14)
    }

    private func menuRow(title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button {
            YUHaptics.light()
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                    .frame(width: 24)
                Text(title)
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                Spacer()
                Image(systemName: "chevron.left")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(YUTheme.Colors.textTertiary)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
        }
        .buttonStyle(.plain)
    }

    private func accountStatusRow(title: String, subtitle: String, connected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: connected ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .foregroundStyle(connected ? YUTheme.Colors.emeraldText : YUTheme.Colors.amberSync)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text(subtitle)
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }
                Spacer()
                Text(connected ? "متصل" : "سجّل دخول")
                    .font(YUTheme.Typography.captionSmall)
                    .foregroundStyle(connected ? YUTheme.Colors.emeraldText : YUTheme.Colors.amberSync)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
    }

    private var rowDivider: some View {
        Divider().overlay(YUTheme.Colors.separator).padding(.leading, 50)
    }
}
