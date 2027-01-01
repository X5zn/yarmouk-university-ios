import Foundation

// MARK: - Rich, Authentic Yarmouk University Mock Data Provider (Phase 1)
// Mirrors real YU faculties (IT & CS), Al-Khwarizmi / Al-Maqdesi / Al-Hussein Library buildings,
// official percentage grading scale (84%+ = امتياز / لوحة الشرف), and Sund/Tue/Thu + Mon/Wed slot patterns.

final class MockYUService: UniversityDataService {
    let isMockMode: Bool = true

    func signIn(studentID: String, password: String) async throws -> AuthSession {
        try await Task.sleep(nanoseconds: 550_000_000)
        let trimmed = studentID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw YUNetworkError.invalidCredentials
        }
        return AuthSession(
            studentID: trimmed.count >= 6 ? trimmed : "2022901045",
            sisToken: "mock_sis_\(UUID().uuidString.prefix(12))",
            moodleToken: "mock_mdl_\(UUID().uuidString.prefix(12))",
            issuedAt: .now,
            expiresAt: Calendar.current.date(byAdding: .day, value: 30, to: .now) ?? .now.addingTimeInterval(86400 * 30),
            isMockSession: true
        )
    }

    func validateSession(_ session: AuthSession) async throws -> Bool {
        !session.isExpired
    }

    func fetchStudentProfile(session: AuthSession) async throws -> StudentProfile {
        try await Task.sleep(nanoseconds: 180_000_000)
        let sid = session.studentID
        return StudentProfile(
            id: sid,
            firstName: "أحمد",
            fullName: "أحمد خالد العلي",
            initials: "أخ",
            email: "\(sid)@ses.yu.edu.jo",
            faculty: "كلية تكنولوجيا المعلومات وعلوم الحاسوب",
            department: "قسم علوم الحاسوب",
            major: "علوم الحاسوب",
            degreeLevel: "بكالوريوس",
            studyPlan: "الخطة الدراسية 2022",
            advisorName: "د. محمد سامي الخصاونة",
            admissionType: "قبول موحّد (تنافس)",
            sponsor: "نفقة خاصة",
            currentYearNumber: 3,
            currentYearLabel: "السنة الثالثة",
            currentSemesterLabel: "الفصل الأول 2026/2027",
            cumulativeAverage: 86.4,
            completedHours: 96,
            requiredHours: 132,
            remainingHours: 36,
            registeredHoursThisTerm: 15,
            academicStanding: "امتياز",
            honorRollCount: 3,
            idValidUntil: "09 / 2027",
            qrPayload: "YU-ID|\(sid)|CS-2022|VALID:2027-09-30|SIG:9F4A2C81",
            yearlyProgress: [
                YearlyProgress(id: 1, yearNumber: 1, label: "السنة 1", completedHours: 33, targetHours: 33, status: .completed),
                YearlyProgress(id: 2, yearNumber: 2, label: "السنة 2", completedHours: 36, targetHours: 36, status: .completed),
                YearlyProgress(id: 3, yearNumber: 3, label: "السنة 3", completedHours: 27, targetHours: 33, status: .current),
                YearlyProgress(id: 4, yearNumber: 4, label: "السنة 4", completedHours: 0, targetHours: 30, status: .upcoming)
            ]
        )
    }

    func fetchEnrolledCourses(session: AuthSession) async throws -> [Course] {
        try await Task.sleep(nanoseconds: 220_000_000)
        let now = Date.now
        let cal = Calendar.current

        return [
            Course(
                id: "cs353",
                code: "CS 353",
                title: "تحليل وتصميم الخوارزميات",
                section: "شعبة 1",
                creditHours: 3,
                professorName: "د. عمر يوسف البطاينة",
                professorEmail: "omar.bataineh@yu.edu.jo",
                officeHours: "أحد · ثلاثاء 11:30 ص – 1:00 م",
                scheduleDaysLabel: "أحد · ثلاثاء · خميس",
                roomCode: "قاعة الحسين 105",
                buildingId: "khz",
                teamsDeepLink: "msteams://l/team/19%3Ayu_cs353%40thread.tacv2/conversations",
                teamsWebFallback: "https://teams.microsoft.com/l/channel/19%3Ayu_cs353%40thread.tacv2/General",
                accentHex: 0x006B3F,
                lectures: Self.makeSTT(idPrefix: "cs353", courseId: "cs353", code: "CS 353", title: "تحليل وتصميم الخوارزميات", prof: "د. عمر يوسف البطاينة", startH: 10, startM: 0, endH: 10, endM: 50, room: "قاعة الحسين 105", buildingName: "مبنى الخوارزمي", buildingId: "khz", faculty: "كلية تكنولوجيا المعلومات", isLab: false),
                materials: [
                    CourseMaterial(id: "m1", title: "مقدمة في التعقيد الزمني (Big-O)", subtitle: "شرح شامل مع أمثلة محلولة", weekLabel: "الأسبوع 1", kind: .slides, fileSizeText: "2.4 MB", uploadedAt: cal.date(byAdding: .day, value: -18, to: now)!, pageCount: 3, summaryBullets: ["مقارنة التعقيد الزمني: O(1), O(log n), O(n log n), O(n²).", "التحليل الرياضي للحلقات المتداخلة والعلاقات التكرارية.", "أمثلة تطبيقية على خوارزميات البحث والترتيب."], remoteURL: nil),
                    CourseMaterial(id: "m2", title: "استراتيجية فرّق تسد (Divide & Conquer)", subtitle: "Master Theorem وتحليل Merge Sort", weekLabel: "الأسبوع 3", kind: .pdf, fileSizeText: "3.1 MB", uploadedAt: cal.date(byAdding: .day, value: -7, to: now)!, pageCount: 4, summaryBullets: ["صياغة علاقات التكرار T(n) = aT(n/b) + f(n).", "الحالات الثلاث لنظرية الماستر مع تمارين امتحانات سابقة.", "مقارنة الأداء بين Merge Sort و Quick Sort."], remoteURL: nil),
                    CourseMaterial(id: "m3", title: "ورقة عمل: البرمجة الديناميكية", subtitle: "مسائل Knapsack و LCS للتدريب", weekLabel: "الأسبوع 5", kind: .worksheet, fileSizeText: "840 KB", uploadedAt: cal.date(byAdding: .day, value: -2, to: now)!, pageCount: 2, summaryBullets: ["الفرق بين Memoization و Tabulation.", "حل مسألة أطول تسلسل مشترك خطوة بخطوة.", "تمارين إضافية مطلوبة للمناقشة في المحاضرة القادمة."], remoteURL: nil)
                ],
                announcements: [
                    CourseAnnouncement(id: "a1", title: "تحديد موعد الكويز الثاني", body: "أعزائي الطلبة، سيُعقد الكويز الثاني يوم الثلاثاء القادم داخل قاعة الحسين 105 في أول 15 دقيقة من المحاضرة. يشمل موضوع Divide & Conquer فقط.", author: "د. عمر يوسف البطاينة", postedAt: cal.date(byAdding: .hour, value: -5, to: now)!, isRead: false, isPinned: true),
                    CourseAnnouncement(id: "a2", title: "ساعات مكتبية إضافية قبل الامتحان", body: "سأتواجد في مكتبي بمبنى الخوارزمي (طابق 3) يوم الأربعاء من الساعة 12:30 م حتى 2:30 م للإجابة عن استفساراتكم.", author: "د. عمر يوسف البطاينة", postedAt: cal.date(byAdding: .day, value: -3, to: now)!, isRead: true, isPinned: false)
                ],
                assignments: [
                    CourseAssignment(id: "as1", courseCode: "CS 353", title: "الواجب الثاني: تحليل خوارزمية Dijkstra", description: "تنفيذ خوارزمية أقصر مسار باستخدام Min-Heap مع مقارنة زمن التنفيذ على رسوم بيانية بأحجام مختلفة وإرفاق تقرير موجز بصيغة PDF.", dueDate: cal.date(byAdding: .day, value: 2, to: now)!, points: 10, earnedPoints: nil, status: .dueSoon, deliverableFormat: "ملف PDF + رابط GitHub"),
                    CourseAssignment(id: "as2", courseCode: "CS 353", title: "الواجب الأول: علاقات التكرار", description: "حل 6 مسائل على طريقة الشجرة ونظرية الماستر.", dueDate: cal.date(byAdding: .day, value: -10, to: now)!, points: 10, earnedPoints: 9.5, status: .submitted, deliverableFormat: "ملف PDF")
                ],
                gradeBreakdown: CourseGradeBreakdown(firstExamScore: 18.0, firstExamMax: 20, secondExamScore: 17.5, secondExamMax: 20, courseworkScore: 9.5, courseworkMax: 10, finalExamScore: nil, finalExamMax: 50)
            ),
            Course(
                id: "cis260",
                code: "CIS 260",
                title: "نظم قواعد البيانات",
                section: "شعبة 2",
                creditHours: 3,
                professorName: "د. ريم سالم الشرايعة",
                professorEmail: "reem.shraiah@yu.edu.jo",
                officeHours: "اثنين · أربعاء 1:00 م – 2:30 م",
                scheduleDaysLabel: "أحد · ثلاثاء · خميس",
                roomCode: "الخوارزمي 208",
                buildingId: "khz",
                teamsDeepLink: "msteams://l/team/19%3Ayu_cis260%40thread.tacv2/conversations",
                teamsWebFallback: "https://teams.microsoft.com/l/channel/19%3Ayu_cis260%40thread.tacv2/General",
                accentHex: 0x1D6F8A,
                lectures: Self.makeSTT(idPrefix: "cis260", courseId: "cis260", code: "CIS 260", title: "نظم قواعد البيانات", prof: "د. ريم سالم الشرايعة", startH: 8, startM: 30, endH: 9, endM: 20, room: "الخوارزمي 208", buildingName: "مبنى الخوارزمي", buildingId: "khz", faculty: "كلية تكنولوجيا المعلومات", isLab: false),
                materials: [
                    CourseMaterial(id: "m4", title: "التصميم المفاهيمي (ER / EER Diagrams)", subtitle: "تحويل المخطط إلى جداول علائقية", weekLabel: "الأسبوع 2", kind: .pdf, fileSizeText: "1.9 MB", uploadedAt: cal.date(byAdding: .day, value: -12, to: now)!, pageCount: 3, summaryBullets: ["الكيانات القوية والضعيفة والعلاقات متعددة الأطراف.", "قواعد التحويل من EER إلى Relational Schema.", "تحديد المفاتيح الأساسية والأجنبية بدقة."], remoteURL: nil),
                    CourseMaterial(id: "m5", title: "التطبيع Normalization (1NF–BCNF)", subtitle: "أمثلة عملية لتجنب التكرار", weekLabel: "الأسبوع 4", kind: .slides, fileSizeText: "2.8 MB", uploadedAt: cal.date(byAdding: .day, value: -4, to: now)!, pageCount: 3, summaryBullets: ["الاعتمادات الوظيفية وإغلاق السمات.", "إزالة الاعتماد الجزئي والمتعدي للوصول إلى 3NF.", "حالات BCNF الخاصة في قواعد البيانات الجامعية."], remoteURL: nil)
                ],
                announcements: [
                    CourseAnnouncement(id: "a3", title: "تفعيل مختبر SQL التطبيقي", body: "يرجى إحضار الحاسوب المحمول أو التأكد من عمل Oracle Apex داخل مختبر Khz 117 يوم الخميس القادم.", author: "د. ريم سالم الشرايعة", postedAt: cal.date(byAdding: .day, value: -1, to: now)!, isRead: false, isPinned: false)
                ],
                assignments: [
                    CourseAssignment(id: "as3", courseCode: "CIS 260", title: "مشروع المرحلة الأولى: مخطط ERD لنظام عيادات", description: "تصميم مخطط كيان-علاقة كامل يدعم حجز المواعيد والوصفات الطبية والتقارير المالية.", dueDate: cal.date(byAdding: .day, value: 5, to: now)!, points: 15, earnedPoints: nil, status: .dueSoon, deliverableFormat: "صورة عالية الدقة + PDF"),
                    CourseAssignment(id: "as4", courseCode: "CIS 260", title: "استعلامات SQL متقدمة", description: "كتابة 10 استعلامات JOIN و Subqueries على قاعدة بيانات نموذجية.", dueDate: cal.date(byAdding: .day, value: -1, to: now)!, points: 5, earnedPoints: nil, status: .overdue, deliverableFormat: "ملف .sql")
                ],
                gradeBreakdown: CourseGradeBreakdown(firstExamScore: 19.0, firstExamMax: 20, secondExamScore: nil, secondExamMax: 20, courseworkScore: 8.5, courseworkMax: 10, finalExamScore: nil, finalExamMax: 50)
            ),
            Course(
                id: "cs330",
                code: "CS 330",
                title: "نظم التشغيل الحديثة",
                section: "شعبة 1",
                creditHours: 3,
                professorName: "د. طارق نبيل الرفاعي",
                professorEmail: "tareq.rifai@yu.edu.jo",
                officeHours: "أحد · ثلاثاء 2:00 م – 3:30 م",
                scheduleDaysLabel: "أحد · ثلاثاء · خميس",
                roomCode: "المقدسي 102",
                buildingId: "mqd",
                teamsDeepLink: "msteams://l/team/19%3Ayu_cs330%40thread.tacv2/conversations",
                teamsWebFallback: "https://teams.microsoft.com/l/channel/19%3Ayu_cs330%40thread.tacv2/General",
                accentHex: 0x2F5E4E,
                lectures: Self.makeSTT(idPrefix: "cs330", courseId: "cs330", code: "CS 330", title: "نظم التشغيل الحديثة", prof: "د. طارق نبيل الرفاعي", startH: 12, startM: 30, endH: 13, endM: 20, room: "المقدسي 102", buildingName: "مبنى المقدسي", buildingId: "mqd", faculty: "كلية تكنولوجيا المعلومات", isLab: false),
                materials: [
                    CourseMaterial(id: "m6", title: "جدولة المعالج CPU Scheduling", subtitle: "Round Robin · SJF · MLFQ", weekLabel: "الأسبوع 4", kind: .pdf, fileSizeText: "2.2 MB", uploadedAt: cal.date(byAdding: .day, value: -6, to: now)!, pageCount: 3, summaryBullets: ["حساب متوسط زمن الانتظار والاستجابة.", "مقارنة الجدولة الاستباقية وغير الاستباقية.", "تطبيق عملي على مخططات جانت."], remoteURL: nil)
                ],
                announcements: [
                    CourseAnnouncement(id: "a4", title: "رفع تسجيل محاضرة التزامن", body: "تم رفع ملف الشرح الخاص بموضوع Semaphores و Mutex على منصة التعلم الإلكتروني.", author: "د. طارق نبيل الرفاعي", postedAt: cal.date(byAdding: .day, value: -4, to: now)!, isRead: true, isPinned: false)
                ],
                assignments: [
                    CourseAssignment(id: "as5", courseCode: "CS 330", title: "محاكاة خوارزميات الجدولة بلغة C", description: "كتابة برنامج يقرأ قائمة العمليات ويطبع مخطط جانت ومعدل الانتظار.", dueDate: cal.date(byAdding: .day, value: 8, to: now)!, points: 10, earnedPoints: nil, status: .dueSoon, deliverableFormat: "ملف مصدر + README")
                ],
                gradeBreakdown: CourseGradeBreakdown(firstExamScore: 16.5, firstExamMax: 20, secondExamScore: 18.0, secondExamMax: 20, courseworkScore: 8.0, courseworkMax: 10, finalExamScore: nil, finalExamMax: 50)
            ),
            Course(
                id: "cis342",
                code: "CIS 342",
                title: "تحليل وتصميم النظم",
                section: "شعبة 3",
                creditHours: 3,
                professorName: "د. هبة ماجد العمري",
                professorEmail: "heba.omari@yu.edu.jo",
                officeHours: "اثنين · أربعاء 11:00 ص – 12:30 م",
                scheduleDaysLabel: "اثنين · أربعاء",
                roomCode: "الخوارزمي 305",
                buildingId: "khz",
                teamsDeepLink: "msteams://l/team/19%3Ayu_cis342%40thread.tacv2/conversations",
                teamsWebFallback: "https://teams.microsoft.com/l/channel/19%3Ayu_cis342%40thread.tacv2/General",
                accentHex: 0x006B3F,
                lectures: Self.makeMW(idPrefix: "cis342", courseId: "cis342", code: "CIS 342", title: "تحليل وتصميم النظم", prof: "د. هبة ماجد العمري", startH: 11, startM: 0, endH: 12, endM: 15, room: "الخوارزمي 305", buildingName: "مبنى الخوارزمي", buildingId: "khz", faculty: "كلية تكنولوجيا المعلومات", isLab: false),
                materials: [
                    CourseMaterial(id: "m7", title: "هندسة المتطلبات ووثيقة SRS", subtitle: "قالب IEEE المعياري", weekLabel: "الأسبوع 3", kind: .document, fileSizeText: "1.1 MB", uploadedAt: cal.date(byAdding: .day, value: -9, to: now)!, pageCount: 3, summaryBullets: ["المتطلبات الوظيفية وغير الوظيفية.", "كتابة حالات الاستخدام (Use Cases) باحترافية.", "معايير التحقق من جودة الوثيقة."], remoteURL: nil)
                ],
                announcements: [],
                assignments: [
                    CourseAssignment(id: "as6", courseCode: "CIS 342", title: "تسليم وثيقة متطلبات المشروع", description: "وثيقة جماعية تتضمن وصف النظام ومخطط Use Case وسيناريوهات التفاعل.", dueDate: cal.date(byAdding: .day, value: -5, to: now)!, points: 10, earnedPoints: 9.0, status: .submitted, deliverableFormat: "ملف PDF")
                ],
                gradeBreakdown: CourseGradeBreakdown(firstExamScore: 17.5, firstExamMax: 20, secondExamScore: 19.0, secondExamMax: 20, courseworkScore: 9.0, courseworkMax: 10, finalExamScore: nil, finalExamMax: 50)
            ),
            Course(
                id: "cs370",
                code: "CS 370",
                title: "الذكاء الاصطناعي وتعلّم الآلة",
                section: "شعبة 1",
                creditHours: 3,
                professorName: "د. ليث عبد الله المومني",
                professorEmail: "laith.momani@yu.edu.jo",
                officeHours: "اثنين · أربعاء 3:00 م – 4:15 م",
                scheduleDaysLabel: "اثنين · أربعاء",
                roomCode: "مختبر Khz 216",
                buildingId: "khz",
                teamsDeepLink: "msteams://l/team/19%3Ayu_cs370%40thread.tacv2/conversations",
                teamsWebFallback: "https://teams.microsoft.com/l/channel/19%3Ayu_cs370%40thread.tacv2/General",
                accentHex: 0x0B251B,
                lectures: Self.makeMW(idPrefix: "cs370", courseId: "cs370", code: "CS 370", title: "الذكاء الاصطناعي وتعلّم الآلة", prof: "د. ليث عبد الله المومني", startH: 16, startM: 30, endH: 17, endM: 45, room: "مختبر Khz 216", buildingName: "مبنى الخوارزمي", buildingId: "khz", faculty: "كلية تكنولوجيا المعلومات", isLab: true),
                materials: [
                    CourseMaterial(id: "m8", title: "خوارزميات البحث الموجّه (A* Search)", subtitle: "الدوال الاسترشادية Heuristics", weekLabel: "الأسبوع 2", kind: .slides, fileSizeText: "4.2 MB", uploadedAt: cal.date(byAdding: .day, value: -11, to: now)!, pageCount: 3, summaryBullets: ["الفرق بين Greedy Best-First و A*.", "خصائص Admissibility و Consistency.", "تطبيق البحث في توجيه المسارات والخرائط."], remoteURL: nil)
                ],
                announcements: [
                    CourseAnnouncement(id: "a5", title: "مجموعات مشروع التخرج المصغر", body: "آخر موعد لاعتماد أسماء الفرق (3 طلاب كحد أقصى) هو نهاية يوم الخميس عبر نظام التعلم الإلكتروني.", author: "د. ليث عبد الله المومني", postedAt: cal.date(byAdding: .hour, value: -14, to: now)!, isRead: false, isPinned: true)
                ],
                assignments: [
                    CourseAssignment(id: "as7", courseCode: "CS 370", title: "بناء نموذج تصنيف نصوص عربية", description: "تدريب ومقارنة Naive Bayes و Logistic Regression باستخدام scikit-learn مع تقرير الدقة.", dueDate: cal.date(byAdding: .day, value: 11, to: now)!, points: 15, earnedPoints: nil, status: .dueSoon, deliverableFormat: "Jupyter Notebook + تقرير")
                ],
                gradeBreakdown: CourseGradeBreakdown(firstExamScore: 18.5, firstExamMax: 20, secondExamScore: nil, secondExamMax: 20, courseworkScore: 9.5, courseworkMax: 10, finalExamScore: nil, finalExamMax: 50)
            )
        ]
    }

    func fetchTranscript(session: AuthSession) async throws -> TranscriptSummary {
        try await Task.sleep(nanoseconds: 200_000_000)
        let semesters: [SemesterRecord] = [
            SemesterRecord(
                id: "sem5",
                title: "الفصل الثاني 2025/2026",
                shortLabel: "ثاني 25/26",
                orderIndex: 5,
                semesterAverage: 89.2,
                earnedHours: 18,
                isHonorRoll: true,
                courses: [
                    CourseGradeRecord(id: "t5-1", code: "CS 253", title: "تراكيب البيانات والخوارزميات", creditHours: 3, score: 92, rating: "ممتاز"),
                    CourseGradeRecord(id: "t5-2", code: "CIS 240", title: "مقدمة في هندسة البرمجيات", creditHours: 3, score: 88, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t5-3", code: "CS 220", title: "تصميم المنطق الرقمي", creditHours: 3, score: 86, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t5-4", code: "STAT 201", title: "الاحتمالات والإحصاء التطبيقي", creditHours: 3, score: 90, rating: "ممتاز"),
                    CourseGradeRecord(id: "t5-5", code: "CS 253L", title: "مختبر تراكيب البيانات", creditHours: 1, score: 94, rating: "ممتاز"),
                    CourseGradeRecord(id: "t5-6", code: "HUM 102", title: "القضايا المعاصرة", creditHours: 2, score: 91, rating: "ممتاز"),
                    CourseGradeRecord(id: "t5-7", code: "MATH 241", title: "الجبر الخطي", creditHours: 3, score: 85, rating: "جيد جداً")
                ]
            ),
            SemesterRecord(
                id: "sem4",
                title: "الفصل الأول 2025/2026",
                shortLabel: "أول 25/26",
                orderIndex: 4,
                semesterAverage: 87.5,
                earnedHours: 18,
                isHonorRoll: true,
                courses: [
                    CourseGradeRecord(id: "t4-1", code: "CS 210", title: "البرمجة الكينونية", creditHours: 3, score: 91, rating: "ممتاز"),
                    CourseGradeRecord(id: "t4-2", code: "CS 210L", title: "مختبر البرمجة الكينونية", creditHours: 1, score: 95, rating: "ممتاز"),
                    CourseGradeRecord(id: "t4-3", code: "CS 142", title: "التراكيب المتقطعة", creditHours: 3, score: 84, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t4-4", code: "CIS 256", title: "تراكيب الملفات", creditHours: 3, score: 86, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t4-5", code: "CS 130", title: "مبادئ نظم التشغيل", creditHours: 3, score: 87, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t4-6", code: "MATH 102", title: "تفاضل وتكامل 2", creditHours: 3, score: 85, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t4-7", code: "EL 102", title: "مهارات التواصل بالإنجليزية", creditHours: 2, score: 92, rating: "ممتاز")
                ]
            ),
            SemesterRecord(
                id: "sem3",
                title: "الفصل الثاني 2024/2025",
                shortLabel: "ثاني 24/25",
                orderIndex: 3,
                semesterAverage: 85.6,
                earnedHours: 15,
                isHonorRoll: true,
                courses: [
                    CourseGradeRecord(id: "t3-1", code: "CS 111", title: "البرمجة بلغة مختارة", creditHours: 3, score: 90, rating: "ممتاز"),
                    CourseGradeRecord(id: "t3-2", code: "CS 111L", title: "مختبر البرمجة", creditHours: 1, score: 92, rating: "ممتاز"),
                    CourseGradeRecord(id: "t3-3", code: "MATH 101", title: "تفاضل وتكامل 1", creditHours: 3, score: 81, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t3-4", code: "PHYS 101", title: "فيزياء عامة 1", creditHours: 3, score: 83, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t3-5", code: "CIS 120", title: "مقدمة في نظم المعلومات", creditHours: 3, score: 88, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t3-6", code: "AR 101", title: "مهارات اللغة العربية", creditHours: 2, score: 86, rating: "جيد جداً")
                ]
            ),
            SemesterRecord(
                id: "sem2",
                title: "الفصل الأول 2024/2025",
                shortLabel: "أول 24/25",
                orderIndex: 2,
                semesterAverage: 82.8,
                earnedHours: 15,
                isHonorRoll: false,
                courses: [
                    CourseGradeRecord(id: "t2-1", code: "CS 100", title: "مقدمة في علم الحاسوب", creditHours: 3, score: 85, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t2-2", code: "EL 101", title: "لغة إنجليزية عامة 1", creditHours: 3, score: 82, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t2-3", code: "HIST 102", title: "تاريخ الأردن الحديث", creditHours: 3, score: 84, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t2-4", code: "CIS 100", title: "مهارات الحاسوب الأساسية", creditHours: 3, score: 83, rating: "جيد جداً"),
                    CourseGradeRecord(id: "t2-5", code: "MIL 100", title: "العلوم العسكرية", creditHours: 3, score: 80, rating: "جيد جداً")
                ]
            )
        ]

        return TranscriptSummary(
            cumulativeAverage: 86.4,
            earnedHours: 96,
            remainingHours: 36,
            totalRequiredHours: 132,
            academicStanding: "امتياز",
            honorRollCount: semesters.filter(\.isHonorRoll).count,
            semesters: semesters
        )
    }

    func fetchCampusEvents(session: AuthSession) async throws -> [CampusEvent] {
        [
            CampusEvent(
                id: "ev1",
                title: "ملتقى الذكاء الاصطناعي والابتكار في اليرموك",
                timePill: "الثلاثاء، 11:00 ص",
                location: "مدرج الكندي · الحرم الرئيسي",
                category: "تقنية وريادة",
                imageName: YUTheme.Assets.eventAI,
                summary: "جلسات حوارية مع خبراء الصناعة وورش عملية في نماذج اللغة الكبيرة وتطبيقات رؤية الحاسوب لطلبة كلية تكنولوجيا المعلومات."
            ),
            CampusEvent(
                id: "ev2",
                title: "معرض الكتاب التراثي في ساحة المكتبة",
                timePill: "الأربعاء، 1:30 م",
                location: "ساحة مكتبة الحسين بن طلال",
                category: "ثقافة",
                imageName: YUTheme.Assets.eventBook,
                summary: "مشاركة دور نشر أردنية وعربية مع خصومات خاصة للطلبة وجلسات توقيع إصدارات أعضاء هيئة التدريس."
            ),
            CampusEvent(
                id: "ev3",
                title: "يوم الإرشاد الوظيفي لشركات التكنولوجيا",
                timePill: "الخميس، 10:00 ص",
                location: "ردهة كلية الحجاوي للهندسة",
                category: "توظيف وتدريب",
                imageName: YUTheme.Assets.eventCareer,
                summary: "فرصة للتواصل المباشر مع أكثر من 25 شركة برمجيات وتقديم السيرة الذاتية لفرص التدريب الميداني والخريجين الجدد."
            )
        ]
    }

    func fetchCampusBuildings() async throws -> [CampusBuilding] {
        [
            CampusBuilding(id: "khz", code: "Khz", name: "مبنى الخوارزمي", facultyName: "كلية تكنولوجيا المعلومات وعلوم الحاسوب", floorInfo: "4 طوابق · قاعات ومختبرات متخصصة", facilities: ["مختبرات حاسوب", "مصلى", "كافتيريا", "قاعات ذكية"], latitude: 32.5369, longitude: 35.8554),
            CampusBuilding(id: "mqd", code: "Mqd", name: "مبنى المقدسي", facultyName: "كلية تكنولوجيا المعلومات وعلوم الحاسوب", floorInfo: "3 طوابق · مختبرات ومكاتب أكاديمية", facilities: ["مختبرات شبكات", "مكاتب إرشاد", "شبكة Wi-Fi"], latitude: 32.5376, longitude: 35.8548),
            CampusBuilding(id: "lib", code: "Lib", name: "مكتبة الحسين بن طلال", facultyName: "المكتبة المركزية", floorInfo: "5 طوابق · قاعات مطالعة فردية وجماعية", facilities: ["قاعات هادئة", "إعارة رقمية", "غرف نقاش", "مقهى قراءة"], latitude: 32.5395, longitude: 35.8531),
            CampusBuilding(id: "hij", code: "Hij", name: "كلية الحجاوي للهندسة التكنولوجية", facultyName: "الهندسة التكنولوجية", floorInfo: "مجمّع المباني الغربية", facilities: ["مشاغل هندسية", "مدرجات", "نادي الابتكار"], latitude: 32.5382, longitude: 35.8512),
            CampusBuilding(id: "knd", code: "Knd", name: "مدرج الكندي", facultyName: "عمادة شؤون الطلبة", floorInfo: "المدرج الرئيسي للفعاليات والندوات", facilities: ["قاعة مؤتمرات", "مرافق مهيأة"], latitude: 32.5389, longitude: 35.8542)
        ]
    }

    func fetchAcademicCalendar(session: AuthSession) async throws -> [AcademicCalendarItem] {
        [
            AcademicCalendarItem(id: "c1", title: "بدء التدريس للفصل الأول", dateLabel: "4 تشرين الأول 2026", hijriOrNote: "الأسبوع الدراسي الأول", category: .registration, isHighlighted: false),
            AcademicCalendarItem(id: "c2", title: "فترة السحب والإضافة الإلكترونية", dateLabel: "4 – 11 تشرين الأول", hijriOrNote: "عبر نظام SIS", category: .registration, isHighlighted: false),
            AcademicCalendarItem(id: "c3", title: "الامتحانات النصفية (الثانية)", dateLabel: "1 – 12 كانون الثاني 2027", hijriOrNote: "حاليّاً قيد التقديم", category: .exams, isHighlighted: true),
            AcademicCalendarItem(id: "c4", title: "آخر موعد للانسحاب المسقط", dateLabel: "14 كانون الثاني 2027", hijriOrNote: "دون استرداد الرسوم", category: .deadline, isHighlighted: false),
            AcademicCalendarItem(id: "c5", title: "بداية الامتحانات النهائية", dateLabel: "24 كانون الثاني 2027", hijriOrNote: "تستمر لمدة أسبوعين", category: .exams, isHighlighted: true),
            AcademicCalendarItem(id: "c6", title: "إعلان النتائج ولوحة الشرف", dateLabel: "10 شباط 2027", hijriOrNote: "بعد اعتماد مجالس الكليات", category: .deadline, isHighlighted: false)
        ]
    }

    func fetchFinancialSummary(session: AuthSession) async throws -> FinancialSummary {
        FinancialSummary(
            totalTermFeesJOD: 945.00,
            paidAmountJOD: 745.00,
            scholarshipJOD: 200.00,
            balanceDueJOD: 0.00,
            creditHourPriceJOD: 55.00,
            items: [
                FinancialFeeItem(id: "f1", title: "رسوم الساعات المعتمدة (15 ساعة)", termLabel: "أول 2026/2027", amountJOD: 825.00, dateLabel: "28 أيلول 2026", receiptNumber: "YU-884120", status: .paid),
                FinancialFeeItem(id: "f2", title: "رسوم الخدمات الجامعية والتأمين", termLabel: "أول 2026/2027", amountJOD: 120.00, dateLabel: "28 أيلول 2026", receiptNumber: "YU-884121", status: .paid),
                FinancialFeeItem(id: "f3", title: "منحة التفوق الأكاديمي (لوحة الشرف)", termLabel: "أول 2026/2027", amountJOD: 200.00, dateLabel: "10 تشرين الأول 2026", receiptNumber: nil, status: .credited)
            ]
        )
    }

    func fetchExamsSchedule(session: AuthSession) async throws -> [ExamScheduleItem] {
        let cal = Calendar.current
        let now = Date.now
        return [
            ExamScheduleItem(id: "ex1", courseCode: "CIS 260", courseTitle: "نظم قواعد البيانات", type: .second, date: cal.date(byAdding: .day, value: 4, to: now)!, startHour: 11, startMinute: 0, durationMinutes: 60, roomCode: "الخوارزمي 208", seatInfo: "مقعد 14 · الصف الثاني"),
            ExamScheduleItem(id: "ex2", courseCode: "CS 370", courseTitle: "الذكاء الاصطناعي وتعلّم الآلة", type: .second, date: cal.date(byAdding: .day, value: 7, to: now)!, startHour: 14, startMinute: 0, durationMinutes: 60, roomCode: "مختبر Khz 216", seatInfo: "جهاز رقم 09"),
            ExamScheduleItem(id: "ex3", courseCode: "CS 353", courseTitle: "تحليل وتصميم الخوارزميات", type: .final, date: cal.date(byAdding: .day, value: 23, to: now)!, startHour: 9, startMinute: 0, durationMinutes: 120, roomCode: "قاعة الحسين 105", seatInfo: "مقعد 22 · الصف الثالث"),
            ExamScheduleItem(id: "ex4", courseCode: "CS 330", courseTitle: "نظم التشغيل الحديثة", type: .final, date: cal.date(byAdding: .day, value: 26, to: now)!, startHour: 12, startMinute: 30, durationMinutes: 120, roomCode: "المقدسي 102", seatInfo: "مقعد 07 · الصف الأول"),
            ExamScheduleItem(id: "ex5", courseCode: "CIS 342", courseTitle: "تحليل وتصميم النظم", type: .final, date: cal.date(byAdding: .day, value: 30, to: now)!, startHour: 15, startMinute: 0, durationMinutes: 120, roomCode: "الخوارزمي 305", seatInfo: "مقعد 18 · الصف الرابع")
        ]
    }

    func fetchLibraryStatus(session: AuthSession) async throws -> LibraryStatus {
        let cal = Calendar.current
        let now = Date.now
        return LibraryStatus(
            openingHoursToday: "8:00 ص – 7:30 م",
            quietFloorOccupancyPercent: 62,
            studyRoomsAvailable: 4,
            digitalPortalURL: "https://library.yu.edu.jo",
            borrowedBooks: [
                LibraryBorrowedBook(id: "b1", title: "Introduction to Algorithms (CLRS)", author: "Thomas H. Cormen", callNumber: "QA76.6 .I5858", dueDate: cal.date(byAdding: .day, value: 6, to: now)!, isRenewable: true),
                LibraryBorrowedBook(id: "b2", title: "Database System Concepts", author: "Silberschatz · Korth", callNumber: "QA76.9 .D3", dueDate: cal.date(byAdding: .day, value: 12, to: now)!, isRenewable: true)
            ]
        )
    }

    func fetchNotifications(session: AuthSession) async throws -> [AppNotification] {
        let cal = Calendar.current
        let now = Date.now
        return [
            AppNotification(id: "n1", title: "إعلان جديد · CS 353", message: "تم تحديد موعد الكويز الثاني يوم الثلاثاء القادم في قاعة الحسين 105.", timestamp: cal.date(byAdding: .minute, value: -35, to: now)!, category: .course, isRead: false),
            AppNotification(id: "n2", title: "تذكير بواجب مستحق", message: "موعد تسليم الواجب الثاني في تحليل وتصميم الخوارزميات ينتهي بعد يومين.", timestamp: cal.date(byAdding: .hour, value: -3, to: now)!, category: .course, isRead: false),
            AppNotification(id: "n3", title: "مبروك! لوحة الشرف", message: "أُدرج اسمك ضمن لوحة الشرف لكلية تكنولوجيا المعلومات للفصل الثاني 2025/2026.", timestamp: cal.date(byAdding: .day, value: -2, to: now)!, category: .academic, isRead: false),
            AppNotification(id: "n4", title: "فعالية الحرم: ملتقى الذكاء الاصطناعي", message: "تبدأ الندوة الرئيسية يوم الثلاثاء الساعة 11:00 ص في مدرج الكندي.", timestamp: cal.date(byAdding: .day, value: -3, to: now)!, category: .campus, isRead: true)
        ]
    }

    // MARK: - Helper Schedule Builders
    private static func makeSTT(idPrefix: String, courseId: String, code: String, title: String, prof: String, startH: Int, startM: Int, endH: Int, endM: Int, room: String, buildingName: String, buildingId: String, faculty: String, isLab: Bool) -> [LectureSlot] {
        [1, 3, 5].map { weekday in
            LectureSlot(id: "\(idPrefix)-\(weekday)", courseId: courseId, courseCode: code, courseTitle: title, professorName: prof, weekday: weekday, startHour: startH, startMinute: startM, endHour: endH, endMinute: endM, roomCode: room, buildingName: buildingName, buildingId: buildingId, facultyName: faculty, isLab: isLab)
        }
    }

    private static func makeMW(idPrefix: String, courseId: String, code: String, title: String, prof: String, startH: Int, startM: Int, endH: Int, endM: Int, room: String, buildingName: String, buildingId: String, faculty: String, isLab: Bool) -> [LectureSlot] {
        [2, 4].map { weekday in
            LectureSlot(id: "\(idPrefix)-\(weekday)", courseId: courseId, courseCode: code, courseTitle: title, professorName: prof, weekday: weekday, startHour: startH, startMinute: startM, endHour: endH, endMinute: endM, roomCode: room, buildingName: buildingName, buildingId: buildingId, facultyName: faculty, isLab: isLab)
        }
    }
}
