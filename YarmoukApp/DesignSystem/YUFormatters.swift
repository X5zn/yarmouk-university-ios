import Foundation

// MARK: - Native Arabic Time, Date & Academic Number Formatters
enum YUFormatters {
    private static let arabicLocale = Locale(identifier: "ar_JO")

    /// Formats hour (0-23) and minute (0-59) into native Arabic 12-hour format: e.g. "4:30 م" or "10:00 ص"
    static func arabicTime(hour: Int, minute: Int) -> String {
        let isPM = hour >= 12
        let hour12 = hour % 12 == 0 ? 12 : hour % 12
        let period = isPM ? "م" : "ص"
        return String(format: "%d:%02d %@", hour12, minute, period)
    }

    static func arabicTime(from date: Date) -> String {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        return arabicTime(hour: comps.hour ?? 0, minute: comps.minute ?? 0)
    }

    static func arabicTimeRange(startHour: Int, startMinute: Int, endHour: Int, endMinute: Int) -> String {
        "\(arabicTime(hour: startHour, minute: startMinute)) – \(arabicTime(hour: endHour, minute: endMinute))"
    }

    static func minutesCountdown(_ minutes: Int) -> String {
        if minutes <= 0 {
            return YUStrings.Home.nowLive
        } else if minutes < 60 {
            return "بعد \(minutes) د"
        } else {
            let h = minutes / 60
            let m = minutes % 60
            if m == 0 {
                return h == 1 ? "بعد ساعة" : "بعد \(h) س"
            }
            return "بعد \(h) س و\(m) د"
        }
    }

    static func arabicDayHeader(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = arabicLocale
        formatter.dateFormat = "EEEE، d MMMM"
        return formatter.string(from: date)
    }

    static func arabicShortDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = arabicLocale
        formatter.dateFormat = "d MMM yyyy"
        return formatter.string(from: date)
    }

    static func arabicRelativeTimestamp(for date: Date, relativeTo now: Date = .now) -> String {
        let diff = Int(now.timeIntervalSince(date))
        if diff < 60 { return "الآن" }
        if diff < 3600 { return "منذ \(diff / 60) د" }
        if diff < 86400 { return "منذ \(diff / 3600) س" }
        let days = diff / 86400
        if days == 1 { return "أمس" }
        if days == 2 { return "منذ يومين" }
        if days <= 10 { return "منذ \(days) أيام" }
        return arabicShortDate(for: date)
    }

    static func percentage(_ value: Double, decimals: Int = 1) -> String {
        String(format: "%.\(decimals)f%%", value)
    }

    static func lectureCountLabel(_ count: Int) -> String {
        switch count {
        case 0:  return "لا محاضرات"
        case 1:  return "محاضرة واحدة"
        case 2:  return "محاضرتان"
        case 3...10: return "\(count) محاضرات"
        default: return "\(count) محاضرة"
        }
    }

    static func daysCountdownText(days: Int) -> String {
        if days < 0 { return "انتهى" }
        if days == 0 { return "اليوم" }
        if days == 1 { return "غداً" }
        if days == 2 { return "بعد يومين" }
        if days <= 10 { return "بعد \(days) أيام" }
        return "بعد \(days) يوماً"
    }

    static func currencyJOD(_ amount: Double) -> String {
        String(format: "%.2f د.أ", amount)
    }

    /// Yarmouk University Official Undergraduate Cumulative Classification
    static func cumulativeStanding(for average: Double) -> String {
        switch average {
        case 84.0...:        return "امتياز"
        case 76.0..<84.0:    return "جيد جداً"
        case 68.0..<76.0:    return "جيد"
        case 60.0..<68.0:    return "مقبول"
        default:             return "تحت المراقبة"
        }
    }

    /// Yarmouk University Official Individual Course Classification
    static func courseRating(for score: Double) -> String {
        switch score {
        case 90.0...:        return "ممتاز"
        case 80.0..<90.0:    return "جيد جداً"
        case 70.0..<80.0:    return "جيد"
        case 60.0..<70.0:    return "مقبول"
        case 50.0..<60.0:    return "ضعيف"
        default:             return "راسب"
        }
    }

    /// Maps WeekdayInt (Calendar Sunday = 1 ... Thursday = 5)
    static func arabicWeekdayName(_ weekday: Int) -> String {
        switch weekday {
        case 1: return "الأحد"
        case 2: return "الاثنين"
        case 3: return "الثلاثاء"
        case 4: return "الأربعاء"
        case 5: return "الخميس"
        case 6: return "الجمعة"
        case 7: return "السبت"
        default: return ""
        }
    }

    static func arabicShortWeekday(_ weekday: Int) -> String {
        switch weekday {
        case 1: return "أحد"
        case 2: return "اثن"
        case 3: return "ثلا"
        case 4: return "أرب"
        case 5: return "خمي"
        default: return ""
        }
    }
}
