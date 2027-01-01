import Foundation

// MARK: - Upgraded Student Companion Models (Absences, Custom Exams, Poetry Quiz, Study Plan, Official WebView)

struct AbsenceLogEntry: Identifiable, Codable, Hashable {
    let id: String
    let courseId: String
    let date: Date
    let attended: Bool
}

struct CustomExamEntry: Identifiable, Codable, Hashable {
    let id: String
    let courseCode: String
    let courseTitle: String
    let examLabel: String      // أول / ثاني / كويز / نهائي
    let date: Date
    let startHour: Int
    let startMinute: Int
    let roomCode: String

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: date)).day ?? 0
    }

    var startTimeText: String {
        YUFormatters.arabicTime(hour: startHour, minute: startMinute)
    }
}

struct PoetryVerse: Identifiable, Hashable {
    let id: String
    let poet: String
    let firstHemistich: String
    let secondHemistich: String
    let correctMeter: String
    let options: [String]
    let tafaEel: String
    let eraAndNote: String

    static let library: [PoetryVerse] = [
        PoetryVerse(
            id: "v1",
            poet: "المتنبي",
            firstHemistich: "أعزُّ مكانٍ في الدُّنى سَرجُ سابحٍ",
            secondHemistich: "وخَيرُ جَليسٍ في الزَّمانِ كِتابُ",
            correctMeter: "البحر الطويل",
            options: ["البحر الطويل", "البحر البسيط", "البحر الكامل", "البحر الوافر"],
            tafaEel: "فَعُولُنْ مَفَاعِيلُنْ فَعُولُنْ مَفَاعِلُنْ",
            eraAndNote: "من روائع المتنبي في الحكمة والفخر، يجمع بين علو الهمة ومحبة القراءة والعلم."
        ),
        PoetryVerse(
            id: "v2",
            poet: "الأمير الشاعر امرؤ القيس",
            firstHemistich: "قِفا نَبكِ مِن ذِكرى حَبيبٍ ومَنزِلِ",
            secondHemistich: "بِسِقطِ اللِّوى بَينَ الدَّخولِ فَحَومَلِ",
            correctMeter: "البحر الطويل",
            options: ["البحر الطويل", "بحر الرجز", "البحر المتقارب", "البحر الخفيف"],
            tafaEel: "فَعُولُنْ مَفَاعِيلُنْ فَعُولُنْ مَفَاعِلُنْ",
            eraAndNote: "مطلع أشهر المعلّقات الجاهلية وأحد أركان التراث الشعري العربي."
        ),
        PoetryVerse(
            id: "v3",
            poet: "عنترة بن شداد",
            firstHemistich: "هَل غادَرَ الشُّعَراءُ مِن مُتَرَدَّمِ",
            secondHemistich: "أَم هَل عَرَفتَ الدّارَ بَعدَ تَوَهُّمِ",
            correctMeter: "البحر الكامل",
            options: ["البحر البسيط", "البحر الكامل", "البحر الطويل", "بحر الرمل"],
            tafaEel: "مُتَفَاعِلُنْ مُتَفَاعِلُنْ مُتَفَاعِلُنْ",
            eraAndNote: "يمتاز البحر الكامل بتفعيلة (مُتَفاعِلُنْ) ذات الإيقاع القوي المتوازن."
        ),
        PoetryVerse(
            id: "v4",
            poet: "أبو تمام",
            firstHemistich: "السَّيفُ أَصدَقُ إِنباءً مِنَ الكُتُبِ",
            secondHemistich: "في حَدِّهِ الحَدُّ بَينَ الجِدِّ وَاللَّعِبِ",
            correctMeter: "البحر البسيط",
            options: ["البحر الوافر", "البحر الخفيف", "البحر البسيط", "البحر المتقارب"],
            tafaEel: "مُسْتَفْعِلُنْ فَاعِلُنْ مُسْتَفْعِلُنْ فَعِلُنْ",
            eraAndNote: "مطلع بائية أبي تمام الشهيرة في فتح عمورية عام 223هـ."
        ),
        PoetryVerse(
            id: "v5",
            poet: "أبو القاسم الشابي",
            firstHemistich: "إذا الشَّعبُ يَومًا أرادَ الحَياةَ",
            secondHemistich: "فَلا بُدَّ أنْ يَستَجيبَ القَدَرْ",
            correctMeter: "البحر المتقارب",
            options: ["البحر المتقارب", "البحر الطويل", "بحر الهزج", "البحر الكامل"],
            tafaEel: "فَعُولُنْ فَعُولُنْ فَعُولُنْ فَعُولُ",
            eraAndNote: "قصيدة (إرادة الحياة)، تفعيلتها السريعة المتكررة تمنح البيت دفقة حماسية واضحة."
        )
    ]
}

struct StudyPlanGroup: Identifiable, Hashable {
    let id: String
    let title: String
    let completedHours: Int
    let requiredHours: Int
    let courses: [StudyPlanCourse]

    var ratio: Double {
        guard requiredHours > 0 else { return 0 }
        return min(1.0, Double(completedHours) / Double(requiredHours))
    }
}

struct StudyPlanCourse: Identifiable, Hashable {
    enum State: String, Hashable {
        case completed = "منجزة"
        case enrolled  = "مسجّلة"
        case remaining = "متبقية"
    }

    let id: String
    let code: String
    let title: String
    let creditHours: Int
    let state: State
}

struct WebPortalDestination: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let urlString: String
}
