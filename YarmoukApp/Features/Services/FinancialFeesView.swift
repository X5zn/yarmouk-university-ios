import SwiftUI

struct FinancialFeesView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                if let fin = appState.financialSummary {
                    // Summary Hero
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(YUStrings.Services.balanceDue)
                                    .font(YUTheme.Typography.caption)
                                    .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                                Text(YUFormatters.currencyJOD(fin.balanceDueJOD))
                                    .font(YUTheme.Typography.metricLarge)
                                    .foregroundStyle(.white)
                                    .tabularNumbers()
                            }
                            Spacer()
                            if fin.balanceDueJOD == 0 {
                                YUStatusPill(text: YUStrings.Services.paidUp, icon: "checkmark.seal.fill", style: .whiteOnDark)
                            }
                        }

                        Divider().overlay(Color.white.opacity(0.14))

                        HStack(spacing: 10) {
                            miniTile("مجموع الرسوم", YUFormatters.currencyJOD(fin.totalTermFeesJOD))
                            miniTile("المدفوع", YUFormatters.currencyJOD(fin.paidAmountJOD))
                            miniTile("المنحة", YUFormatters.currencyJOD(fin.scholarshipJOD))
                        }
                    }
                    .yuHeroCard()

                    VStack(spacing: 12) {
                        ForEach(fin.items) { item in
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(item.status == .credited ? YUTheme.Colors.heritageGoldBg : YUTheme.Colors.emeraldSoft)
                                        .frame(width: 42, height: 42)
                                    Image(systemName: item.status == .credited ? "award.fill" : "receipt.fill")
                                        .foregroundStyle(item.status == .credited ? YUTheme.Colors.heritageGold : YUTheme.Colors.primaryEmerald)
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.title)
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Text("\(item.dateLabel)\(item.receiptNumber != nil ? " · وصل \(item.receiptNumber!)" : "")")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 3) {
                                    Text(YUFormatters.currencyJOD(item.amountJOD))
                                        .font(YUTheme.Typography.captionSmall)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                        .tabularNumbers()
                                    YUStatusPill(text: item.status.label, style: item.status == .credited ? .goldHonor : (item.status == .paid ? .emeraldSoft : .danger))
                                }
                            }
                            .yuCard(cornerRadius: 18, padding: 14)
                        }
                    }
                }
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .navigationTitle(YUStrings.Services.fees)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func miniTile(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(YUTheme.Typography.micro)
                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
            Text(value)
                .font(YUTheme.Typography.captionSmall)
                .foregroundStyle(.white)
                .tabularNumbers()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
