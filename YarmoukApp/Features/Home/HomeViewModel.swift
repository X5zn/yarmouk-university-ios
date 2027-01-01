import Foundation
import Observation

@Observable
final class HomeViewModel {
    func course(for lecture: LectureSlot, in appState: AppState) -> Course? {
        appState.courses.first(where: { $0.id == lecture.courseId })
    }
}
