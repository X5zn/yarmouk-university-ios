import Foundation
import Observation

@Observable
final class TranscriptViewModel {
    var expandedSemesterIds: Set<String> = ["sem5"]
    var selectedChartSemesterIndex: Int? = nil

    func toggleExpanded(_ id: String) {
        if expandedSemesterIds.contains(id) {
            expandedSemesterIds.remove(id)
        } else {
            expandedSemesterIds.insert(id)
        }
    }

    func makeInitialSimulatorItems(from courses: [Course]) -> [WhatIfCourseInput] {
        courses.map { course in
            let base = course.gradeBreakdown.projectedPercentage
            let rounded = base > 0 ? min(100, max(50, base.rounded())) : 85
            return WhatIfCourseInput(
                id: course.id,
                code: course.code,
                title: course.title,
                creditHours: course.creditHours,
                expectedScore: rounded,
                baselineScore: rounded
            )
        }
    }
}
