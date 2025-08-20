import SwiftUI

struct CircularScheduleView: View {
    let schedule: DailySchedule?
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let radius = size / 2 - 30
            
            ZStack {
                // 背景の円盤
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [Color.gray.opacity(0.02), Color.gray.opacity(0.08)]),
                            center: .center,
                            startRadius: radius * 0.3,
                            endRadius: radius
                        )
                    )
                    .frame(width: size - 20, height: size - 20)
                
                // 時間帯の区切り線（6時間ごと）
                ForEach([0, 6, 12, 18], id: \.self) { hour in
                    let angle = Angle(degrees: Double(hour) * 15 - 90)
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 1, height: radius)
                        .offset(y: -radius / 2)
                        .rotationEffect(angle)
                }
                
                // 24時間の文字盤（12時を上に）
                ForEach(0..<24) { hour in
                    // 12時を上（-90度）にするための調整
                    let displayHour = (hour + 12) % 24
                    let angle = Angle(degrees: Double(hour) * 15 - 90)
                    let isMainHour = displayHour % 3 == 0
                    
                    VStack(spacing: 0) {
                        if isMainHour {
                            Text("\(displayHour)")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.primary)
                        }
                        
                        Rectangle()
                            .fill(Color.gray.opacity(isMainHour ? 0.6 : 0.3))
                            .frame(width: isMainHour ? 2 : 1, height: isMainHour ? 12 : 8)
                    }
                    .offset(y: -radius + 25)
                    .rotationEffect(angle)
                }
                
                // 内側の円（装飾）
                Circle()
                    .stroke(Color.gray.opacity(0.1), lineWidth: 1)
                    .frame(width: radius * 1.4, height: radius * 1.4)
                
                // 時間帯のラベル背景
                ForEach(timeZones, id: \.label) { zone in
                    TimeZoneLabel(zone: zone, radius: radius * 0.65)  // より内側に
                }
                
                if let schedule = schedule, !schedule.items.isEmpty {
                    // スケジュールアイテムの描画（マスク内で描画）
                    ZStack {
                        ForEach(schedule.items.sorted { $0.startTime < $1.startTime }) { item in
                            ScheduleArc(
                                item: item,
                                radius: radius - 60,  // より内側に配置
                                currentTime: currentTime
                            )
                        }
                    }
                    .mask(
                        Circle()
                            .frame(width: (radius - 30) * 2, height: (radius - 30) * 2)
                    )
                } else {
                    // スケジュールがない場合の表示
                    Circle()
                        .stroke(
                            style: StrokeStyle(
                                lineWidth: 25,
                                lineCap: .round,
                                dash: [5, 10]
                            )
                        )
                        .foregroundColor(Color.gray.opacity(0.2))
                        .frame(width: (radius - 60) * 2, height: (radius - 60) * 2)
                }
                
                // 現在時刻の針
                CurrentTimeHand(radius: radius - 25)
                    .rotationEffect(currentTimeAngle)
                
                // 中心の情報表示
                VStack(spacing: 6) {
                    Text(dateFormatter.string(from: schedule?.date ?? Date()))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text(timeFormatter.string(from: currentTime))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .monospacedDigit()
                    
                    if let schedule = schedule {
                        if let currentItem = getCurrentItem(from: schedule) {
                            // 現在進行中のスケジュール
                            VStack(spacing: 2) {
                                Text(currentItem.title)
                                    .font(.system(size: 12, weight: .semibold))
                                    .lineLimit(1)
                                
                                if !currentItem.restTypesEnum.isEmpty {
                                    HStack(spacing: 3) {
                                        ForEach(currentItem.restTypesEnum.prefix(3), id: \.self) { restType in
                                            Image(systemName: restType.icon)
                                                .font(.system(size: 10))
                                                .foregroundColor(restType.color)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.95))
                            .cornerRadius(8)
                            .shadow(radius: 2)
                        }
                        
                        // 次のスケジュール表示
                        if let nextItem = getNextItem(from: schedule) {
                            VStack(spacing: 2) {
                                Text("次の予定")
                                    .font(.system(size: 9))
                                    .foregroundColor(.gray)
                                
                                HStack(spacing: 4) {
                                    Text(timeOnlyFormatter.string(from: nextItem.startTime))
                                        .font(.system(size: 11, weight: .medium))
                                    Text(nextItem.title)
                                        .font(.system(size: 11))
                                        .lineLimit(1)
                                }
                            }
                            .padding(.top, 4)
                        }
                    }
                }
                
                // 勤務間インターバル表示
                if let schedule = schedule, let interval = schedule.intervalBetweenWork {
                    let hours = Int(interval) / 3600
                    let isGood = hours >= 11
                    
                    VStack(spacing: 2) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.indigo)
                        Text("\(hours)h")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(isGood ? .green : .orange)
                    }
                    .padding(6)
                    .background(Color.white.opacity(0.95))
                    .cornerRadius(6)
                    .shadow(radius: 1)
                    .offset(y: -radius + 60)
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())  // 円形にクリップして、はみ出しを防ぐ
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
    }
    
    private var timeZones: [(label: String, startHour: Int, endHour: Int, color: Color)] {
        [
            ("朝", 6, 9, Color.orange.opacity(0.05)),
            ("午前", 9, 12, Color.blue.opacity(0.05)),
            ("昼", 12, 13, Color.yellow.opacity(0.05)),
            ("午後", 13, 18, Color.green.opacity(0.05)),
            ("夜", 18, 21, Color.purple.opacity(0.05)),
            ("深夜", 21, 24, Color.indigo.opacity(0.05)),
            ("未明", 0, 6, Color.gray.opacity(0.05))
        ]
    }
    
    private var currentTimeAngle: Angle {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: currentTime)
        let hours = Double(components.hour ?? 0)
        let minutes = Double(components.minute ?? 0)
        // 12時を上（-90度）にするための調整
        let adjustedHours = (hours + 12).truncatingRemainder(dividingBy: 24)
        let totalMinutes = adjustedHours * 60 + minutes
        return Angle(degrees: (totalMinutes / 1440) * 360 - 90)
    }
    
    private func getCurrentItem(from schedule: DailySchedule) -> ScheduleItem? {
        schedule.items.first { item in
            item.startTime <= currentTime && currentTime < item.endTime
        }
    }
    
    private func getNextItem(from schedule: DailySchedule) -> ScheduleItem? {
        let sortedItems = schedule.items.sorted { $0.startTime < $1.startTime }
        return sortedItems.first { item in
            item.startTime > currentTime
        }
    }
    
    private var timeOnlyFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日(E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}

