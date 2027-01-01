import SwiftUI

// MARK: - Official University-Wide SSO & Native SMS AutoFill 2FA Login Screen
// Designed for all Yarmouk University students across all faculties.
// Supports native iOS `.textContentType(.oneTimeCode)` SMS AutoFill directly above the keyboard.

struct LoginView: View {
    @Environment(AppState.self) private var appState
    @State private var viewModel = AuthViewModel()
    @FocusState private var focusedField: Field?

    enum Field {
        case studentID, password, otp
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.lg) {
                heroHeader

                VStack(spacing: YUTheme.Spacing.md) {
                    switch viewModel.step {
                    case .credentials:
                        credentialsStepView
                    case .otpVerification(let challengeID, let maskedPhone):
                        otpStepView(challengeID: challengeID, maskedPhone: maskedPhone)
                    }
                }
                .yuCard(cornerRadius: YUTheme.Radii.hero, padding: YUTheme.Spacing.lg)

                // Reassuring Official Privacy Line
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lock.shield")
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                        .font(.system(size: 16))
                        .padding(.top, 1)
                    Text(YUStrings.Auth.keychainNotice)
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 6)
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, 42)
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
        VStack(spacing: YUTheme.Spacing.sm) {
            YULogoBadge(size: 86)
                .padding(.bottom, 2)

            Text(YUStrings.App.name)
                .font(YUTheme.Typography.displayMed)
                .foregroundStyle(YUTheme.Colors.textPrimary)

            Text("البوابة الجامعية للطلبة")
                .font(YUTheme.Typography.subheadline)
                .foregroundStyle(YUTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var credentialsStepView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(YUStrings.Auth.studentIDLabel)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(YUTheme.Colors.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: "person.text.rectangle")
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                TextField(YUStrings.Auth.studentIDHint, text: $viewModel.studentID)
                    .keyboardType(.numberPad)
                    .textContentType(.username)
                    .font(YUTheme.Typography.bodyMedium)
                    .tabularNumbers()
                    .focused($focusedField, equals: .studentID)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous)
                    .strokeBorder(focusedField == .studentID ? YUTheme.Colors.primaryEmerald : .clear, lineWidth: 1.2)
            )
        }

        VStack(alignment: .leading, spacing: 6) {
            Text(YUStrings.Auth.passwordLabel)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(YUTheme.Colors.textPrimary)

            HStack(spacing: 10) {
                Image(systemName: "lock")
                    .foregroundStyle(YUTheme.Colors.textSecondary)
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
                    Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous)
                    .strokeBorder(focusedField == .password ? YUTheme.Colors.primaryEmerald : .clear, lineWidth: 1.2)
            )
        }

        if let error = viewModel.errorMessage {
            errorBanner(error)
        }

        Button {
            focusedField = nil
            Task { await viewModel.signIn(using: appState) }
        } label: {
            HStack(spacing: 8) {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                    Text(YUStrings.Auth.signingIn)
                } else {
                    Text(YUStrings.Auth.signInButton)
                }
            }
            .font(YUTheme.Typography.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(YUTheme.Colors.primaryEmerald, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
        }
        .buttonStyle(YUScaleButtonStyle())
        .disabled(viewModel.isLoading)

        if appState.dataService.isMockMode {
            Button {
                YUHaptics.light()
                viewModel.fillDemoCredentials()
                Task { await viewModel.signIn(using: appState) }
            } label: {
                Text("استعراض التطبيق بحساب تجريبي")
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(YUTheme.Colors.emeraldSoft, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
            }
            .buttonStyle(YUScaleButtonStyle())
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

    private func otpStepView(challengeID: String, maskedPhone: String) -> some View {
        VStack(spacing: YUTheme.Spacing.md) {
            VStack(spacing: 6) {
                Image(systemName: "message.badge.filled.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                Text("رمز التحقق الثنائي")
                    .font(YUTheme.Typography.title)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                Text("تم إرسال رمز مكوّن من 6 أرقام إلى \(maskedPhone)")
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            // Native iOS One-Time Code AutoFill Field (works automatically for ALL students!)
            TextField("000000", text: $viewModel.otpCode)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .multilineTextAlignment(.center)
                .font(.system(size: 28, weight: .bold).monospacedDigit())
                .tracking(10)
                .padding(.vertical, 14)
                .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
                .focused($focusedField, equals: .otp)
                .environment(\.layoutDirection, .leftToRight)
                .onChange(of: viewModel.otpCode) { _, newValue in
                    let digits = newValue.filter(\.isNumber)
                    if digits.count > 6 {
                        viewModel.otpCode = String(digits.prefix(6))
                    } else if digits != newValue {
                        viewModel.otpCode = digits
                    }
                    if viewModel.otpCode.count == 6 {
                        Task { await viewModel.verifyOTP(challengeID: challengeID, using: appState) }
                    }
                }

            if let error = viewModel.errorMessage {
                errorBanner(error)
            }

            Button {
                Task { await viewModel.verifyOTP(challengeID: challengeID, using: appState) }
            } label: {
                HStack {
                    if viewModel.isLoading { ProgressView().tint(.white) }
                    Text("تأكيد الدخول")
                }
                .font(YUTheme.Typography.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(YUTheme.Colors.primaryEmerald, in: RoundedRectangle(cornerRadius: YUTheme.Radii.md, style: .continuous))
            }
            .buttonStyle(YUScaleButtonStyle())
            .disabled(viewModel.isLoading)

            Button {
                viewModel.backToCredentials()
            } label: {
                Text("تغيير الرقم الجامعي")
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.textSecondary)
            }
        }
        .onAppear { focusedField = .otp }
    }

    private func errorBanner(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(text).font(YUTheme.Typography.caption)
            Spacer()
        }
        .foregroundStyle(YUTheme.Colors.danger)
        .padding(12)
        .background(YUTheme.Colors.dangerBg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
