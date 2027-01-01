import SwiftUI

// MARK: - Luxury Yarmouk University Unified SSO Login Screen
struct LoginView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.colorScheme) private var colorScheme
    @State private var viewModel = AuthViewModel()
    @FocusState private var focusedField: Field?

    enum Field {
        case studentID, password
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.lg) {
                // Hero Header Banner
                heroHeader

                // Sign-In Form Card
                VStack(spacing: YUTheme.Spacing.md) {
                    HStack {
                        YUStatusPill(text: YUStrings.Auth.ssoBadge, icon: "lock.shield.fill", style: .emeraldSoft)
                        Spacer()
                        if appState.dataService.isMockMode {
                            YUStatusPill(text: "حساب تجريبي", style: .muted)
                        }
                    }

                    // Student ID Field
                    VStack(alignment: .leading, spacing: 6) {
                        Text(YUStrings.Auth.studentIDLabel)
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        HStack(spacing: 10) {
                            Image(systemName: "person.text.rectangle.fill")
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            TextField(YUStrings.Auth.studentIDHint, text: $viewModel.studentID)
                                .keyboardType(.numberPad)
                                .textContentType(.username)
                                .font(YUTheme.Typography.bodyMedium)
                                .tabularNumbers()
                                .focused($focusedField, equals: .studentID)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous)
                                .strokeBorder(focusedField == .studentID ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.border, lineWidth: 1.2)
                        )
                    }

                    // Password Field
                    VStack(alignment: .leading, spacing: 6) {
                        Text(YUStrings.Auth.passwordLabel)
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        HStack(spacing: 10) {
                            Image(systemName: "key.fill")
                                .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            Group {
                                if viewModel.isPasswordVisible {
                                    TextField(YUStrings.Auth.passwordHint, text: $viewModel.password)
                                } else {
                                    SecureField(YUStrings.Auth.passwordHint, text: $viewModel.password)
                                }
                            }
                            .textContentType(.password)
                            .font(YUTheme.Typography.bodyMedium)
                            .focused($focusedField, equals: .password)

                            Button {
                                viewModel.isPasswordVisible.toggle()
                                YUHaptics.selection()
                            } label: {
                                Image(systemName: viewModel.isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                        .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous)
                                .strokeBorder(focusedField == .password ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.border, lineWidth: 1.2)
                        )
                    }

                    // Error Message
                    if let error = viewModel.errorMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                            Text(error)
                                .font(YUTheme.Typography.caption)
                            Spacer()
                        }
                        .foregroundStyle(YUTheme.Colors.danger)
                        .padding(12)
                        .background(YUTheme.Colors.dangerBg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    // Primary Sign-In CTA
                    Button {
                        focusedField = nil
                        Task { await viewModel.signIn(using: appState) }
                    } label: {
                        HStack(spacing: 10) {
                            if viewModel.isLoading {
                                ProgressView().tint(.white)
                                Text(YUStrings.Auth.signingIn)
                            } else {
                                Text(YUStrings.Auth.signInButton)
                                Image(systemName: "arrow.left")
                                    .font(.system(size: 14, weight: .bold))
                            }
                        }
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(YUTheme.Gradients.emeraldCard, in: RoundedRectangle(cornerRadius: YUTheme.Radii.pill, style: .continuous))
                        .shadow(color: YUTheme.Colors.primaryEmerald.opacity(0.32), radius: 14, x: 0, y: 6)
                    }
                    .buttonStyle(YUScaleButtonStyle())
                    .disabled(viewModel.isLoading)

                    // Quick Demo Fill (visible in Phase 1 mock mode)
                    if appState.dataService.isMockMode {
                        Button {
                            YUHaptics.light()
                            viewModel.fillDemoCredentials()
                            Task { await viewModel.signIn(using: appState) }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                Text(YUStrings.Auth.quickDemoFill)
                            }
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.primaryEmerald)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(YUTheme.Colors.emeraldSoft, in: Capsule())
                        }
                        .buttonStyle(YUScaleButtonStyle())
                    }

                    Button {
                        YUHaptics.light()
                        appState.showOTPBridgeSheet = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "lock.shield")
                            Text("إعداد رمز التحقق التلقائي")
                        }
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    }

                    Button {
                        viewModel.showForgotAlert = true
                    } label: {
                        Text(YUStrings.Auth.forgotPassword)
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }
                    .padding(.top, 2)
                }
                .yuCard(cornerRadius: YUTheme.Radii.hero, padding: YUTheme.Spacing.lg)

                // Keychain Security Notice
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(YUTheme.Colors.primaryEmerald)
                        .font(.system(size: 18))
                        .padding(.top, 2)
                    Text(YUStrings.Auth.keychainNotice)
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 6)

                // Light/Dark quick toggle for effortless review
                Picker(YUStrings.Profile.appearance, selection: Bindable(appState).themePreference) {
                    ForEach(ThemePreference.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.top, 4)
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, 36)
            .padding(.bottom, 32)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .onAppear {
            viewModel.prefillLastStudentID(appState.sessionManager.lastStudentID)
        }
        .alert(YUStrings.Auth.forgotPassword, isPresented: $viewModel.showForgotAlert) {
            Button("حسناً", role: .cancel) {}
        } message: {
            Text(YUStrings.Auth.forgotNote)
        }
    }

    private var heroHeader: some View {
        ZStack(alignment: .topLeading) {
            // Decorative emerald radial glow
            Circle()
                .fill(YUTheme.Colors.emeraldBright.opacity(0.22))
                .frame(width: 190, height: 190)
                .blur(radius: 40)
                .offset(x: -50, y: -40)

            VStack(spacing: YUTheme.Spacing.sm) {
                YULogoBadge(size: 82)
                    .padding(.bottom, 4)

                Text(YUStrings.App.name)
                    .font(YUTheme.Typography.displayMed)
                    .foregroundStyle(Color.white)

                Text(YUStrings.Auth.welcomeSubtitle)
                    .font(YUTheme.Typography.subheadline)
                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 28)
        }
        .yuHeroCard(cornerRadius: YUTheme.Radii.hero, padding: 12)
    }
}
