import SwiftUI

// MARK: - Add & Manage Custom Exams Sheet (+ button from Video)
struct AddExamSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCourseId: String = ""
    @State private var examLabel: String = "ثاني"
    @State private var examDate: Date = Calendar.current.date(byAdding: .day, value: 5, to: .now) ?? .now
    @State private var roomCode: String = ""

    private let examTypes = ["أول", "ثاني", "كويز", "عملي", "نهائي"]

    var body: some View {
        NavigationStack {
            Form {
                Section("تفاصيل الامتحان") {
                    Picker("المادة", selection: $selectedCourseId) {
                        ForEach(appState.courses) { course in
                            Text("\(course.code) · \(course.title)").tag(course.id)
                        }
                    }

                    Picker("نوع الامتحان", selection: $examLabel) {
                        ForEach(examTypes, id: \.self) { t in
                            Text(t).tag(t)
                        }
                    }

                    DatePicker("التاريخ والوقت", selection: $examDate, in: Date.now..., displayedComponents: [.date, .hourAndMinute])

                    TextField("القاعة (اختياري)", text: $roomCode)
                }
                .listRowBackground(YUTheme.Colors.card)

                if !appState.customExams.isEmpty {
                    Section("الامتحانات التي أضفتها") {
                        ForEach(appState.customExams) { ex in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(ex.courseTitle) · \(ex.examLabel)")
                                        .font(YUTheme.Typography.callout)
                                        .foregroundStyle(YUTheme.Colors.textPrimary)
                                    Text("\(YUFormatters.arabicShortDate(for: ex.date)) · \(ex.startTimeText) · \(ex.roomCode)")
                                        .font(YUTheme.Typography.micro)
                                        .foregroundStyle(YUTheme.Colors.textSecondary)
                                }
                                Spacer()
                                YUStatusPill(text: YUFormatters.daysCountdownText(days: ex.daysRemaining), style: .emeraldSoft)
                            }
                        }
                        .onDelete { idx in
                            idx.forEach { appState.deleteCustomExam(id: appState.customExams[$0].id) }
                        }
                    }
                    .listRowBackground(YUTheme.Colors.card)
                }

                Section {
                    Button {
                        guard let course = appState.courses.first(where: { $0.id == selectedCourseId }) ?? appState.courses.first else { return }
                        appState.addCustomExam(
                            courseCode: course.code,
                            courseTitle: course.title,
                            examLabel: examLabel,
                            date: examDate,
                            roomCode: roomCode.isEmpty ? course.roomCode : roomCode
                        )
                        YUHaptics.success()
                        dismiss()
                    } label: {
                        HStack {
                            Spacer()
                            Text("حفظ الامتحان وتفعيل التذكير")
                                .font(YUTheme.Typography.headline)
                                .foregroundStyle(.white)
                            Spacer()
                        }
                        .padding(.vertical, 6)
                    }
                    .listRowBackground(YUTheme.Colors.primaryEmerald)
                }
            }
            .scrollContentBackground(.hidden)
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("إضافة امتحان")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
            .onAppear {
                if selectedCourseId.isEmpty, let first = appState.courses.first {
                    selectedCourseId = first.id
                    roomCode = first.roomCode
                }
            }
        }
    }
}
