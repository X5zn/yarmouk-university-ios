import Foundation

// MARK: - Phase 2 Parser Hooks for Yarmouk SIS (ASP.NET/HTML) & Moodle (REST/HTML)
// In Phase 2, wire SwiftSoup or dedicated JSON DTOs into these stateless parsers.

enum YUHTMLParserStub {
    /// Extract ASP.NET `__VIEWSTATE`, `__EVENTVALIDATION`, or Moodle `logintoken`
    static func extractHiddenInput(named inputName: String, from html: String) -> String? {
        let escaped = NSRegularExpression.escapedPattern(for: inputName)
        let pattern = #"name="\#(escaped)"[^>]*value="([^"]*)""#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let range = Range(match.range(at: 1), in: html) else {
            return nil
        }
        return String(html[range])
    }

    static func parseStudentProfile(fromSISHtml html: String) throws -> StudentProfile {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Profile Parser")
    }

    static func parseScheduleAndCourses(fromSISHtml html: String) throws -> [Course] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Schedule Parser")
    }

    static func parseTranscript(fromSISHtml html: String) throws -> TranscriptSummary {
        throw YUNetworkError.endpointNotConfigured(endpoint: "SIS Transcript Parser")
    }

    static func parseMoodleMaterials(fromJSON data: Data) throws -> [CourseMaterial] {
        throw YUNetworkError.endpointNotConfigured(endpoint: "Moodle core_course_get_contents")
    }
}
