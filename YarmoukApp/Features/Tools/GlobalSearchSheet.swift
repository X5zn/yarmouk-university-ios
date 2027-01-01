import SwiftUI

// MARK: - Universal Spotlight Search Sheet (Upgraded Far-Left Floating Button)
struct GlobalSearchSheet: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var query: String = ""
    @FocusState private var isFocused: Bool

    private var trimmed: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var matchingCourses: [Course] {
        guard !trimmed.isEmpty else { return appState.courses }
        return appState.courses.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed) ||
            $0.code.localizedCaseInsensitiveContains(trimmed) ||
            $0.professorName.localizedCaseInsensitiveContains(trimmed) ||
            $0.roomCode.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private var matchingMaterials: [(Course, CourseMaterial)] {
        guard !trimmed.isEmpty else { return [] }
        return appState.courses.flatMap { course in
            course.materials
                .filter { $0.title.localizedCaseInsensitiveContains(trimmed) || $0.subtitle.localizedCaseInsensitiveContains(trimmed) }
                .map { (course, $0) }
        }
    }

    private var matchingAssignments: [(Course, CourseAssignment)] {
        guard !trimmed.isEmpty else { return [] }
        return appState.courses.flatMap { course in
            course.assignments
                .filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
                .map { (course, $0) }
        }
    }

    private var matchingBuildings: [CampusBuilding] {
        guard !trimmed.isEmpty else { return [] }
        return appState.buildings.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed) ||
            $0.code.localizedCaseInsensitiveContains(trimmed) ||
            $0.facultyName.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private var matchingPortals: [YUPortalLink] {
        guard !trimmed.isEmpty else { return [] }
        return YUPortalLink.all.filter {
            $0.title.localizedCaseInsensitiveContains(trimmed) ||
            $0.shortDomain.localizedCaseInsensitiveContains(trimmed) ||
            $0.subtitle.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(YUTheme.Colors.emeraldText)
                    TextField("ابحث عن مادة، دكتور، قاعة، ملف، أو أداة...", text: $query)
                        .font(YUTheme.Typography.body)
                        .focused($isFocused)
                    if !query.isEmpty {
                        Button { query = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(YUTheme.Colors.textTertiary)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(YUTheme.Colors.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(YUTheme.Colors.border, lineWidth: 1))
                .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                .padding(.top, 8)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 14) {
                        if trimmed.isEmpty {
                            // Quick tools shortcuts
                            Text("اختصارات سريعة")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)

                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                quickShortcut("بطاقتي QR", icon: "qrcode") {
                                    dismiss(); appState.showDigitalIDSheet = true
                                }
                                quickShortcut("كم بدي بالفاينل؟", icon: "function") {
                                    dismiss(); appState.showFinalCalculatorSheet = true
                                }
                                quickShortcut("حاسبة المعدل", icon: "slider.horizontal.3") {
                                    dismiss(); appState.showGPASimulatorSheet = true
                                }
                                quickShortcut("اختبار البحور", icon: "text.quote") {
                                    dismiss(); appState.showPoetryQuizSheet = true
                                }
                            }
                        }

                        if !matchingCourses.isEmpty {
                            Text("المواد")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            ForEach(matchingCourses) { course in
                                Button {
                                    YUHaptics.light()
                                    dismiss()
                                    appState.selectedCourseForDetail = course
                                } label: {
                                    HStack(spacing: 12) {
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(Color(hex: course.accentHex))
                                            .frame(width: 4, height: 36)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(course.title)
                                                .font(YUTheme.Typography.callout)
                                                .foregroundStyle(YUTheme.Colors.textPrimary)
                                            Text("\(course.professorName) · \(course.code) · \(course.roomCode)")
                                                .font(YUTheme.Typography.micro)
                                                .foregroundStyle(YUTheme.Colors.textSecondary)
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.left")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(YUTheme.Colors.textTertiary)
                                    }
                                    .yuCard(cornerRadius: 16, padding: 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if !matchingMaterials.isEmpty {
                            Text("الملفات والمحاضرات")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            ForEach(matchingMaterials, id: \.1.id) { course, mat in
                                Button {
                                    dismiss()
                                    appState.selectedCourseForDetail = course
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: mat.kind.iconName)
                                            .foregroundStyle(YUTheme.Colors.emeraldText)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(mat.title).font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
                                            Text("\(course.code) · \(mat.weekLabel)").font(YUTheme.Typography.micro).foregroundStyle(YUTheme.Colors.textSecondary)
                                        }
                                        Spacer()
                                    }
                                    .yuCard(cornerRadius: 16, padding: 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if !matchingAssignments.isEmpty {
                            Text("الواجبات")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            ForEach(matchingAssignments, id: \.1.id) { course, asn in
                                Button {
                                    dismiss()
                                    appState.selectedCourseForDetail = course
                                } label: {
                                    HStack {
                                        Image(systemName: "checklist").foregroundStyle(YUTheme.Colors.warning)
                                        Text(asn.title).font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
                                        Spacer()
                                        YUStatusPill(text: asn.status.label, style: asn.status == .submitted ? .emeraldSoft : .warning)
                                    }
                                    .yuCard(cornerRadius: 16, padding: 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if !matchingPortals.isEmpty {
                            Text("مواقع ومنصات اليرموك")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            ForEach(matchingPortals.prefix(6)) { portal in
                                Button {
                                    dismiss()
                                    appState.activeWebPortal = portal.webDestination
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: portal.iconName).foregroundStyle(YUTheme.Colors.emeraldText)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(portal.title).font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
                                            Text(portal.shortDomain).font(YUTheme.Typography.micro).foregroundStyle(YUTheme.Colors.textSecondary)
                                        }
                                        Spacer()
                                    }
                                    .yuCard(cornerRadius: 16, padding: 12)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        if !matchingBuildings.isEmpty {
                            Text("مباني الحرم")
                                .font(YUTheme.Typography.caption)
                                .foregroundStyle(YUTheme.Colors.textSecondary)
                            ForEach(matchingBuildings) { b in
                                HStack {
                                    Image(systemName: "mappin.and.ellipse").foregroundStyle(YUTheme.Colors.emeraldText)
                                    Text("\(b.name) · \(b.code)").font(YUTheme.Typography.callout).foregroundStyle(YUTheme.Colors.textPrimary)
                                    Spacer()
                                }
                                .yuCard(cornerRadius: 16, padding: 12)
                            }
                        }
                    }
                    .padding(.horizontal, YUTheme.Spacing.pageHorizontal)
                    .padding(.bottom, 28)
                }
            }
            .background(YUTheme.Colors.canvas.ignoresSafeArea())
            .navigationTitle("البحث الشامل")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(YUStrings.Courses.close) { dismiss() }
                }
            }
            .onAppear { isFocused = true }
        }
    }

    private func quickShortcut(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button {
            YUHaptics.light()
            action()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundStyle(YUTheme.Colors.emeraldText)
                Text(title)
                    .font(YUTheme.Typography.caption)
                    .foregroundStyle(YUTheme.Colors.textPrimary)
                    .lineLimit(1)
                Spacer()
            }
            .yuCard(cornerRadius: 14, padding: 12)
        }
        .buttonStyle(YUScaleButtonStyle())
    }
}
