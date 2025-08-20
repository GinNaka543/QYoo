import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var dataController: DataController
    @State private var selectedDate = Date()
    @State private var showingAddItem = false
    @State private var showingSuggestions = false
    @State private var showingDatePicker = false
    @State private var showingScheduleList = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 日付表示バー
                HStack {
                    Button(action: previousDay) {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundColor(.blue)
                    }
                    .padding(.leading)
                    
                    Spacer()
                    
                    Button(action: { showingDatePicker = true }) {
                        HStack {
                            Image(systemName: "calendar")
                            Text(dateFormatter.string(from: selectedDate))
                                .font(.headline)
                        }
                    }
                    .foregroundColor(.primary)
                    
                    Spacer()
                    
                    Button(action: nextDay) {
                        Image(systemName: "chevron.right")
                            .font(.title3)
                            .foregroundColor(.blue)
                    }
                    .padding(.trailing)
                }
                .padding(.vertical, 10)
                .background(Color.gray.opacity(0.05))
                
                // メインコンテンツ
                ScrollView {
                    VStack(spacing: 20) {
                        // 円形スケジュール（常に表示）
                        CircularScheduleView(schedule: dataController.getSchedule(for: selectedDate))
                            .frame(height: 320)  // 高さを少し小さく
                            .padding(.horizontal, 20)  // 左右の余白を明示的に設定
                        
                        if let schedule = dataController.getSchedule(for: selectedDate) {
                            // 休養バランスと疲労度
                            HStack(spacing: 15) {
                                RestBalanceCompactCard(schedule: schedule)
                                FatigueLevelCompactCard(schedule: schedule)
                            }
                            .padding(.horizontal)
                            
                            // スケジュールリスト（タップで展開）
                            VStack(alignment: .leading, spacing: 10) {
                                Button(action: { withAnimation { showingScheduleList.toggle() } }) {
                                    HStack {
                                        Text("スケジュール詳細")
                                            .font(.headline)
                                        Spacer()
                                        Image(systemName: showingScheduleList ? "chevron.up" : "chevron.down")
                                            .font(.caption)
                                    }
                                    .foregroundColor(.primary)
                                }
                                .padding(.horizontal)
                                
                                if showingScheduleList {
                                    ForEach(schedule.items.sorted { $0.startTime < $1.startTime }) { item in
                                        CompactScheduleItemCard(item: item)
                                    }
                                }
                            }
                            .padding(.bottom)
                        } else {
                            // スケジュールがない場合のアクションボタン
                            VStack(spacing: 15) {
                                Text("スケジュールが登録されていません")
                                    .font(.headline)
                                    .foregroundColor(.gray)
                                
                                Button(action: {
                                    let newSchedule = EmptyScheduleView.createDefaultSchedule(for: selectedDate)
                                    dataController.addSchedule(newSchedule)
                                }) {
                                    Label("デフォルトスケジュールを作成", systemImage: "wand.and.stars")
                                        .padding()
                                        .background(Color.green)
                                        .foregroundColor(.white)
                                        .cornerRadius(10)
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("QYoo!")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showingAddItem = true }) {
                            Label("予定を追加", systemImage: "plus.circle")
                        }
                        
                        Button(action: { showingSuggestions = true }) {
                            Label("休養提案", systemImage: "lightbulb")
                        }
                        
                        Button(action: { selectedDate = Date() }) {
                            Label("今日に戻る", systemImage: "calendar.badge.clock")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddItem) {
                AddScheduleItemView(date: selectedDate)
            }
            .sheet(isPresented: $showingSuggestions) {
                RestSuggestionsView(date: selectedDate)
            }
            .sheet(isPresented: $showingDatePicker) {
                DatePickerSheet(selectedDate: $selectedDate, isPresented: $showingDatePicker)
            }
        }
    }
    
    private func previousDay() {
        withAnimation {
            selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) ?? selectedDate
        }
    }
    
    private func nextDay() {
        withAnimation {
            selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) ?? selectedDate
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日(E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }
}

struct DatePickerSheet: View {
    @Binding var selectedDate: Date
    @Binding var isPresented: Bool
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker(
                    "日付を選択",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(GraphicalDatePickerStyle())
                .padding()
                
                Spacer()
            }
            .navigationTitle("日付選択")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("キャンセル") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("完了") {
                        isPresented = false
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

struct CompactScheduleItemCard: View {
    let item: ScheduleItem
    
    var body: some View {
        HStack(spacing: 12) {
            // 時間
            VStack(spacing: 2) {
                Text(timeFormatter.string(from: item.startTime))
                    .font(.caption2)
                Text(timeFormatter.string(from: item.endTime))
                    .font(.caption2)
            }
            .foregroundColor(.gray)
            .frame(width: 45)
            
            // アクティビティアイコン
            Image(systemName: item.activityType.icon)
                .font(.body)
                .foregroundColor(.blue)
                .frame(width: 25)
            
            // タイトルと休養タイプ
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline)
                    .lineLimit(1)
                
                if !item.restTypesEnum.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(item.restTypesEnum.prefix(3), id: \.self) { restType in
                            HStack(spacing: 2) {
                                Image(systemName: restType.icon)
                                    .font(.caption2)
                                Text(restType.rawValue)
                                    .font(.caption2)
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(restType.color.opacity(0.15))
                            .foregroundColor(restType.color)
                            .cornerRadius(4)
                        }
                    }
                }
            }
            
            Spacer()
            
            // 完了状態
            if item.isCompleted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.body)
                    .foregroundColor(.green)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color.gray.opacity(0.02))
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}

