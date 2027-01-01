import SwiftUI

// MARK: - Tab 5: حسابي (Compact Summary + Native iOS Inset Grouped Settings List)
struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = ProfileViewModel()

    var body: some View {
        @Bindable var state = appState

        List {
            // Compact Student Summary Header Card
            if let profile = appState.profile {
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(YUTheme.Gradients.emeraldCard)
                                .frame(width: 60, height: 60)
                                .overlay(Circle().strokeBorder(YUTheme.Colors.heritageGold.opacity(0.6), lineWidth: 2))
                            Text(profile.initials)
                                .font(YUTheme.Typography.title)
                                .foregroundStyle(.white)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(profile.fullName)
                                .font(YUTheme.Typography.title)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Text("\(profile.major) · \(profile.currentYearLabel)")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            Text("\(profile.faculty) · \(profile.id)")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                                .tabularNumbers()
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 6)
                }
                .listRowBackground(YUTheme.Colors.card)

                // Exact iOS Inset Grouped List: Personal & Academic Information
                Section(header: sectionHeader(YUStrings.Profile.sectionAcademic)) {
                    groupedInfoRow(icon: "number", label: YUStrings.Profile.studentID, value: profile.id)
                    groupedInfoRow(icon: "building.columns", label: YUStrings.Profile.faculty, value: profile.faculty)
                    groupedInfoRow(icon: "graduationcap", label: YUStrings.Profile.major, value: profile.major)
                    groupedInfoRow(icon: "doc.plaintext", label: YUStrings.Profile.studyPlan, value: profile.studyPlan)
                    groupedInfoRow(icon: "person.badge.shield.checkmark", label: YUStrings.Profile.advisor, value: profile.advisorName)
                    groupedInfoRow(icon: "checkmark.seal", label: YUStrings.Profile.admissionType, value: profile.admissionType)
                    groupedInfoRow(icon: "banknote", label: YUStrings.Profile.sponsor, value: profile.sponsor)
                    groupedInfoRow(icon: "envelope", label: YUStrings.Profile.email, value: profile.email, isLTR: true)
                }
                .listRowBackground(YUTheme.Colors.card)
            }

            // App Preferences Section (Native iOS Grouped Rows)
            Section(header: sectionHeader(YUStrings.Profile.sectionPrefs)) {
                HStack {
                    Label(YUStrings.Profile.appearance, systemImage: "paintbrush.fill")
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Spacer()
                    Picker("", selection: $state.themePreference) {
                        ForEach(ThemePreference.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Toggle(isOn: $state.lectureRemindersEnabled) {
                    Label("تنبيهات المحاضرات", systemImage: "bell.badge.fill")
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                }
                .tint(YUTheme.Colors.primaryEmerald)

                if state.lectureRemindersEnabled {
                    HStack {
                        Label(YUStrings.Profile.reminderLead, systemImage: "clock.badge.exclamationmark")
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Spacer()
                        Picker("", selection: $state.reminderMinutesBefore) {
                            ForEach(viewModel.reminderOptions, id: \.self) { mins in
                                Text("قبل \(mins) د").tag(mins)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
            .listRowBackground(YUTheme.Colors.card)

            // Session & About Section
            Section(header: sectionHeader(YUStrings.Profile.sectionSession)) {
                HStack {
                    Label(YUStrings.Profile.ssoSession, systemImage: "lock.shield.fill")
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Spacer()
                    Text(YUStrings.Profile.sessionActive)
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.primaryEmerald)
                }

                // Preview QA State Switcher (for inspecting Loading/Error/Empty states effortlessly)
                HStack {
                    Label(YUStrings.Profile.previewStates, systemImage: "ladybug.fill")
                        .font(YUTheme.Typography.callout)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Spacer()
                    Picker("", selection: $state.demoRenderMode) {
                        ForEach(AppState.DemoRenderMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Button {
                    viewModel.showAboutSheet = true
                } label: {
                    HStack {
                        Label(YUStrings.Profile.aboutApp, systemImage: "info.circle.fill")
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(YUTheme.Colors.textTertiary)
                    }
                }
            }
            .listRowBackground(YUTheme.Colors.card)

            // Sign Out
            Section {
                Button(role: .destructive) {
                    viewModel.showSignOutConfirmation = true
                } label: {
                    HStack {
                        Spacer()
                        Label(YUStrings.Profile.signOut, systemImage: "rectangle.portrait.and.arrow.right")
                            .font(YUTheme.Typography.callout)
                        Spacer()
                    }
                }
            }
            .listRowBackground(YUTheme.Colors.card)
            .listRowSeparator(.hidden)

            // Bottom spacer so last row clears the Floating Tab Bar
            Section {
                Color.clear
                    .frame(height: 82)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Profile.title)
        .navigationBarTitleDisplayMode(.large)
        .confirmationDialog(YUStrings.Profile.signOut, isPresented: $viewModel.showSignOutConfirmation, titleVisibility: .visible) {
            Button(YUStrings.Profile.signOut, role: .destructive) {
                YUHaptics.warning()
                appState.signOut()
            }
            Button(YUStrings.Profile.cancel, role: .cancel) {}
        } message: {
            Text(YUStrings.Profile.signOutConfirm)
        }
        .sheet(isPresented: $viewModel.showAboutSheet) {
            aboutSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(YUTheme.Typography.caption)
            .foregroundStyle(YUTheme.Colors.textSecondary)
    }

    private func groupedInfoRow(icon: String, label: String, value: String, isLTR: Bool = false) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(YUTheme.Colors.emeraldText)
                .frame(width: 24)
            Text(label)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(YUTheme.Colors.textPrimary)
            Spacer(minLength: 10)
            Text(value)
                .font(YUTheme.Typography.caption)
                .foregroundStyle(YUTheme.Colors.textSecondary)
                .multilineTextAlignment(.trailing)
                .environment(\.layoutDirection, isLTR ? .leftToRight : .rightToLeft)
                .tabularNumbers()
        }
    }

    private var aboutSheet: some View {
        NavigationStack {
            VStack(spacing: YUTheme.Spacing.md) {
                YULogoBadge(size: 72)
                Text(YUStrings.App.name)
                    .font(YUTheme.Typography.titleLarge)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                Text(YUStrings.App.versionLabel)
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.textSecondary)

                VStack(spacing: 10) {
                    groupedInfoRow(icon: "app.badge", label: YUStrings.App.bundleIDLabel, value: "jo.edu.yu.studentportal")
                    Divider().overlay(YUTheme.Colors.separator)
                    groupedInfoRow(icon: "server.rack", label: "مصدر البيانات", value: appState.dataService.isMockMode ? "MockYUService (تجريبي)" : "LiveYUService")
                }
                .yuCard()

                Spacer()
            }
            .padding(YUTheme.Spacing.lg)
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Profile.aboutApp)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { viewModel.showAboutSheet = false }
                }
            }
        }
    }
}
