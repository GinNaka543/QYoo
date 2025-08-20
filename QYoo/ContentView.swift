import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ScheduleView()
                .tabItem {
                    Label("スケジュール", systemImage: "calendar")
                }
                .tag(0)
            
            ReportView()
                .tabItem {
                    Label("レポート", systemImage: "chart.bar")
                }
                .tag(1)
            
            TipsView()
                .tabItem {
                    Label("豆知識", systemImage: "lightbulb")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gear")
                }
                .tag(3)
            
            TestView()
                .tabItem {
                    Label("Test", systemImage: "questionmark.circle")
                }
                .tag(4)
        }
        .accentColor(.green)
    }
}