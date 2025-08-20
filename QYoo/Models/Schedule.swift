import Foundation

struct ScheduleItem: Identifiable, Codable {
    let id: UUID
    var startTime: Date
    var endTime: Date
    var title: String
    var activityType: ActivityType
    var restTypes: [String]
    var isCompleted: Bool
    var notes: String
    
    init(id: UUID = UUID(), startTime: Date, endTime: Date, title: String, activityType: ActivityType, restTypes: [RestType], isCompleted: Bool = false, notes: String = "") {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.title = title
        self.activityType = activityType
        self.restTypes = restTypes.map { $0.rawValue }
        self.isCompleted = isCompleted
        self.notes = notes
    }
    
    var restTypesEnum: [RestType] {
        restTypes.compactMap { RestType(rawValue: $0) }
    }
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
    
    var durationString: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)時間\(minutes)分"
        } else {
            return "\(minutes)分"
        }
    }
}

enum ActivityType: String, CaseIterable, Codable {
    case work = "仕事"
    case commute = "通勤"
    case meal = "食事"
    case rest = "休憩"
    case sleep = "睡眠"
    case exercise = "運動"
    case hobby = "趣味"
    case housework = "家事"
    case socializing = "交流"
    case other = "その他"
    
    var icon: String {
        switch self {
        case .work: return "briefcase"
        case .commute: return "tram"
        case .meal: return "fork.knife"
        case .rest: return "pause.circle"
        case .sleep: return "bed.double"
        case .exercise: return "figure.run"
        case .hobby: return "gamecontroller"
        case .housework: return "house"
        case .socializing: return "person.2"
        case .other: return "ellipsis.circle"
        }
    }
    
    var suggestedRestTypes: [RestType] {
        switch self {
        case .work:
            return []
        case .commute:
            return [.rest, .entertainment]
        case .meal:
            return [.nutrition, .socializing]
        case .rest:
            return [.rest, .exercise, .socializing]
        case .sleep:
            return [.rest]
        case .exercise:
            return [.exercise]
        case .hobby:
            return [.entertainment, .creative]
        case .housework:
            return [.change, .exercise]
        case .socializing:
            return [.socializing]
        case .other:
            return RestType.allCases
        }
    }
}

struct DailySchedule: Identifiable, Codable {
    let id: UUID
    var date: Date
    var items: [ScheduleItem]
    var fatigueLevel: Int
    var notes: String
    
    init(id: UUID = UUID(), date: Date, items: [ScheduleItem], fatigueLevel: Int = 5, notes: String = "") {
        self.id = id
        self.date = date
        self.items = items
        self.fatigueLevel = fatigueLevel
        self.notes = notes
    }
    
    var workHours: TimeInterval {
        items.filter { $0.activityType == .work }
            .reduce(0) { $0 + $1.duration }
    }
    
    var intervalBetweenWork: TimeInterval? {
        let workItems = items.filter { $0.activityType == .work }
            .sorted { $0.startTime < $1.startTime }
        
        guard workItems.count >= 2,
              let lastWork = workItems.last,
              let firstWork = workItems.first else { return nil }
        
        let nextDayFirstWork = Calendar.current.date(byAdding: .day, value: 1, to: firstWork.startTime) ?? firstWork.startTime
        return nextDayFirstWork.timeIntervalSince(lastWork.endTime)
    }
    
    var restTypeBalance: [RestType: TimeInterval] {
        var balance: [RestType: TimeInterval] = [:]
        for item in items {
            for restType in item.restTypesEnum {
                balance[restType, default: 0] += item.duration
            }
        }
        return balance
    }
}