struct RestBalanceCompactCard: View {
    let schedule: DailySchedule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("休養バランス", systemImage: "chart.pie")
                .font(.caption)
                .fontWeight(.semibold)
            
            let balance = schedule.restTypeBalance
            let activeTypes = RestType.allCases.filter { balance[$0] != nil && balance[$0]! > 0 }
            
            if activeTypes.isEmpty {
                Text("未設定")
                    .font(.caption)
                    .foregroundColor(.gray)
            } else {
                HStack(spacing: 8) {
                    ForEach(activeTypes.prefix(4)) { restType in
                        VStack(spacing: 2) {
                            Image(systemName: restType.icon)
                                .font(.caption)
                                .foregroundColor(restType.color)
                            
                            if let duration = balance[restType] {
                                Text("\(Int(duration / 3600))h")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    if activeTypes.count > 4 {
                        Text("+\(activeTypes.count - 4)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.green.opacity(0.05))
        .cornerRadius(10)
    }
}

struct FatigueLevelCompactCard: View {
    let schedule: DailySchedule
    @State private var fatigueLevel: Int
    @EnvironmentObject var dataController: DataController
    
    init(schedule: DailySchedule) {
        self.schedule = schedule
        self._fatigueLevel = State(initialValue: schedule.fatigueLevel)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("疲労感", systemImage: "battery.25")
                .font(.caption)
                .fontWeight(.semibold)
            
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { level in
                    Circle()
                        .fill(level <= (fatigueLevel + 1) / 2 ? fatigueLevelColor : Color.gray.opacity(0.2))
                        .frame(width: 12, height: 12)
                        .onTapGesture {
                            let newLevel = level * 2 - 1
                            fatigueLevel = newLevel
                            var updatedSchedule = schedule
                            updatedSchedule.fatigueLevel = newLevel
                            dataController.updateSchedule(updatedSchedule)
                        }
                }
            }
            
            Text(fatigueLevelText)
                .font(.caption2)
                .foregroundColor(fatigueLevelColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.orange.opacity(0.05))
        .cornerRadius(10)
    }
    
    var fatigueLevelColor: Color {
        if fatigueLevel <= 3 {
            return .green
        } else if fatigueLevel <= 6 {
            return .yellow
        } else {
            return .red
        }
    }
    
    var fatigueLevelText: String {
        if fatigueLevel <= 3 {
            return "良好"
        } else if fatigueLevel <= 6 {
            return "普通"
        } else {
            return "要注意"
        }
    }
}

struct EmptyScheduleView: View {
    let date: Date
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("スケジュールが登録されていません")
                .font(.title3)
                .foregroundColor(.gray)
            
            Button(action: {
                let newSchedule = Self.createDefaultSchedule(for: date)
                dataController.addSchedule(newSchedule)
            }) {
                Label("デフォルトスケジュールを作成", systemImage: "wand.and.stars")
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
    
    static func createDefaultSchedule(for date: Date) -> DailySchedule {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        
        var items: [ScheduleItem] = []
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 7, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 8, to: startOfDay)!,
            title: "朝食・準備",
            activityType: .meal,
            restTypes: [.nutrition]
        ))
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 9, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 12, to: startOfDay)!,
            title: "午前の仕事",
            activityType: .work,
            restTypes: []
        ))
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 12, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 13, to: startOfDay)!,
            title: "昼食",
            activityType: .meal,
            restTypes: [.nutrition, .socializing]
        ))
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 13, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 18, to: startOfDay)!,
            title: "午後の仕事",
            activityType: .work,
            restTypes: []
        ))
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 19, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 20, to: startOfDay)!,
            title: "夕食",
            activityType: .meal,
            restTypes: [.nutrition]
        ))
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 20, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 22, to: startOfDay)!,
            title: "自由時間",
            activityType: .hobby,
            restTypes: [.entertainment, .creative]
        ))
        
        items.append(ScheduleItem(
            startTime: calendar.date(byAdding: .hour, value: 23, to: startOfDay)!,
            endTime: calendar.date(byAdding: .hour, value: 7, to: calendar.date(byAdding: .day, value: 1, to: startOfDay)!)!,
            title: "睡眠",
            activityType: .sleep,
            restTypes: [.rest]
        ))
        
        return DailySchedule(date: date, items: items)
    }
}

// 削除: 古いビュー定義は全て削除しました