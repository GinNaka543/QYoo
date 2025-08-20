import Foundation

struct UserSettings: Codable {
    var hasCompletedOnboarding: Bool = false
    var trialStartDate: Date = Date()
    var isPremium: Bool = false
    var notificationEnabled: Bool = true
    var tipsFrequency: TipsFrequency = .normal
    var targetWorkHours: TimeInterval = 8 * 3600
    var targetIntervalHours: TimeInterval = 11 * 3600
    var preferredWakeTime: Date = Calendar.current.date(from: DateComponents(hour: 7, minute: 0)) ?? Date()
    var preferredSleepTime: Date = Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date()
    
    var trialDaysRemaining: Int {
        let days = Calendar.current.dateComponents([.day], from: trialStartDate, to: Date()).day ?? 0
        return max(0, 40 - days)
    }
    
    var isTrialExpired: Bool {
        trialDaysRemaining <= 0 && !isPremium
    }
}

enum TipsFrequency: String, CaseIterable, Codable {
    case high = "高頻度"
    case normal = "通常"
    case low = "低頻度"
    case off = "オフ"
    
    var intervalHours: Int? {
        switch self {
        case .high: return 2
        case .normal: return 6
        case .low: return 12
        case .off: return nil
        }
    }
}