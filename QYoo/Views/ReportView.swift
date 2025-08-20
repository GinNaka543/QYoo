import SwiftUI
import Charts

struct ReportView: View {
    @EnvironmentObject var dataController: DataController
    @State private var selectedPeriod: ReportPeriod = .week
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Picker("期間", selection: $selectedPeriod) {
                        ForEach(ReportPeriod.allCases, id: \.self) { period in
                            Text(period.rawValue).tag(period)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    FatigueTrendCard(period: selectedPeriod)
                    RestTypeDistributionCard(period: selectedPeriod)
                    WorkIntervalTrendCard(period: selectedPeriod)
                    WeeklyHighlightCard()
                }
                .padding(.vertical)
            }
            .navigationTitle("レポート")
        }
    }
}

enum ReportPeriod: String, CaseIterable {
    case week = "週間"
    case month = "月間"
    case year = "年間"
}

struct FatigueTrendCard: View {
    let period: ReportPeriod
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("疲労感の推移", systemImage: "waveform.path.ecg")
                .font(.headline)
            
            if dataController.schedules.isEmpty {
                Text("データがありません")
                    .foregroundColor(.gray)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            } else {
                Chart {
                    ForEach(getRecentSchedules(), id: \.date) { schedule in
                        LineMark(
                            x: .value("日付", schedule.date),
                            y: .value("疲労感", schedule.fatigueLevel)
                        )
                        .foregroundStyle(.orange)
                        
                        PointMark(
                            x: .value("日付", schedule.date),
                            y: .value("疲労感", schedule.fatigueLevel)
                        )
                        .foregroundStyle(.orange)
                    }
                }
                .frame(height: 200)
                .chartYScale(domain: 1...10)
            }
            
            HStack {
                Image(systemName: "info.circle")
                    .foregroundColor(.blue)
                Text("疲労感を低く保つことが理想的です")
                    .font(.caption)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    func getRecentSchedules() -> [DailySchedule] {
        let calendar = Calendar.current
        let endDate = Date()
        let startDate: Date
        
        switch period {
        case .week:
            startDate = calendar.date(byAdding: .day, value: -7, to: endDate) ?? endDate
        case .month:
            startDate = calendar.date(byAdding: .month, value: -1, to: endDate) ?? endDate
        case .year:
            startDate = calendar.date(byAdding: .year, value: -1, to: endDate) ?? endDate
        }
        
        return dataController.schedules
            .filter { $0.date >= startDate && $0.date <= endDate }
            .sorted { $0.date < $1.date }
    }
}

struct RestTypeDistributionCard: View {
    let period: ReportPeriod
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("休養タイプ分布", systemImage: "chart.pie")
                .font(.headline)
            
            let distribution = calculateDistribution()
            
            if distribution.isEmpty {
                Text("データがありません")
                    .foregroundColor(.gray)
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 10) {
                    ForEach(RestType.allCases) { restType in
                        HStack {
                            Image(systemName: restType.icon)
                                .foregroundColor(restType.color)
                                .frame(width: 20)
                            
                            Text(restType.rawValue)
                                .font(.caption)
                            
                            Spacer()
                            
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(height: 20)
                                    
                                    if let hours = distribution[restType] {
                                        Rectangle()
                                            .fill(restType.color)
                                            .frame(width: geometry.size.width * min(hours / 20, 1), height: 20)
                                    }
                                }
                            }
                            .frame(height: 20)
                            
                            Text("\(Int(distribution[restType] ?? 0))h")
                                .font(.caption)
                                .frame(width: 30)
                        }
                    }
                }
                .padding()
            }
            
            Text("バランスよく取り入れることが重要です")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    func calculateDistribution() -> [RestType: Double] {
        var distribution: [RestType: TimeInterval] = [:]
        
        for schedule in dataController.schedules {
            for (restType, duration) in schedule.restTypeBalance {
                distribution[restType, default: 0] += duration
            }
        }
        
        return distribution.mapValues { $0 / 3600 }
    }
}

struct WorkIntervalTrendCard: View {
    let period: ReportPeriod
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("勤務間インターバル", systemImage: "moon.stars")
                .font(.headline)
            
            let intervals = getIntervals()
            
            if intervals.isEmpty {
                Text("データがありません")
                    .foregroundColor(.gray)
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("平均")
                            .font(.caption)
                        Text("\(averageInterval)時間")
                            .font(.title2)
                            .fontWeight(.bold)
                    }
                    
                    HStack {
                        Text("11時間以上達成率")
                            .font(.caption)
                        Text("\(achievementRate)%")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(achievementRate >= 80 ? .green : .orange)
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    func getIntervals() -> [TimeInterval] {
        dataController.schedules.compactMap { $0.intervalBetweenWork }
    }
    
    var averageInterval: Int {
        let intervals = getIntervals()
        guard !intervals.isEmpty else { return 0 }
        let average = intervals.reduce(0, +) / Double(intervals.count)
        return Int(average / 3600)
    }
    
    var achievementRate: Int {
        let intervals = getIntervals()
        guard !intervals.isEmpty else { return 0 }
        let achieved = intervals.filter { $0 >= 11 * 3600 }.count
        return Int(Double(achieved) / Double(intervals.count) * 100)
    }
}

struct WeeklyHighlightCard: View {
    @EnvironmentObject var dataController: DataController
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("今週のハイライト", systemImage: "star.fill")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 10) {
                HighlightItem(
                    icon: "checkmark.circle.fill",
                    color: .green,
                    title: "最も実践した休養",
                    value: mostPracticedRestType
                )
                
                HighlightItem(
                    icon: "battery.100",
                    color: .blue,
                    title: "平均疲労感",
                    value: "\(averageFatigue)/10"
                )
                
                HighlightItem(
                    icon: "calendar.badge.plus",
                    color: .purple,
                    title: "記録日数",
                    value: "\(recordedDays)日"
                )
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    var mostPracticedRestType: String {
        var totals: [RestType: TimeInterval] = [:]
        
        for schedule in dataController.schedules {
            for (restType, duration) in schedule.restTypeBalance {
                totals[restType, default: 0] += duration
            }
        }
        
        return totals.max { $0.value < $1.value }?.key.rawValue ?? "なし"
    }
    
    var averageFatigue: Int {
        let schedules = dataController.schedules
        guard !schedules.isEmpty else { return 0 }
        let total = schedules.reduce(0) { $0 + $1.fatigueLevel }
        return total / schedules.count
    }
    
    var recordedDays: Int {
        dataController.schedules.count
    }
}

struct HighlightItem: View {
    let icon: String
    let color: Color
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
    }
}