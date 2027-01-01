import SwiftUI

// MARK: - Quick Grades Overview, E-Learning Hub, Basic Info, Settings & Developer Feedback Sheets

struct GradesOverviewSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(appState.courses) { course in
                        Button {
                            dismiss()
                            appState.selectedCourseForDetail = course
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color(hex: course.accentHex))
                                    .frame(width: 4, height: 42)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(course.title)
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Text("\(course.code) · \(String(format: "%.1f", course.gradeBreakdown.earnedSoFar)) / \(Int(course.gradeBreakdown.gradedMaxSoFar)) مرصودة")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                        .environment(\.layoutDirection, .leftToRight)
                                }
                                Spacer()
                                YUStatusPill(
                                    text: YUFormatters.percentage(course.gradeBreakdown.projectedPercentage, decimals: 0),
                                    style: course.gradeBreakdown.projectedPercentage >= 84 ? .goldHonor : .emeraldSoft
                                )
                            }
                            .yuCard(cornerRadius: 18, padding: 14)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.qaGrades)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}

struct ELearningHubSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        YUStatusPill(text: "Moodle متصل", icon: "checkmark.seal.fill", style: .emeraldSoft)
                        Spacer()
                        Text("محدّث \(YUFormatters.arabicRelativeTimestamp(for: appState.eLearningLastSync))")
                            .font(YUTheme.Typography.micro)
                            .foregroundStyle(YUTheme.Colors.textSecondary)
                    }

                    Text("الواجبات القادمة")
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)

                    ForEach(appState.courses.flatMap { c in c.assignments.filter { $0.status != .submitted }.map { (c, $0) } }, id: \.1.id) { course, asn in
                        Button {
                            dismiss()
                            appState.selectedCourseForDetail = course
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(asn.title).font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
                                    Text("\(course.code) · \(YUFormatters.daysCountdownText(days: asn.daysRemaining))")
                                        .font(YUTheme.Typography.micro).foregroundStyle(YUTheme.Colors.textSecondary)
                                }
                                Spacer()
                                YUStatusPill(text: asn.status.label, style: asn.status == .overdue ? .danger : .warning)
                            }
                            .yuCard(cornerRadius: 16, padding: 14)
                        }
                        .buttonStyle(.plain)
                    }

                    Text("أحدث الإعلانات")
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                        .padding(.top, 4)

                    ForEach(appState.courses.flatMap { c in c.announcements.map { (c, $0) } }, id: \.1.id) { course, ann in
                        Button {
                            dismiss()
                            appState.selectedCourseForDetail = course
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(course.code).font(YUTheme.Typography.micro).foregroundStyle(YUTheme.Colors.emeraldText)
                                    Spacer()
                                    Text(YUFormatters.arabicRelativeTimestamp(for: ann.postedAt)).font(YUTheme.Typography.micro).foregroundStyle(YUTheme.Colors.textTertiary)
                                }
                                Text(ann.title).font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
                                Text(ann.body).font(YUTheme.Typography.caption).foregroundStyle(YUTheme.Colors.textSecondary).lineLimit(2)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .yuCard(cornerRadius: 16, padding: 14)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.vertical, YUTheme.Spacing.md)
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.qaELearning)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}

struct BasicInfoSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if let p = appState.profile {
                    Section("المعلومات الأساسية") {
                        row("الاسم الكامل", p.fullName)
                        row("الرقم الجامعي", p.id)
                        row("الكلية", p.faculty)
                        row("التخصص", p.major)
                        row("الخطة الدراسية", p.studyPlan)
                        row("المرشد الأكاديمي", p.advisorName)
                        row("نوع القبول", p.admissionType)
                        row("جهة الإنفاق", p.sponsor)
                        row("البريد الجامعي", p.email, isLTR: true)
                    }
                    .listRowBackground(YUTheme.Colors.card)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("المعلومات الأساسية")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }

    private func row(_ k: String, _ v: String, isLTR: Bool = false) -> some View {
        HStack {
            Text(k).font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
            Spacer()
            Text(v)
                .font(YUTheme.Typography.caption)
                .foregroundStyle(YUTheme.Colors.textSecondary)
                .environment(\.layoutDirection, isLTR ? .leftToRight : .rightToLeft)
                .tabularNumbers()
        }
    }
}

struct SettingsSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var state = appState

        NavigationStack {
            List {
                Section("المظهر") {
                    Picker(YUStrings.Profile.appearance, selection: $state.themePreference) {
                        ForEach(ThemePreference.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(YUTheme.Colors.card)

                Section("التنبيهات والمتابعة") {
                    Toggle("تنبيهات المحاضرات", isOn: $state.lectureRemindersEnabled)
                        .tint(YUTheme.Colors.primaryEmerald)

                    if state.lectureRemindersEnabled {
                        Picker("وقت التنبيه", selection: $state.reminderMinutesBefore) {
                            ForEach([5, 10, 15, 30], id: \.self) { m in
                                Text("قبل \(m) دقيقة").tag(m)
                            }
                        }
                    }

                    Toggle("سؤال «حضرت؟» بعد المحاضرة", isOn: $state.attendancePromptEnabled)
                        .tint(YUTheme.Colors.primaryEmerald)
                }
                .listRowBackground(YUTheme.Colors.card)

            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.settingsAndNotifs)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}

struct DeveloperFeedbackSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var note: String = ""
    @State private var sent: Bool = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("ملاحظتك تساعدنا نحسّن التطبيق")
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(YUTheme.Colors.textPrimary)
                    Text("لو صفحة من SIS طلعت مش مرتبة أو في ميزة بتحب نضيفها، اكتبها هون.")
                        .font(YUTheme.Typography.caption)
                        .foregroundStyle(YUTheme.Colors.textSecondary)

                    TextEditor(text: $note)
                        .frame(height: 130)
                        .padding(8)
                        .background(YUTheme.Colors.cardSecondary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .yuCard()

                if sent {
                    YUStatusPill(text: "تم إرسال ملاحظتك بنجاح، شكراً لك", icon: "checkmark.circle.fill", style: .emeraldSoft)
                }

                Button {
                    YUHaptics.success()
                    sent = true
                } label: {
                    Text("إرسال للمطور")
                        .font(YUTheme.Typography.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(YUTheme.Gradients.emeraldCard, in: Capsule())
                }
                Spacer()
            }
            .padding(YUTheme.Spacing.pageHorizontal)
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle(YUStrings.Companion.sendPageToDev)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
        }
    }
}
