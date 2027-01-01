import Foundation

// MARK: - Enrolled Courses, Lectures, Materials, Announcements, Assignments & Grades
struct Course: Identifiable, Codable, Hashable {
    let id: String
    let code: String            // e.g. "CS 353"
    let title: String           // e.g. "تحليل وتصميم الخوارزميات"
    let section: String         // شعبة 1
    let creditHours: Int
    let professorName: String
    let professorEmail: String
    let officeHours: String
    let scheduleDaysLabel: String // "أحد · ثلاثاء · خميس"
    let roomCode: String        // "الخوارزمي 204"
    let buildingId: String
    let teamsDeepLink: String   // msteams://l/channel/...
    let teamsWebFallback: String
    let accentHex: UInt
    let lectures: [LectureSlot]
    let materials: [CourseMaterial]
    let announcements: [CourseAnnouncement]
    let assignments: [CourseAssignment]
    let gradeBreakdown: CourseGradeBreakdown

    var unreadAnnouncementsCount: Int {
        announcements.filter { !$0.isRead }.count
    }

    var pendingAssignmentsCount: Int {
        assignments.filter { $0.status != .submitted }.count
    }

    var hasUnreadBadge: Bool {
        unreadAnnouncementsCount > 0 || pendingAssignmentsCount > 0
    }
}

struct LectureSlot: Identifiable, Codable, Hashable {
    let id: String
    let courseId: String
    let courseCode: String
    let courseTitle: String
    let professorName: String
    let weekday: Int            // 1 = Sunday ... 5 = Thursday
    let startHour: Int
    let startMinute: Int
    let endHour: Int
    let endMinute: Int
    let roomCode: String
    let buildingName: String
    let buildingId: String
    let facultyName: String
    let isLab: Bool

    var startTotalMinutes: Int { startHour * 60 + startMinute }
    var endTotalMinutes: Int { endHour * 60 + endMinute }

    var startTimeText: String {
        YUFormatters.arabicTime(hour: startHour, minute: startMinute)
    }

    var endTimeText: String {
        YUFormatters.arabicTime(hour: endHour, minute: endMinute)
    }

    var timeRangeText: String {
        YUFormatters.arabicTimeRange(startHour: startHour, startMinute: startMinute, endHour: endHour, endMinute: endMinute)
    }
}

enum LectureTemporalStatus: Equatable {
    case finished
    case liveNow(remainingMinutes: Int)
    case nextUp(startsInMinutes: Int)
    case upcoming
}

struct CourseMaterial: Identifiable, Codable, Hashable {
    enum FileKind: String, Codable, Hashable {
        case pdf
        case slides
        case document
        case worksheet

        var label: String {
            switch self {
            case .pdf:       return "PDF"
            case .slides:    return "شرائح"
            case .document:  return "مستند"
            case .worksheet: return "ورقة عمل"
            }
        }

        var iconName: String {
            switch self {
            case .pdf:       return "doc.richtext.fill"
            case .slides:    return "rectangle.on.rectangle.angled"
            case .document:  return "doc.text.fill"
            case .worksheet: return "list.clipboard.fill"
            }
        }
    }

    let id: String
    let title: String
    let subtitle: String
    let weekLabel: String
    let kind: FileKind
    let fileSizeText: String
    let uploadedAt: Date
    let pageCount: Int
    let summaryBullets: [String]
    let remoteURL: String?      // Used in Phase 2 live eLearning download
}

struct CourseAnnouncement: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let body: String
    let author: String
    let postedAt: Date
    var isRead: Bool
    let isPinned: Bool
}

struct CourseAssignment: Identifiable, Codable, Hashable {
    enum SubmissionStatus: String, Codable, Hashable {
        case submitted
        case dueSoon
        case overdue

        var label: String {
            switch self {
            case .submitted: return YUStrings.Courses.submitted
            case .dueSoon:   return YUStrings.Courses.dueSoon
            case .overdue:   return YUStrings.Courses.overdue
            }
        }
    }

    let id: String
    let courseCode: String
    let title: String
    let description: String
    let dueDate: Date
    let points: Int
    let earnedPoints: Double?
    let status: SubmissionStatus
    let deliverableFormat: String

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: .now), to: Calendar.current.startOfDay(for: dueDate)).day ?? 0
    }
}

struct CourseGradeBreakdown: Codable, Hashable {
    let firstExamScore: Double?
    let firstExamMax: Double
    let secondExamScore: Double?
    let secondExamMax: Double
    let courseworkScore: Double?
    let courseworkMax: Double
    let finalExamScore: Double?
    let finalExamMax: Double

    var earnedSoFar: Double {
        (firstExamScore ?? 0) + (secondExamScore ?? 0) + (courseworkScore ?? 0) + (finalExamScore ?? 0)
    }

    var gradedMaxSoFar: Double {
        var total = 0.0
        if firstExamScore != nil { total += firstExamMax }
        if secondExamScore != nil { total += secondExamMax }
        if courseworkScore != nil { total += courseworkMax }
        if finalExamScore != nil { total += finalExamMax }
        return total
    }

    var projectedPercentage: Double {
        guard gradedMaxSoFar > 0 else { return 0 }
        return (earnedSoFar / gradedMaxSoFar) * 100.0
    }
}
