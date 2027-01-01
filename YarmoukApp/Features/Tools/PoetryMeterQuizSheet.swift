import SwiftUI

// MARK: - «بيت اليوم واختبار البحور» Interactive Arabic Poetry Meter Quiz Sheet
struct PoetryMeterQuizSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentIndex: Int = 0
    @State private var selectedOption: String? = nil
    @State private var score: Int = 0
    @State private var answeredCount: Int = 0

    private var verse: PoetryVerse {
        PoetryVerse.library[currentIndex % PoetryVerse.library.count]
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: YUTheme.Spacing.md) {
                    // Score Strip
                    HStack {
                        YUStatusPill(text: "النتيجة: \(score) / \(answeredCount)", style: .goldHonor)
                        Spacer()
                        Text("بيت \(currentIndex + 1) من \(PoetryVerse.library.count)")
                            .font(YUTheme.Typography.caption)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                            .tabularNumbers()
                    }

                    // Verse Display Card
                    VStack(spacing: 14) {
                        HStack {
                            Text(YUStrings.Companion.verseTitle)
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                            Spacer()
                            Text(verse.poet)
                                .font(YUTheme.Typography.captionSmall)
                                .foregroundStyle(YUTheme.Colors.heritageGold)
                        }

                        VStack(spacing: 10) {
                            Text(verse.firstHemistich)
                                .font(YUTheme.Typography.title)
                                .foregroundStyle(.white)
                            Text(verse.secondHemistich)
                                .font(YUTheme.Typography.title)
                                .foregroundStyle(.white)
                        }
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 10)
                    }
                    .frame(maxWidth: .infinity)
                    .yuHeroCard()

                    // Meter Options
                    VStack(alignment: .leading, spacing: 10) {
                        Text("شو بحر هاض البيت؟")
                            .font(YUTheme.Typography.headline)
                            .foregroundStyle(YUTheme.Colors.textPrimary)

                        ForEach(verse.options, id: \.self) { option in
                            let isChosen = selectedOption == option
                            let isCorrect = option == verse.correctMeter
                            let showResult = selectedOption != nil

                            let bg: Color = {
                                guard showResult else { return YUTheme.Colors.card }
                                if isCorrect { return YUTheme.Colors.emeraldSoft }
                                if isChosen && !isCorrect { return YUTheme.Colors.dangerBg }
                                return YUTheme.Colors.card
                            }()

                            let border: Color = {
                                guard showResult else { return YUTheme.Colors.border }
                                if isCorrect { return YUTheme.Colors.emeraldText }
                                if isChosen && !isCorrect { return YUTheme.Colors.danger }
                                return YUTheme.Colors.border
                            }()

                            Button {
                                guard selectedOption == nil else { return }
                                selectedOption = option
                                answeredCount += 1
                                if isCorrect {
                                    score += 1
                                    YUHaptics.success()
                                } else {
                                    YUHaptics.error()
                                }
                            } label: {
                                HStack {
                                    Text(option)
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Spacer()
                                    if showResult && isCorrect {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(YUTheme.Colors.emeraldText)
                                    } else if showResult && isChosen && !isCorrect {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(YUTheme.Colors.danger)
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                                .background(bg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(border, lineWidth: 1.2))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Explanation + Next Verse
                    if selectedOption != nil {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("التفعيلات: \(verse.tafaEel)")
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                            Text(verse.eraAndNote)
                                .font(YUTheme.Typography.subheadline)
                                .foregroundStyle(YUTheme.Colors.textSecondary)

                            Button {
                                YUHaptics.selection()
                                withAnimation {
                                    currentIndex = (currentIndex + 1) % PoetryVerse.library.count
                                    selectedOption = nil
                                }
                            } label: {
                                Text("البيت التالي ←")
                                    .font(YUTheme.Typography.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 13)
                                    .background(YUTheme.Gradients.emeraldCard, in: Capsule())
                            }
                            .padding(.top, 6)
                        }
                        .yuCard()
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.verseAndQuiz)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}
