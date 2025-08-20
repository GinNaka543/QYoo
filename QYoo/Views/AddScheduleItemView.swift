import SwiftUI

struct AddScheduleItemView: View {
    let date: Date
    @EnvironmentObject var dataController: DataController
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var activityType: ActivityType = .other
    @State private var selectedRestTypes: Set<RestType> = []
    @State private var notes = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("基本情報") {
                    TextField("タイトル", text: $title)
                    
                    Picker("活動タイプ", selection: $activityType) {
                        ForEach(ActivityType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                }
                
                Section("時間設定") {
                    DatePicker("開始時間", selection: $startTime, displayedComponents: .hourAndMinute)
                    DatePicker("終了時間", selection: $endTime, displayedComponents: .hourAndMinute)
                }
                
                Section("休養タイプ") {
                    if !activityType.suggestedRestTypes.isEmpty {
                        HStack {
                            Image(systemName: "lightbulb.fill")
                                .foregroundColor(.yellow)
                            Text("推奨: \(activityType.suggestedRestTypes.map { $0.rawValue }.joined(separator: "、"))")
                                .font(.caption)
                        }
                    }
                    
                    ForEach(RestType.allCases) { restType in
                        HStack {
                            Image(systemName: restType.icon)
                                .foregroundColor(restType.color)
                            
                            Text(restType.rawValue)
                            
                            Spacer()
                            
                            if selectedRestTypes.contains(restType) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if selectedRestTypes.contains(restType) {
                                selectedRestTypes.remove(restType)
                            } else {
                                selectedRestTypes.insert(restType)
                            }
                        }
                    }
                }
                
                Section("メモ") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("スケジュール追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveScheduleItem()
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
        .onAppear {
            let suggestedTypes = activityType.suggestedRestTypes
            selectedRestTypes = Set(suggestedTypes)
        }
    }
    
    func saveScheduleItem() {
        let newItem = ScheduleItem(
            startTime: startTime,
            endTime: endTime,
            title: title,
            activityType: activityType,
            restTypes: Array(selectedRestTypes),
            isCompleted: false,
            notes: notes
        )
        
        var schedule = dataController.getSchedule(for: date) ?? DailySchedule(date: date, items: [])
        schedule.items.append(newItem)
        
        if dataController.getSchedule(for: date) != nil {
            dataController.updateSchedule(schedule)
        } else {
            dataController.addSchedule(schedule)
        }
    }
}