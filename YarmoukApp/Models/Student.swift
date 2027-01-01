import Foundation

// MARK: - Student Profile & Auth Session
struct StudentProfile: Identifiable, Codable, Hashable {
    let id: String               // Student ID e.g. "2022901045"
    let firstName: String
    let fullName: String
    let initials: String
    let email: String
    let faculty: String
    let department: String
    let major: String
    let degreeLevel: String      // بكالوريوس
    let studyPlan: String        // الخطة الدراسية 2022
    let advisorName: String
    let admissionType: String    // تنافس / موازي / مكرمة
    let sponsor: String          // نفقة خاصة / بعثة / منحة
    let currentYearNumber: Int   // 1..4
    let currentYearLabel: String // السنة الثالثة
    let currentSemesterLabel: String
    let cumulativeAverage: Double
    let completedHours: Int
    let requiredHours: Int
    let remainingHours: Int
    let registeredHoursThisTerm: Int
    let academicStanding: String // ممتاز / جيد جداً...
    let honorRollCount: Int
    let idValidUntil: String     // 09 / 2027
    let qrPayload: String
    let yearlyProgress: [YearlyProgress]
}

struct YearlyProgress: Identifiable, Codable, Hashable {
    enum Status: String, Codable, Hashable {
        case completed
        case current
        case upcoming
    }

    let id: Int
    let yearNumber: Int
    let label: String
    let completedHours: Int
    let targetHours: Int
    let status: Status

    var ratio: Double {
        guard targetHours > 0 else { return 0 }
        return min(1.0, max(0.0, Double(completedHours) / Double(targetHours)))
    }
}

struct AuthSession: Codable, Hashable {
    let studentID: String
    let sisToken: String
    let moodleToken: String
    let issuedAt: Date
    let expiresAt: Date
    let isMockSession: Bool

    var isExpired: Bool {
        Date.now >= expiresAt
    }
}
