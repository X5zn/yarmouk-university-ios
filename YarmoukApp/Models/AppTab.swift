import SwiftUI

// MARK: - Primary 4-Tab Navigation Enum (Exact Video Layout + Separate Search Circle)
enum AppTab: String, CaseIterable, Identifiable {
    case home
    case schedule
    case news
    case summary
    case account

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home:     return YUStrings.Tabs.home
        case .schedule: return YUStrings.Tabs.schedule
        case .news:     return YUStrings.Tabs.news
        case .summary:  return YUStrings.Tabs.summary
        case .account:  return YUStrings.Tabs.account
        }
    }

    var systemImage: String {
        switch self {
        case .home:     return "house"
        case .schedule: return "calendar"
        case .news:     return "newspaper"
        case .summary:  return "doc.text"
        case .account:  return "person"
        }
    }

    var selectedSystemImage: String {
        switch self {
        case .home:     return "house.fill"
        case .schedule: return "calendar"
        case .news:     return "newspaper.fill"
        case .summary:  return "doc.text.fill"
        case .account:  return "person.fill"
        }
    }
}

// MARK: - Theme Mode Preference
enum ThemePreference: String, CaseIterable, Identifiable, Codable {
    case light
    case dark
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light:  return YUStrings.Profile.themeLight
        case .dark:   return YUStrings.Profile.themeDark
        case .system: return YUStrings.Profile.themeSystem
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .light:  return .light
        case .dark:   return .dark
        case .system: return nil
        }
    }

    var icon: String {
        switch self {
        case .light:  return "sun.max.fill"
        case .dark:   return "moon.stars.fill"
        case .system: return "circle.lefthalf.filled"
        }
    }
}

// MARK: - Course Detail Sub-Sections
enum CourseDetailSection: String, CaseIterable, Identifiable {
    case materials
    case announcements
    case assignments
    case grades

    var id: String { rawValue }

    var title: String {
        switch self {
        case .materials:     return YUStrings.Courses.tabMaterials
        case .announcements: return YUStrings.Courses.tabAnnouncements
        case .assignments:   return YUStrings.Courses.tabAssignments
        case .grades:        return YUStrings.Courses.tabGrades
        }
    }

    var icon: String {
        switch self {
        case .materials:     return "doc.text.fill"
        case .announcements: return "megaphone.fill"
        case .assignments:   return "checklist"
        case .grades:        return "chart.bar.fill"
        }
    }
}

// MARK: - Data Load State
enum LoadableState<T> {
    case idle
    case loading
    case loaded(T)
    case empty
    case failed(String)
}
