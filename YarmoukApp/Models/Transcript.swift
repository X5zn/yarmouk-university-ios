import Foundation

// MARK: - Academic Transcript, Honor Roll & GPA Simulator Models
struct TranscriptSummary: Codable, Hashable {
    let cumulativeAverage: Double
    let earnedHours: Int
    let remainingHours: Int
    let totalRequiredHours: Int
    let academicStanding: String
    let honorRollCount: Int
    let semesters: [SemesterRecord]
}

struct SemesterRecord: Identifiable, Codable, Hashable {
    let id: String
    let title: String            // e.g. "الفصل الأول 2025/2026"
    let shortLabel: String       // e.g. "أول 25/26"
    let orderIndex: Int
    let semesterAverage: Double
    let earnedHours: Int
    let isHonorRoll: Bool        // >= 84% with >= 12 credit hours per YU bylaws
    let courses: [CourseGradeRecord]
}

struct CourseGradeRecord: Identifiable, Codable, Hashable {
    let id: String
    let code: String
    let title: String
    let creditHours: Int
    let score: Int
    let rating: String           // ممتاز / جيد جداً / جيد / مقبول
}

struct WhatIfCourseInput: Identifiable, Hashable {
    let id: String
    let code: String
    let title: String
    let creditHours: Int
    var expectedScore: Double
    let baselineScore: Double
}
