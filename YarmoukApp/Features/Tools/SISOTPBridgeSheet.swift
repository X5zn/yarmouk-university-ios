import SwiftUI

// MARK: - Live SIS SMS OTP Relay Bridge & Automatic Sync Sheet
// Shows exact visual pipeline, lets student test/override their Google Apps Script URL,
// auto-polls for the 6-digit OTP, and flags the Shortcut whitespace bug cleanly!

struct SISOTPBridgeSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var relayURL: String = OTPRelayClient.defaultRelayURLString
    @State private var capturedDigits: String = ""
    @State private var statusText: String = "جاهز لاستقبال رمز التحقق (6 أرقام) تلقائياً"
    @State private var isPolling: Bool = false
    @State private var errorText: String?
    @State private var pollTask: Task<Void, Never>?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.md) {
                    // Hero OTP Live Display
                    VStack(spacing: 14) {
                        YUStatusPill(
                            text: isPolling ? "جارٍ الاستماع لجسر OTP..." : "جسر التحقق التلقائي نشط",
                            style: isPolling ? .glowingEmerald : .whiteOnDark,
                            showPulseDot: isPolling
                        )

                        // 6-Digit OTP Slots
                        HStack(spacing: 8) {
                            ForEach(0..<6, id: \.self) { index in
                                let char = index < capturedDigits.count
                                    ? String(capturedDigits[capturedDigits.index(capturedDigits.startIndex, offsetBy: index)])
                                    : "•"
                                Text(char)
                                    .font(YUTheme.Typography.font(.bold, size: 24, tabular: true))
                                    .foregroundStyle(index < capturedDigits.count ? YUTheme.Colors.emeraldText : Color.white.opacity(0.4))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 54)
                                    .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(index < capturedDigits.count ? YUTheme.Colors.emeraldText : Color.white.opacity(0.14), lineWidth: 1.2)
                                    )
                            }
                        }
                        .environment(\.layoutDirection, .leftToRight)

                        Text(statusText)
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                            .multilineTextAlignment(.center)
                    }
                    .yuHeroCard()

                    // Visual Pipeline Explanation
                    VStack(alignment: .leading, spacing: 10) {
                        Text("آلية العمل التلقائية")
                            .font(YUTheme.Typography.headline)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        pipelineRow("1", "وصول رسالة كود SIS للآيفون (6 أرقام)")
                        pipelineRow("2", "اختصار Apple Shortcuts يرسل الكود تلقائياً للجسر")
                        pipelineRow("3", "التطبيق يسحب الكود لحظياً ويحدّث جدولك وموادك وامتحاناتك")
                    }
                    .yuCard()

                    // Optional Automated Relay Setting
                    VStack(alignment: .leading, spacing: 8) {
                        Text("رابط التوجيه الآلي لرمز التحقق")
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                        TextField("https://...", text: $relayURL)
                            .font(YUTheme.Typography.micro)
                            .environment(\.layoutDirection, .leftToRight)
                            .padding(12)
                            .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .yuCard()

                    if let errorText {
                        Text(errorText)
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.danger)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(YUTheme.Colors.dangerBg, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    // Action Buttons
                    Button {
                        if isPolling {
                            pollTask?.cancel()
                            isPolling = false
                            statusText = "تم إيقاف الانتظار."
                        } else {
                            startPolling()
                        }
                    } label: {
                        HStack {
                            if isPolling {
                                ProgressView().tint(.white)
                                Text("إيقاف الانتظار")
                            } else {
                                Image(systemName: "bolt.shield.fill")
                                Text("سحب كود التحقق وتحديث SIS الآن")
                            }
                        }
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(YUTheme.Gradients.emeraldCard, in: Capsule())
                    }
                    .buttonStyle(YUScaleButtonStyle())

                    Text("ملاحظة أمان: لا يتم تسجيل أو حفظ أي رمز تحقق مؤقت على القرص أو في السجلات.")
                        .font(YUTheme.Typography.micro)
                        .foregroundStyle(YUTheme.Colors.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("التحقق التلقائي")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) {
                        pollTask?.cancel()
                        dismiss()
                    }
                }
            }
            .task {
                relayURL = await OTPRelayClient.shared.savedRelayURLString()
            }
            .onDisappear {
                pollTask?.cancel()
            }
        }
    }

    private func pipelineRow(_ num: String, _ text: String) -> some View {
        HStack(spacing: 10) {
            Text(num)
                .font(YUTheme.Typography.captionSmall)
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(YUTheme.Colors.primaryEmerald, in: Circle())
            Text(text)
                .font(YUTheme.Typography.caption)
                .foregroundStyle(YUTheme.Colors.textSecondary)
            Spacer()
        }
    }

    private func startPolling() {
        errorText = nil
        capturedDigits = ""
        isPolling = true
        statusText = "جارٍ التحقق من الجسر كل 2.5 ثانية..."
        YUHaptics.light()

        pollTask = Task {
            do {
                try await OTPRelayClient.shared.updateRelayURL(relayURL)
                let res = try await OTPRelayClient.shared.pollForOTP(timeoutSeconds: 75, intervalSeconds: 2.5) { attempt in
                    Task { @MainActor in
                        statusText = "محاولة #\(attempt) — بانتظار وصول كود من 6 أرقام..."
                    }
                }
                await MainActor.run {
                    capturedDigits = res.code
                    isPolling = false
                    statusText = "تم التحقق بنجاح، جارٍ تحديث البيانات..."
                    YUHaptics.success()
                }
                await appState.syncScheduleFromSIS()
            } catch is CancellationError {
                await MainActor.run { isPolling = false }
            } catch {
                await MainActor.run {
                    isPolling = false
                    errorText = error.localizedDescription
                    statusText = "لم يصل كود صالح بعد."
                    YUHaptics.warning()
                }
            }
        }
    }
}
