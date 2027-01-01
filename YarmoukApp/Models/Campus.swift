import Foundation

// MARK: - Campus Events, Buildings, Calendar, Fees, Exams, Library & Notifications
struct CampusEvent: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let timePill: String         // "الثلاثاء، 11:00 ص"
    let location: String         // "مدرج الكندي"
    let category: String
    let imageName: String
    let summary: String
}

struct CampusBuilding: Identifiable, Codable, Hashable {
    let id: String
    let code: String             // "Khz"
    let name: String             // "مبنى الخوارزمي"
    let facultyName: String      // "كلية تكنولوجيا المعلومات وعلوم الحاسوب"
    let floorInfo: String        // "الطوابق 1 – 4 · مختبرات وقاعات"
    let facilities: [String]
    let latitude: Double
    let longitude: Double
}

struct AcademicCalendarItem: Identifiable, Codable, Hashable {
    enum Category: String, Codable, Hashable {
        case registration
        case exams
        case holiday
        case deadline

        var label: String {
            switch self {
            case .registration: return "التسجيل"
            case .exams:        return "امتحانات"
            case .holiday:      return "عطلة"
            case .deadline:     return "موعد نهائي"
            }
        }
    }

    let id: String
    let title: String
    let dateLabel: String
    let hijriOrNote: String
    let category: Category
    let isHighlighted: Bool
}

struct FinancialFeeItem: Identifiable, Codable, Hashable {
    enum Status: String, Codable, Hashable {
        case paid
        case due
        case credited

        var label: String {
            switch self {
            case .paid:     return "مدفوع"
            case .due:      return "مستحق"
            case .credited: return "منحة / خصم"
            }
        }
    }

    let id: String
    let title: String
    let termLabel: String
    let amountJOD: Double
    let dateLabel: String
    let receiptNumber: String?
    let status: Status
}

struct FinancialSummary: Codable, Hashable {
    let totalTermFeesJOD: Double
    let paidAmountJOD: Double
    let scholarshipJOD: Double
    let balanceDueJOD: Double
    let creditHourPriceJOD: Double
    let items: [FinancialFeeItem]
}

struct ExamScheduleItem: Identifiable, Codable, Hashable {
    enum ExamType: String, Codable, Hashable {
        case first
        case second
        case final

        var label: String {
            switch self {
            case .first:  return "أول"
            case .second: return "ثاني"
            case .final:  return "نهائي"
            }
        }
    }

    let id: String
    let courseCode: String
    let courseTitle: String
    let type: ExamType
    let date: Date
    let startHour: Int
    let startMinute: Int
    let durationMinutes: Int
    let roomCode: String
    let seatInfo: String

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: date)).day ?? 0
    }

    var startTimeText: String {
        YUFormatters.arabicTime(hour: startHour, minute: startMinute)
    }
}

struct LibraryBorrowedBook: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let author: String
    let callNumber: String
    let dueDate: Date
    let isRenewable: Bool

    var daysLeft: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: dueDate)).day ?? 0
    }
}

struct LibraryStatus: Codable, Hashable {
    let openingHoursToday: String
    let quietFloorOccupancyPercent: Int
    let studyRoomsAvailable: Int
    let digitalPortalURL: String
    let borrowedBooks: [LibraryBorrowedBook]
}

struct AppNotification: Identifiable, Codable, Hashable {
    enum Category: String, Codable, Hashable {
        case academic
        case course
        case campus

        var label: String {
            switch self {
            case .academic: return "أكاديمي"
            case .course:   return "المواد"
            case .campus:   return "الحرم"
            }
        }

        var iconName: String {
            switch self {
            case .academic: return "graduationcap.fill"
            case .course:   return "book.closed.fill"
            case .campus:   return "building.columns.fill"
            }
        }
    }

    let id: String
    let title: String
    let message: String
    let timestamp: Date
    let category: Category
    var isRead: Bool
}
