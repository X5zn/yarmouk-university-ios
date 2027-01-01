import SwiftUI

// MARK: - Root Gate (SSO Auth -> 4-Tab Pill + Floating Search Circle + All Sheets)
struct RootView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        @Bindable var state = appState

        ZStack {
            YUTheme.Colors.canvas.ignoresSafeArea()

            if appState.sessionManager.isRestoring {
                splashView
            } else if !appState.sessionManager.isAuthenticated {
                LoginView()
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                mainAuthenticatedContainer
                    .transition(.opacity)
            }
        }
        .animation(YUTheme.Motion.smoothFade, value: appState.sessionManager.isAuthenticated)
        .task(id: appState.sessionManager.isAuthenticated) {
            if appState.sessionManager.isAuthenticated {
                await appState.loadDashboardData()
            }
        }
        .sheet(isPresented: $state.showGlobalSearch) {
            GlobalSearchSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showDigitalIDSheet) {
            DigitalIDSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showNotificationsSheet) {
            NotificationsSheet()
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showTranscriptSheet) {
            NavigationStack { TranscriptView(isPresentedAsSheet: true) }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showGPASimulatorSheet) {
            NavigationStack { GPASimulatorView(isPresentedAsSheet: true) }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showGradesOverviewSheet) {
            GradesOverviewSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showELearningHubSheet) {
            ELearningHubSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showAddExamSheet) {
            AddExamSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showAbsencesSheet) {
            AbsencesTrackerSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showPoetryQuizSheet) {
            PoetryMeterQuizSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showFinalCalculatorSheet) {
            FinalScoreCalculatorView()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showStudyPlanSheet) {
            StudyPlanView()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showFinancialsSheet) {
            NavigationStack { FinancialFeesView() }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showBasicInfoSheet) {
            BasicInfoSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showSettingsSheet) {
            SettingsSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showCampusMapSheet) {
            NavigationStack { CampusMapView() }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showLibrarySheet) {
            NavigationStack { CentralLibraryView() }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showCalendarSheet) {
            NavigationStack { AcademicCalendarView() }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showDeveloperFeedbackSheet) {
            DeveloperFeedbackSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showPortalsDirectorySheet) {
            YUPortalsDirectoryView()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showOTPBridgeSheet) {
            SISOTPBridgeSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showSISRealLoginSheet) {
            SISRealSessionSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $state.showELearningRealLoginSheet) {
            ELearningRealSessionSheet()
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(item: $state.activeWebPortal) { dest in
            InAppWebPortalSheet(destination: dest)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(item: $state.selectedCourseForDetail) { course in
            NavigationStack { CourseDetailView(course: course, isPresentedAsSheet: true) }
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(item: $state.selectedEventForPreview) { event in
            EventDetailSheet(event: event)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private var splashView: some View {
        VStack(spacing: YUTheme.Spacing.md) {
            YULogoBadge(size: 88)
            Text(YUStrings.App.name)
                .font(YUTheme.Typography.titleLarge)
                .foregroundStyle(YUTheme.Colors.textPrimary)
            ProgressView()
                .tint(YUTheme.Colors.emeraldText)
        }
    }

    private var mainAuthenticatedContainer: some View {
        @Bindable var state = appState

        return ZStack(alignment: .bottom) {
            Group {
                switch appState.selectedTab {
                case .home:
                    NavigationStack { HomeView() }
                case .schedule:
                    NavigationStack { ScheduleView() }
                case .news:
                    NavigationStack { YUNewsFeedView() }
                case .summary:
                    NavigationStack { SummaryView() }
                case .account:
                    NavigationStack { AccountView() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            FloatingTabBar(
                selectedTab: $state.selectedTab,
                coursesBadgeCount: appState.totalCourseBadgeCount,
                onSearchTap: { appState.showGlobalSearch = true }
            )
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
