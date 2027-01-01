import SwiftUI

// MARK: - REAL Official Yarmouk University Dual Portal Sign-In Screen
// Zero fake passwords! Zero mock student names!
// Authenticates directly against:
// 1. Oracle APEX SIS (`sis.yu.edu.jo/ords/r/sis/sis/login`) — real ID, password, and real SMS OTP
// 2. Moodle eLearning Microsoft 365 (`elearning.yu.edu.jo/auth/oidc/`) — real university email SSO

struct LoginView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.lg) {
                VStack(spacing: YUTheme.Spacing.sm) {
                    YULogoBadge(size: 88)
                        .padding(.bottom, 4)

                    Text(YUStrings.App.name)
                        .font(YUTheme.Typography.displayMed)
                        .foregroundStyle(YUTheme.Colors.textPrimary)

                    Text("سجّل دخولك بحسابك الجامعي الحقيقي لسحب جدولك وموادك وبياناتك مباشرة من خوادم الجامعة")
                        .font(YUTheme.Typography.subheadline)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                }
                .padding(.top, 36)

                VStack(spacing: 12) {
                    // Option 1: Real SIS Oracle APEX Sign-In
                    Button {
                        YUHaptics.medium()
                        appState.showSISRealLoginSheet = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: appState.sisConnected ? "checkmark.circle.fill" : "person.text.rectangle.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("تسجيل الدخول عبر نظام SIS")
                                    .font(YUTheme.Typography.headline)
                                Text("الجدول · المعدل · السجل الأكاديمي · القاعات")
                                    .font(YUTheme.Typography.micro)
                                    .opacity(0.85)
                            }
                            Spacer()
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(YUTheme.Colors.primaryEmerald, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .buttonStyle(YUScaleButtonStyle())

                    // Option 2: Real Moodle eLearning Microsoft 365 Sign-In
                    Button {
                        YUHaptics.medium()
                        appState.showELearningRealLoginSheet = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: appState.eLearningConnected ? "checkmark.circle.fill" : "graduationcap.fill")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("الدخول عبر الايليرنينغ (Microsoft 365)")
                                    .font(YUTheme.Typography.headline)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                Text("المواد المسجّلة · الواجبات · الإشعارات")
                                    .font(YUTheme.Typography.micro)
                                    .foregroundStyle(YUTheme.Colors.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 16)
                        .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))
                    }
                    .buttonStyle(YUScaleButtonStyle())
                }
                .padding(.top, 8)

                // Direct News Browsing (Real live yu.edu.jo Arabic news without login)
                Button {
                    YUHaptics.light()
                    appState.showPortalsDirectorySheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "globe")
                        Text("تصفّح مواقع وبوابات الجامعة")
                    }
                    .font(YUTheme.Typography.callout)
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                    .padding(.vertical, 10)
                }

                // Clear Privacy Assurance
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lock.shield")
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                        .font(.system(size: 16))
                        .padding(.top, 1)
                    Text("تُسجّل دخولك مباشرةً على صفحات جامعة اليرموك الرسمية داخل التطبيق. لا تُحفظ كلمة مرورك على الجهاز ولا تُرسل لأي خادم خارجي.")
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(14)
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 0.6))
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.bottom, 32)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
    }
}
