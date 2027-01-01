import Foundation
import Observation

@Observable
final class CoursesViewModel {
    var searchText: String = ""

    func filteredCourses(from all: [Course]) -> [Course] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return all }
        return all.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.code.localizedCaseInsensitiveContains(query) ||
            $0.professorName.localizedCaseInsensitiveContains(query)
        }
    }
}
