import SwiftUI

// MARK: - Luxury Digital University ID Bottom Sheet («بطاقتي الجامعية»)
// Automatically boosts screen brightness to 100% on open and restores it on dismiss.

struct DigitalIDSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var brightnessController = BrightnessController()

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.lg) {
                    if let profile = appState.profile {
                        // Luxury Emerald Yarmouk ID Card
                        VStack(spacing: YUTheme.Spacing.md) {
                            // Top Row: Emblem & Status
                            HStack {
                                HStack(spacing: 10) {
                                    YULogoBadge(size: 42, showSurfaceRing: true)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(YUStrings.App.name)
                                            .font(YUTheme.Typography.headline)
                                            .foregroundStyle(.white)
                                        Text("Yarmouk University")
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                                    }
                                }
                                Spacer()
                                YUStatusPill(text: YUStrings.DigitalID.activeStatus, icon: "checkmark.seal.fill", style: .whiteOnDark)
                            }

                            Divider().overlay(Color.white.opacity(0.16))

                            // Student Avatar + Primary Identity
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white.opacity(0.16))
                                        .frame(width: 68, height: 68)
                                        .overlay(
                                            Circle()
                                                .strokeBorder(YUTheme.Colors.heritageGold.opacity(0.65), lineWidth: 2)
                                        )
                                    Text(profile.initials)
                                        .font(YUTheme.Typography.titleLarge)
                                        .foregroundStyle(.white)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(profile.fullName)
                                        .font(YUTheme.Typography.title)
                                        .foregroundStyle(.white)
                                    Text(profile.major)
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(Color.white.opacity(0.9))
                                    Text(profile.faculty)
                                        .font(YUTheme.Typography.caption)
                                        .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                                        .lineLimit(2)
                                }
                                Spacer(minLength: 0)
                            }

                            // Details Grid
                            HStack(spacing: 10) {
                                idDetailTile(label: YUStrings.DigitalID.studentID, value: profile.id)
                                idDetailTile(label: YUStrings.DigitalID.academicYear, value: profile.currentYearLabel)
                            }

                            // Crisp White QR Code Card Section
                            VStack(spacing: 12) {
                                YUQRCodeView(payload: profile.qrPayload, size: 190)
                                    .padding(14)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .strokeBorder(YUTheme.Colors.border, lineWidth: 1)
                                    )

                                Text(YUStrings.DigitalID.scanCaption)
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.deepForest)
                                    .multilineTextAlignment(.center)

                                HStack(spacing: 6) {
                                    Text(YUStrings.DigitalID.validUntil)
                                        .font(YUTheme.Typography.captionSmall)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                    Text(profile.idValidUntil)
                                        .font(YUTheme.Typography.captionSmall)
                                        .foregroundStyle(YUTheme.Colors.primaryEmerald)
                                        .tabularNumbers()
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .padding(.horizontal, 16)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        }
                        .padding(20)
                        .background(
                            ZStack {
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .fill(YUTheme.Gradients.idCard)
                                // Subtle heritage watermark curve
                                Circle()
                                    .fill(YUTheme.Colors.heritageGold.opacity(0.10))
                                    .frame(width: 240, height: 240)
                                    .offset(x: -110, y: -180)
                                    .blur(radius: 18)
                            }
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .strokeBorder(YUTheme.Colors.heritageGold.opacity(0.32), lineWidth: 1.2)
                        )
                        .shadow(color: YUTheme.Colors.primaryEmerald.opacity(0.28), radius: 24, x: 0, y: 12)

                        // Auto Brightness Notice
                        HStack(spacing: 8) {
                            Image(systemName: "sun.max.fill")
                                .foregroundStyle(YUTheme.Colors.heritageGold)
                            Text(YUStrings.DigitalID.brightnessHint)
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(YUTheme.Colors.card, in: Capsule())
                        .overlay(Capsule().strokeBorder(YUTheme.Colors.border, lineWidth: 1))
                    } else {
                        YULoadingSkeletonView()
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.DigitalID.sheetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) {
                        dismiss()
                    }
                    .font(YUTheme.Typography.callout)
                }
            }
        }
        .onAppear {
            YUHaptics.medium()
            brightnessController.boostForScanning()
        }
        .onDisappear {
            brightnessController.restoreIfNeeded()
        }
    }

    private func idDetailTile(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(YUTheme.Typography.micro)
                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
            Text(value)
                .font(YUTheme.Typography.callout)
                .foregroundStyle(.white)
                .tabularNumbers()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.white.opacity(0.11), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
