import Foundation
import Observation

@Observable
final class ScheduleViewModel {
    enum Mode: String, CaseIterable, Identifiable {
        case day
        case week
        var id: String { rawValue }
        var title: String {
            self == .day ? YUStrings.Schedule.dayMode : YUStrings.Schedule.weekMode
        }
    }

    var mode: Mode = .day
    var selectedWeekday: Int = 1
    var selectedBuildingForSheet: CampusBuilding?
    var selectedRoomTitle: String = ""

    let weekdays = [1, 2, 3, 4, 5] // الأحد -> الخميس

    init() {
        let calWeekday = Calendar.current.component(.weekday, from: .now)
        selectedWeekday = (1...5).contains(calWeekday) ? calWeekday : 1
    }
}
