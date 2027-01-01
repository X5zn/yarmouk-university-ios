import SwiftUI

// MARK: - Tab 2: الجدول (Exact Video Match: 6-day bar w/ dots, Empty Sat state, SIS sync card, Weekly view)
struct ScheduleView: View {
    @Environment(AppState.self) private var appState
    @State private var mode: Mode = .day
    @State private var selectedWeekday: Int = 7 // Saturday = 7 (or today)
    @State private var selectedBuilding: CampusBuilding?
    @State private var selectedRoomTitle: String = ""

    enum Mode: String, CaseIterable, Identifiable {
        case day = "يومي"
        case week = "الأسبوع"
        var id: String { rawValue }
    }

    // Exact 6 university days from video: سبت · أحد · اثنين · ثلاثاء · أربعاء · خميس
    private let sixDays: [(Int, String)] = [
        (7, "سبت"), (1, "أحد"), (2, "اثنين"), (3, "ثلاثاء"), (4, "أربعاء"), (5, "خميس")
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: YUTheme.Spacing.md) {
                // Header
                HStack {
                    Text(YUStrings.Tabs.schedule)
                        .font(YUTheme.Typography.displayMed)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Spacer()
                }

                // Green Status Card w/ Sun icon + inner next lecture pill
                statusHeaderCard

                // Segmented Toggle: يومي / الأسبوع
                Picker("العرض", selection: $mode) {
                    ForEach(Mode.allCases) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)

                if mode == .day {
                    dailyView
                } else {
                    weeklyView
                }

                // SIS Sync Card (Exact from video!)
                Button {
                    YUHaptics.light()
                    Task { await appState.syncScheduleFromSIS() }
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(YUTheme.Colors.emeraldSoft)
                                .frame(width: 42, height: 42)
                            if appState.isSyncingSIS {
                                ProgressView().tint(YUTheme.Colors.emeraldText)
                            } else {
                                Image(systemName: "arrow.triangle.2.circlepath")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(YUTheme.Colors.emeraldText)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(YUStrings.Companion.syncFromSIS)
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Text(YUStrings.Companion.syncFromSISSub)
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }
                        Spacer()
                    }
                    .yuCard(cornerRadius: 20, padding: 14)
                }
                .buttonStyle(YUScaleButtonStyle())
                .disabled(appState.isSyncingSIS)
            }
            .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
            .padding(.top, YUTheme.Spacing.sm)
            .padding(.bottom, YUTheme.Spacing.floatingBarClearance)
        }
        .background(YUTheme.Colors.canvas.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            let today = Calendar.current.component(.weekday, from: .now)
            selectedWeekday = sixDays.map(\.0).contains(today) ? today : 1
        }
        .sheet(item: $selectedBuilding) { building in
            BuildingInfoSheet(roomTitle: selectedRoomTitle, building: building)
                .presentationDetents([.medium, .large])
                .presentationCornerRadius(YUTheme.Radii.sheet)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private var statusHeaderCard: some View {
        let todayCount = appState.todayLectures().count
        let hero = appState.heroLecture()?.0

        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(YUFormatters.arabicDayHeader(for: .now))
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(.white)
                    Text(todayCount == 0 ? "ما عندك محاضرات اليوم" : "عندك \(YUFormatters.lectureCountLabel(todayCount)) اليوم")
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                }
                Spacer()
                Image(systemName: "sun.max.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(YUTheme.Colors.emeraldText)
            }

            if let hero {
                HStack(spacing: 8) {
                    Image(systemName: "clock")
                        .font(.system(size: 13))
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("الجاية: \(hero.courseTitle)")
                            .font(YUTheme.Typography.captionSmall)
                            .foregroundStyle(.white)
                        Text("\(YUFormatters.arabicWeekdayName(hero.weekday)) \(hero.startTimeText) · \(hero.roomCode)")
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.textOnDarkSub)
                    }
                    Spacer()
                }
                .padding(11)
                .background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .yuHeroCard(cornerRadius: YUTheme.Radii.card, padding: 16)
    }

    private var dailyView: some View {
        let lectures = appState.lectures(forWeekday: selectedWeekday)
        let dayName = YUFormatters.arabicWeekdayName(selectedWeekday)

        return VStack(spacing: 14) {
            // 6-Day Selector Bar with Dots beneath
            HStack(spacing: 6) {
                ForEach(sixDays, id: \.0) { dayNum, label in
                    let isSelected = selectedWeekday == dayNum
                    let count = appState.lectures(forWeekday: dayNum).count
                    Button {
                        YUHaptics.selection()
                        withAnimation(YUTheme.Motion.tabSpring) { selectedWeekday = dayNum }
                    } label: {
                        VStack(spacing: 5) {
                            Text(label)
                                .font(YUTheme.Typography.micro)
                                .lineLimit(1)
                            HStack(spacing: 2.5) {
                                ForEach(0..<min(4, count), id: \.self) { _ in
                                    Circle()
                                        .fill(isSelected ? Color.white : YUTheme.Colors.emeraldText)
                                        .frame(width: 4, height: 4)
                                }
                            }
                            .frame(height: 5)
                        }
                        .foregroundStyle(isSelected ? .white : YUTheme.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            isSelected ? YUTheme.Colors.primaryEmerald : YUTheme.Colors.card,
                            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(isSelected ? .clear : YUTheme.Colors.border, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            if lectures.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    Text("يوم \(dayName) فاضي")
                        .font(YUTheme.Typography.title)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text(YUStrings.Companion.freeDayRelax)
                        .font(YUTheme.Typography.subheadline)
                        .foregroundStyle(YUTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .yuCard(cornerRadius: 22, padding: 18)
            } else {
                ForEach(lectures) { slot in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(slot.startTimeText)
                                .font(YUTheme.Typography.timeRow)
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                            Text(slot.endTimeText)
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                        .frame(width: 62, alignment: .leading)

                        RoundedRectangle(cornerRadius: 3)
                            .fill(YUTheme.Colors.primaryEmerald)
                            .frame(width: 3.5, height: 42)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(slot.courseTitle)
                                .font(YUTheme.Typography.callout)
                                .foregroundStyle(YUTheme.Colors.textPrimary)
                            Text("\(slot.professorName) · \(slot.roomCode)")
                                .font(YUTheme.Typography.micro)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                        }

                        Spacer()

                        Button {
                            if let b = appState.building(for: slot.buildingId) {
                                selectedRoomTitle = slot.roomCode
                                selectedBuilding = b
                            }
                        } label: {
                            Image(systemName: "map.fill")
                                .font(.system(size: 13))
                                .foregroundStyle(YUTheme.Colors.emeraldText)
                                .padding(8)
                                .background(YUTheme.Colors.emeraldSoft, in: Circle())
                        }
                    }
                    .yuCard(cornerRadius: 18, padding: 13)
                }
            }
        }
    }

    private var weeklyView: some View {
        VStack(spacing: 10) {
            ForEach(sixDays, id: \.0) { dayNum, label in
                let slots = appState.lectures(forWeekday: dayNum)
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(label)
                            .font(YUTheme.Typography.headline)
                            .foregroundStyle(YUTheme.Colors.textPrimary)
                        Text("\(slots.count)")
                            .font(YUTheme.Typography.captionSmall)
                            .foregroundStyle(YUTheme.Colors.textTertiary)
                            .tabularNumbers()
                        Spacer()
                        if slots.isEmpty {
                            Text("فاضي")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                    }

                    ForEach(slots) { slot in
                        HStack(spacing: 10) {
                            RoundedRectangle(cornerRadius: 2)
                                .fill(YUTheme.Colors.emeraldText)
                                .frame(width: 3, height: 32)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(slot.courseTitle)
                                    .font(YUTheme.Typography.callout)
                                    .foregroundStyle(YUTheme.Colors.textPrimary)
                                HStack(spacing: 6) {
                                    Text("\(slot.startTimeText) · \(slot.roomCode)")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                    if slot.isLab {
                                        Text("Teams")
                                            .font(YUTheme.Typography.micro)
                                            .foregroundStyle(YUTheme.Colors.teamsPurple)
                                    }
                                }
                            }
                            Spacer()
                        }
                        .padding(10)
                        .background(YUTheme.Colors.cardSecondary.opacity(0.65), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .yuCard(cornerRadius: 20, padding: 14)
            }
        }
    }
}
