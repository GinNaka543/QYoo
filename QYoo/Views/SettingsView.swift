import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject var dataController: DataController
    @State private var showingPurchaseView = false
    @State private var showingResetAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                SubscriptionSection()
                
                NotificationSection()
                
                DefaultScheduleSection()
                
                TipsFrequencySection()
                
                DataManagementSection()
                
                AboutSection()
            }
            .navigationTitle("設定")
        }
        .sheet(isPresented: $showingPurchaseView) {
            PurchaseView()
        }
        .alert("データをリセット", isPresented: $showingResetAlert) {
            Button("キャンセル", role: .cancel) { }
            Button("リセット", role: .destructive) {
                resetAllData()
            }
        } message: {
            Text("すべてのデータが削除されます。この操作は取り消せません。")
        }
    }
    
    func resetAllData() {
        dataController.schedules = []
        dataController.userSettings = UserSettings()
        dataController.saveSchedules()
        dataController.saveSettings()
    }
}

struct SubscriptionSection: View {
    @EnvironmentObject var dataController: DataController
    @State private var showingPurchaseView = false
    
    var body: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(dataController.userSettings.isPremium ? "プレミアム会員" : "無料トライアル")
                            .font(.headline)
                        
                        if !dataController.userSettings.isPremium {
                            Text("残り\(dataController.userSettings.trialDaysRemaining)日")
                                .font(.caption)
                                .foregroundColor(dataController.userSettings.trialDaysRemaining <= 7 ? .red : .gray)
                        }
                    }
                    
                    Spacer()
                    
                    if dataController.userSettings.isPremium {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.green)
                    } else {
                        Text("¥600/月")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                if !dataController.userSettings.isPremium {
                    Text("40日間の無料トライアル後、月額600円でご利用いただけます")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Button(action: { showingPurchaseView = true }) {
                        Text("プレミアムにアップグレード")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
            }
        } header: {
            Text("サブスクリプション")
        }
        .sheet(isPresented: $showingPurchaseView) {
            PurchaseView()
        }
    }
}

struct NotificationSection: View {
    @EnvironmentObject var dataController: DataController
    @State private var notificationEnabled: Bool
    @State private var morningReminderTime: Date
    @State private var eveningReminderTime: Date
    
    init() {
        let settings = UserDefaults.standard
        self._notificationEnabled = State(initialValue: settings.bool(forKey: "notificationEnabled"))
        
        let calendar = Calendar.current
        let defaultMorning = calendar.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
        let defaultEvening = calendar.date(from: DateComponents(hour: 20, minute: 0)) ?? Date()
        
        self._morningReminderTime = State(initialValue: defaultMorning)
        self._eveningReminderTime = State(initialValue: defaultEvening)
    }
    
    var body: some View {
        Section {
            Toggle("通知を有効にする", isOn: $notificationEnabled)
                .onChange(of: notificationEnabled) { value in
                    dataController.userSettings.notificationEnabled = value
                    dataController.saveSettings()
                    if value {
                        requestNotificationPermission()
                    }
                }
            
            if notificationEnabled {
                DatePicker("朝のリマインダー", selection: $morningReminderTime, displayedComponents: .hourAndMinute)
                
                DatePicker("夜のリマインダー", selection: $eveningReminderTime, displayedComponents: .hourAndMinute)
            }
        } header: {
            Text("通知設定")
        }
    }
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                scheduleNotifications()
            }
        }
    }
    
    func scheduleNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        let morningContent = UNMutableNotificationContent()
        morningContent.title = "おはようございます"
        morningContent.body = "今日も攻めの休養で活力を高めましょう！"
        morningContent.sound = .default
        
        let morningComponents = Calendar.current.dateComponents([.hour, .minute], from: morningReminderTime)
        let morningTrigger = UNCalendarNotificationTrigger(dateMatching: morningComponents, repeats: true)
        let morningRequest = UNNotificationRequest(identifier: "morning", content: morningContent, trigger: morningTrigger)
        
        let eveningContent = UNMutableNotificationContent()
        eveningContent.title = "今日の振り返り"
        eveningContent.body = "今日の疲労感を記録しましょう"
        eveningContent.sound = .default
        
        let eveningComponents = Calendar.current.dateComponents([.hour, .minute], from: eveningReminderTime)
        let eveningTrigger = UNCalendarNotificationTrigger(dateMatching: eveningComponents, repeats: true)
        let eveningRequest = UNNotificationRequest(identifier: "evening", content: eveningContent, trigger: eveningTrigger)
        
        UNUserNotificationCenter.current().add(morningRequest)
        UNUserNotificationCenter.current().add(eveningRequest)
    }
}

struct DefaultScheduleSection: View {
    @EnvironmentObject var dataController: DataController
    @State private var wakeTime: Date
    @State private var sleepTime: Date
    @State private var targetWorkHours: Double
    
