import SwiftUI

struct RestSuggestionsView: View {
    let date: Date
    @EnvironmentObject var dataController: DataController
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let schedule = dataController.getSchedule(for: date) {
                        AnalysisCard(schedule: schedule)
                        SuggestionsCard(schedule: schedule)
                    } else {
                        NoScheduleCard()
                    }
                    
                    ComplexRestExamplesCard()
                }
                .padding()
            }
            .navigationTitle("休養改善提案")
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

struct AnalysisCard: View {
    let schedule: DailySchedule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("現状分析", systemImage: "chart.bar.doc.horizontal")
                .font(.headline)
            
            let balance = schedule.restTypeBalance
            let missingTypes = RestType.allCases.filter { balance[$0] == nil || balance[$0]! < 1800 }
            
            if !missingTypes.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("不足している休養タイプ")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    
                    ForEach(missingTypes) { restType in
                        HStack {
                            Image(systemName: restType.icon)
                                .foregroundColor(restType.color)
                            Text(restType.rawValue)
                            Spacer()
                            Text("30分未満")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
            }
            
            if schedule.fatigueLevel > 6 {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("疲労感が高い状態です。積極的な休養を心がけましょう。")
                        .font(.caption)
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(15)
    }
}

struct SuggestionsCard: View {
    let schedule: DailySchedule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("改善提案", systemImage: "lightbulb.fill")
                .font(.headline)
            
            let suggestions = generateSuggestions(for: schedule)
            
            ForEach(suggestions, id: \.title) { suggestion in
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: suggestion.icon)
                            .foregroundColor(suggestion.color)
                        Text(suggestion.title)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    Text(suggestion.description)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    if !suggestion.actions.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("具体的な行動:")
                                .font(.caption2)
                                .fontWeight(.semibold)
                            ForEach(suggestion.actions, id: \.self) { action in
                                HStack {
                                    Text("・")
                                    Text(action)
                                        .font(.caption)
                                }
                            }
                        }
                        .padding(.top, 4)
                    }
                }
                .padding()
                .background(suggestion.color.opacity(0.1))
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(15)
    }
    
    func generateSuggestions(for schedule: DailySchedule) -> [RestSuggestion] {
        var suggestions: [RestSuggestion] = []
        let balance = schedule.restTypeBalance
        
        if balance[.exercise] == nil || balance[.exercise]! < 1800 {
            suggestions.append(RestSuggestion(
                title: "運動不足の解消",
                description: "軽い運動を取り入れることで、疲労回復と活力向上が期待できます。",
                actions: [
                    "昼休みに15分の散歩",
                    "階段を使う",
                    "朝のストレッチ5分"
                ],
                icon: "figure.walk",
                color: .green
            ))
        }
        
        if balance[.creative] == nil || balance[.creative]! < 1800 {
            suggestions.append(RestSuggestion(
                title: "創造的活動の追加",
                description: "創造的な活動は心理的な休養として効果的です。",
                actions: [
                    "夕食後に料理を楽しむ",
                    "寝る前に日記を書く",
                    "週末に絵を描く時間を作る"
                ],
                icon: "paintbrush",
                color: .pink
            ))
        }
        
        if let interval = schedule.intervalBetweenWork, interval < 11 * 3600 {
            suggestions.append(RestSuggestion(
                title: "勤務間インターバルの確保",
                description: "11時間以上のインターバルを確保しましょう。",
                actions: [
                    "仕事のメールは翌朝に",
                    "夜間のデジタルデトックス",
                    "就寝時間を30分早める"
                ],
                icon: "moon.stars",
                color: .indigo
            ))
        }
        
        if schedule.fatigueLevel > 6 {
            suggestions.append(RestSuggestion(
                title: "疲労感のマスキング防止",
                description: "根本的な休養を優先しましょう。",
                actions: [
                    "カフェインを控える",
                    "甘いものの代わりに果物を",
                    "20分の昼寝を取り入れる"
                ],
                icon: "battery.25",
                color: .orange
            ))
        }
        
        return suggestions
    }
}

struct RestSuggestion {
    let title: String
    let description: String
    let actions: [String]
    let icon: String
    let color: Color
}

struct ComplexRestExamplesCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label("複合的な休養の例", systemImage: "sparkles")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                ComplexRestExample(
                    title: "オリジナルスープ作り",
                    restTypes: [.nutrition, .creative, .entertainment],
                    description: "料理を楽しみながら、栄養補給と創造性を同時に満たす"
                )
                
                ComplexRestExample(
                    title: "友人と公園でピクニック",
                    restTypes: [.socializing, .exercise, .change, .rest],
                    description: "親交を深めながら、環境を変えて軽い運動とリラックス"
                )
                
                ComplexRestExample(
                    title: "ペットと散歩",
                    restTypes: [.exercise, .socializing, .change],
                    description: "ペットとの触れ合いで心を癒しながら運動"
                )
            }
        }
        .padding()
        .background(Color.purple.opacity(0.05))
        .cornerRadius(15)
    }
}

struct ComplexRestExample: View {
    let title: String
    let restTypes: [RestType]
    let description: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                ForEach(restTypes, id: \.self) { restType in
                    Label(restType.rawValue, systemImage: restType.icon)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(restType.color.opacity(0.2))
                        .foregroundColor(restType.color)
                        .cornerRadius(5)
                }
            }
            
            Text(description)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
    }
}

struct NoScheduleCard: View {
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 50))
                .foregroundColor(.gray)
            
            Text("スケジュールが登録されていません")
                .font(.headline)
            
            Text("まずはスケジュールを作成してから、休養改善提案をご利用ください。")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(15)
    }
}