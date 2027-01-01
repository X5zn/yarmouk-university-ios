import SwiftUI

// MARK: - «كم بدي بالفاينل؟» Interactive Target Final Exam Calculator
struct FinalScoreCalculatorView: View {
    var isPresentedAsSheet: Bool = true
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCourseId: String = ""
    @State private var earnedOutOf50: Double = 42.0
    @State private var targetTotal: Double = 84.0
    @State private var finalMax: Double = 50.0

    private var neededOnFinal: Double {
        max(0, targetTotal - earnedOutOf50)
    }

    private var isAchievable: Bool {
        targetTotal - earnedOutOf50 <= finalMax
    }

    private var statusMessage: String {
        let raw = targetTotal - earnedOutOf50
        if raw <= 0 {
            return "لقد وصلت للدرجة المستهدفة من أعمال الفصل"
        } else if raw <= finalMax * 0.55 {
            return "الهدف مريح جداً بالمراجعة المنتظمة"
        } else if raw <= finalMax * 0.85 {
            return "هدف واقعي وممكن تحقيقه"
        } else if raw <= finalMax {
            return "يتطلب تركيزاً عالياً في الامتحان النهائي"
        } else {
            return "فوق الحد المتاح (\(Int(finalMax))) — جرّب هدفاً أقل أو احسب مع البونص"
        }
    }

    private let targets: [(String, Double)] = [
        ("مقبول 60", 60), ("جيد 70", 70), ("جيد جداً 80", 80), ("امتياز 84", 84), ("ممتاز 90", 90)
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.md) {
                    // Result Hero
                    VStack(spacing: 10) {
                        YUStatusPill(
                            text: isAchievable ? "النتيجة المطلوبة" : "يتجاوز العلامة النهائية",
                            style: isAchievable ? .glowingEmerald : .danger
                        )
                        Text(String(format: "%.1f", targetTotal - earnedOutOf50 > 0 ? targetTotal - earnedOutOf50 : 0))
                            .font(YUTheme.Typography.font(.bold, size: 50, tabular: true))
                            .foregroundStyle(.white)
                        Text("من \(Int(finalMax)) في الامتحان النهائي")
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                        Text(statusMessage)
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(Color.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .yuHeroCard()

                    // Pre-fill from Enrolled Course
                    VStack(alignment: .leading, spacing: 10) {
                        Text("اختر مادة لتعبئة علاماتك تلقائياً")
                            .font(YUTheme.Typography.callout)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(appState.courses) { course in
                                    let active = selectedCourseId == course.id
                                    Button {
                                        YUHaptics.selection()
                                        selectedCourseId = course.id
                                        let g = course.gradeBreakdown
                                        earnedOutOf50 = (g.firstExamScore ?? 0) + (g.secondExamScore ?? 0) + (g.courseworkScore ?? 0)
                                        finalMax = g.finalExamMax
                                    } label: {
                                        Text(course.code)
                                            .font(YUTheme.Typography.captionSmall)
                                            .foregroundStyle(active ? .white : YUTheme.Colors.textPrimary)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(active ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.cardSecondary, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .yuCard()

                    // Earned Marks Slider
                    VStack(spacing: 10) {
                        HStack {
                            Text("مجموع علاماتك قبل الفاينل")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Spacer()
                            Text("\(String(format: "%.1f", earnedOutOf50)) / \(Int(100 - finalMax))")
                                .font(YUTheme.Typography.metricSmall)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                                .environment(\.layoutDirection, .leftToRight)
                        }
                        Slider(value: $earnedOutOf50, in: 0...(100 - finalMax), step: 0.5)
                            .tint(YUTheme.Colors.primaryEmerald)
                    }
                    .yuCard()

                    // Target Chips + Slider
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("العلامة اللي بدك تجيبها")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Spacer()
                            Text("\(Int(targetTotal))%")
                                .font(YUTheme.Typography.metricSmall)
                                .foregroundStyle(targetTotal >= 84 ? YUTheme.Colors.heritageGoldText : YUTheme.Colors.emeraldText)
                                .tabularNumbers()
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(targets, id: \.1) { label, val in
                                    Button {
                                        YUHaptics.selection()
                                        targetTotal = val
                                    } label: {
                                        Text(label)
                                            .font(YUTheme.Typography.captionSmall)
                                            .foregroundStyle(targetTotal == val ? .white : YUTheme.Colors.textSecondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(targetTotal == val ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.cardSecondary, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Slider(value: $targetTotal, in: 50...100, step: 1)
                            .tint(targetTotal >= 84 ? YUTheme.Colors.heritageGold : YUTheme.Colors.primaryEmerald)
                    }
                    .yuCard()
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.finalCalcTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isPresentedAsSheet {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(YUStrings.Courses.close) { dismiss() }
                    }
                }
            }
        }
    }
}