    init() {
        let calendar = Calendar.current
        let defaultWake = calendar.date(from: DateComponents(hour: 7, minute: 0)) ?? Date()
        let defaultSleep = calendar.date(from: DateComponents(hour: 23, minute: 0)) ?? Date()
        
        self._wakeTime = State(initialValue: defaultWake)
        self._sleepTime = State(initialValue: defaultSleep)
        self._targetWorkHours = State(initialValue: 8)
    }
    
    var body: some View {
        Section {
            DatePicker("起床時間", selection: $wakeTime, displayedComponents: .hourAndMinute)
                .onChange(of: wakeTime) { value in
                    dataController.userSettings.preferredWakeTime = value
                    dataController.saveSettings()
                }
            
            DatePicker("就寝時間", selection: $sleepTime, displayedComponents: .hourAndMinute)
                .onChange(of: sleepTime) { value in
                    dataController.userSettings.preferredSleepTime = value
                    dataController.saveSettings()
                }
            
            HStack {
                Text("目標勤務時間")
                Spacer()
                Text("\(Int(targetWorkHours))時間")
                    .foregroundColor(.gray)
            }
            
            Slider(value: $targetWorkHours, in: 4...12, step: 1)
                .onChange(of: targetWorkHours) { value in
                    dataController.userSettings.targetWorkHours = value * 3600
                    dataController.saveSettings()
                }
        } header: {
            Text("デフォルトスケジュール")
        }
    }
}

struct TipsFrequencySection: View {
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        Section {
            Picker("表示頻度", selection: $dataController.userSettings.tipsFrequency) {
                ForEach(TipsFrequency.allCases, id: \.self) { frequency in
                    Text(frequency.rawValue).tag(frequency)
                }
            }
            .onChange(of: dataController.userSettings.tipsFrequency) { _ in
                dataController.saveSettings()
            }
            
            if dataController.userSettings.tipsFrequency != .off {
                HStack {
                    Image(systemName: "info.circle")
                        .foregroundColor(.blue)
                    Text("豆知識は画面上部に表示されます")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        } header: {
            Text("豆知識")
        }
    }
}

struct DataManagementSection: View {
    @State private var showingExportAlert = false
    @State private var showingResetAlert = false
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        Section {
            Button(action: { showingExportAlert = true }) {
                Label("データをエクスポート", systemImage: "square.and.arrow.up")
            }
            
            Button(action: { showingResetAlert = true }) {
                Label("すべてのデータをリセット", systemImage: "trash")
                    .foregroundColor(.red)
            }
        } header: {
            Text("データ管理")
        }
        .alert("データをエクスポート", isPresented: $showingExportAlert) {
            Button("OK") { }
        } message: {
            Text("この機能は今後のアップデートで追加予定です")
        }
        .alert("データをリセット", isPresented: $showingResetAlert) {
            Button("キャンセル", role: .cancel) { }
            Button("リセット", role: .destructive) {
                dataController.schedules = []
                dataController.userSettings = UserSettings()
                dataController.saveSchedules()
                dataController.saveSettings()
            }
        } message: {
            Text("すべてのデータが削除されます。この操作は取り消せません。")
        }
    }
}

struct AboutSection: View {
    var body: some View {
        Section {
            HStack {
                Text("バージョン")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.gray)
            }
            
            Link(destination: URL(string: "https://qyoo.app/terms")!) {
                Label("利用規約", systemImage: "doc.text")
            }
            
            Link(destination: URL(string: "https://qyoo.app/privacy")!) {
                Label("プライバシーポリシー", systemImage: "lock.shield")
            }
            
            Link(destination: URL(string: "https://qyoo.app/contact")!) {
                Label("お問い合わせ", systemImage: "envelope")
            }
        } header: {
            Text("アプリについて")
        }
    }
}

struct PurchaseView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "star.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.yellow)
                
                Text("QYoo! プレミアム")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                VStack(alignment: .leading, spacing: 15) {
                    FeatureRow(icon: "infinity", text: "無制限のスケジュール作成")
                    FeatureRow(icon: "chart.line.uptrend.xyaxis", text: "詳細な統計分析")
                    FeatureRow(icon: "bell.badge", text: "カスタム通知設定")
                    FeatureRow(icon: "icloud", text: "クラウド同期")
                    FeatureRow(icon: "sparkles", text: "AIによる高度な提案")
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(15)
                
                VStack(spacing: 10) {
                    Text("月額 ¥600")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text("いつでもキャンセル可能")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Button(action: {
                    dataController.userSettings.isPremium = true
                    dataController.saveSettings()
                    dismiss()
                }) {
                    Text("購入する")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                
                Button("復元する") {
                    // 購入の復元処理
                }
                .font(.caption)
                
                Spacer()
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.green)
                .frame(width: 30)
            Text(text)
            Spacer()
        }
    }
}