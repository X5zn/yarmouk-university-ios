import Foundation

// MARK: - On-Device Persisted Real Student Data Snapshot (Zero Fake Defaults!)
// Stores strictly what was pulled directly from the logged-in student's real SIS & eLearning sessions.
// Completely wiped on Sign Out so another student on the same device starts 100% clean.

struct RealStudentSnapshot: Codable {
    var profile: StudentProfile?
    var courses: [Course] = []
    var transcript: TranscriptSummary?
    var financialSummary: FinancialSummary?
    var exams: [ExamScheduleItem] = []
    var notifications: [AppNotification] = []
    var sisSyncedAt: Date?
    var eLearningSyncedAt: Date?
    var sisConnected: Bool = false
    var eLearningConnected: Bool = false
}

enum RealStudentStore {
    private static let fileName = "yu_real_student_snapshot_v1.json"

    private static var fileURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        return support.appendingPathComponent(fileName)
    }

    static func load() -> RealStudentSnapshot? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        return try? dec.decode(RealStudentSnapshot.self, from: data)
    }

    static func save(_ snapshot: RealStudentSnapshot) {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        guard let data = try? enc.encode(snapshot) else { return }
        try? data.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    static func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