struct TimeZoneLabel: View {
    let zone: (label: String, startHour: Int, endHour: Int, color: Color)
    let radius: CGFloat
    
    var body: some View {
        let startAngle = Angle(degrees: Double(zone.startHour) * 15 - 90)
        let endAngle = Angle(degrees: Double(zone.endHour) * 15 - 90)
        
        Path { path in
            path.addArc(
                center: CGPoint.zero,
                radius: radius,
                startAngle: startAngle,
                endAngle: endAngle,
                clockwise: false
            )
        }
        .stroke(zone.color, lineWidth: radius * 0.4)
        .opacity(0.5)
    }
}

struct ScheduleArc: View {
    let item: ScheduleItem
    let radius: CGFloat
    let currentTime: Date
    
    private var startAngle: Angle {
        angleForTime(item.startTime)
    }
    
    private var endAngle: Angle {
        angleForTime(item.endTime)
    }
    
    private var isActive: Bool {
        item.startTime <= currentTime && currentTime < item.endTime
    }
    
    private var isPast: Bool {
        item.endTime < currentTime
    }
    
    private func angleForTime(_ date: Date) -> Angle {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let hours = Double(components.hour ?? 0)
        let minutes = Double(components.minute ?? 0)
        // 12時を上（-90度）にするための調整
        let adjustedHours = (hours + 12).truncatingRemainder(dividingBy: 24)
        let totalMinutes = adjustedHours * 60 + minutes
        return Angle(degrees: (totalMinutes / 1440) * 360 - 90)
    }
    
    var body: some View {
        ZStack {
            // アークの背景
            Path { path in
                path.addArc(
                    center: CGPoint.zero,
                    radius: radius,
                    startAngle: startAngle,
                    endAngle: endAngle,
                    clockwise: false
                )
            }
            .stroke(
                getColor().opacity(isPast ? 0.3 : (isActive ? 1.0 : 0.7)),
                style: StrokeStyle(
                    lineWidth: 25,  // 線幅を細く
                    lineCap: .butt  // 端を直角にして境界をクリアに
                )
            )
            
            // スケジュールの境界線（開始時刻のみ）
            Path { path in
                path.move(to: CGPoint(
                    x: cos(startAngle.radians) * (radius - 15),
                    y: sin(startAngle.radians) * (radius - 15)
                ))
                path.addLine(to: CGPoint(
                    x: cos(startAngle.radians) * (radius + 15),
                    y: sin(startAngle.radians) * (radius + 15)
                ))
            }
            .stroke(Color.white.opacity(0.6), lineWidth: 1.5)
            
            // アクティビティのアイコン表示（アークの長さが十分な場合のみ）
            let arcLength = abs(endAngle.degrees - startAngle.degrees)
            if arcLength > 20 {  // 20度以上のアークのみアイコンを表示
                let midAngle = Angle(degrees: (startAngle.degrees + endAngle.degrees) / 2)
                let iconRadius = radius
                let x = cos(midAngle.radians) * iconRadius
                let y = sin(midAngle.radians) * iconRadius
                
                // アイコンが表示範囲内にあるかチェック
                if abs(x) < radius && abs(y) < radius {
                    VStack(spacing: 1) {
                        Image(systemName: item.activityType.icon)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(isActive ? .white : .primary)
                        
                        if !item.restTypesEnum.isEmpty && arcLength > 30 {
                            HStack(spacing: 2) {
                                ForEach(item.restTypesEnum.prefix(2), id: \.self) { restType in
                                    Circle()
                                        .fill(isActive ? Color.white.opacity(0.9) : restType.color)
                                        .frame(width: 3, height: 3)
                                }
                            }
                        }
                    }
                    .padding(4)
                    .background(
                        Circle()
                            .fill(isActive ? getColor() : Color.white)
                            .shadow(radius: isActive ? 1 : 0.5)
                    )
                    .position(x: x, y: y)
                }
            }
            
        }
    }
    
    private var timeOnlyFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }
    
    private func getColor() -> Color {
        if !item.restTypesEnum.isEmpty {
            return item.restTypesEnum.first?.color ?? .gray
        }
        
        switch item.activityType {
        case .work: return .blue
        case .sleep: return .indigo
        case .meal: return .orange
        case .exercise: return .green
        case .rest: return .purple
        case .hobby: return .pink
        case .commute: return .cyan
        case .housework: return .brown
        case .socializing: return .teal
        default: return .gray
        }
    }
}

struct CurrentTimeHand: View {
    let radius: CGFloat
    
    var body: some View {
        ZStack {
            // 針の本体
            Rectangle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.red, Color.red.opacity(0.6)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 3, height: radius)
                .offset(y: -radius / 2)
            
            // 中心の円
            Circle()
                .fill(Color.red)
                .frame(width: 10, height: 10)
                .shadow(radius: 2)
        }
    }
}