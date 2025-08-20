import CoreData
import Foundation

class DataController: ObservableObject {
    let container = NSPersistentContainer(name: "QYoo")
    
    @Published var schedules: [DailySchedule] = []
    @Published var userSettings = UserSettings()
    
    init() {
        container.loadPersistentStores { description, error in
            if let error = error {
                print("Core Data failed to load: \(error.localizedDescription)")
            }
        }
        loadSettings()
        loadSchedules()
    }
    
    func save() {
        do {
            try container.viewContext.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
    
    func saveSettings() {
        if let encoded = try? JSONEncoder().encode(userSettings) {
            UserDefaults.standard.set(encoded, forKey: "userSettings")
        }
    }
    
    func loadSettings() {
        if let data = UserDefaults.standard.data(forKey: "userSettings"),
           let settings = try? JSONDecoder().decode(UserSettings.self, from: data) {
            userSettings = settings
        }
    }
    
    func saveSchedules() {
        if let encoded = try? JSONEncoder().encode(schedules) {
            UserDefaults.standard.set(encoded, forKey: "schedules")
        }
    }
    
    func loadSchedules() {
        if let data = UserDefaults.standard.data(forKey: "schedules"),
           let loadedSchedules = try? JSONDecoder().decode([DailySchedule].self, from: data) {
            schedules = loadedSchedules
        }
    }
    
    func addSchedule(_ schedule: DailySchedule) {
        schedules.append(schedule)
        saveSchedules()
    }
    
    func updateSchedule(_ schedule: DailySchedule) {
        if let index = schedules.firstIndex(where: { $0.id == schedule.id }) {
            schedules[index] = schedule
            saveSchedules()
        }
    }
    
    func getSchedule(for date: Date) -> DailySchedule? {
        let calendar = Calendar.current
        return schedules.first { schedule in
            calendar.isDate(schedule.date, inSameDayAs: date)
        }
    }
    
    func createOrGetSchedule(for date: Date) -> DailySchedule {
        if let existing = getSchedule(for: date) {
            return existing
        }
        let newSchedule = DailySchedule(date: date, items: [])
        addSchedule(newSchedule)
        return newSchedule
    }
}