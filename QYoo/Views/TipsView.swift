import SwiftUI

struct TipsView: View {
    @State private var selectedCategory: TipCategory? = nil
    @State private var dailyTip = TipsRepository.shared.getDailyTip()
    @State private var showingDetachmentCheck = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    DailyTipCard(tip: dailyTip)
                    
                    DigitalDetachmentCheckCard(showingDetachmentCheck: $showingDetachmentCheck)
                    
                    CategoryFilterView(selectedCategory: $selectedCategory)
                    
                    TipsListView(selectedCategory: selectedCategory)
                }
                .padding(.vertical)
            }
            .navigationTitle("豆知識")
            .sheet(isPresented: $showingDetachmentCheck) {
                DigitalDetachmentCheckView()
            }
        }
    }
}

struct DigitalDetachmentCheckCard: View {
    @Binding var showingDetachmentCheck: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: "iphone.slash")
                    .font(.title2)
                    .foregroundColor(.red)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("デジタルデタッチメント診断")
                        .font(.headline)
                    Text("仕事してない時も、メールやSlack確認してない？")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
            
            Text("オフ時間に仕事の連絡をチェックする習慣は、休養の質を大きく低下させます。あなたの習慣をチェックしてみましょう。")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Button(action: { showingDetachmentCheck = true }) {
                HStack {
                    Text("診断を開始する")
                        .fontWeight(.semibold)
                    Image(systemName: "arrow.right.circle.fill")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.red.opacity(0.8), Color.orange.opacity(0.8)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.red.opacity(0.05), Color.orange.opacity(0.03)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(15)
        .padding(.horizontal)
    }
}

struct DigitalDetachmentCheckView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentQuestion = 0
    @State private var answers: [Bool] = []
    @State private var showingResult = false
    
    let questions = [
        "退勤後も仕事のメールをチェックしていますか？",
        "休日にSlackやTeamsなどの仕事用チャットを開きますか？",
        "寝る前にスマホで仕事関連の通知を確認しますか？",
        "休暇中も「何か起きていないか」と仕事のことが気になりますか？",
        "食事中にも仕事の連絡をチェックすることがありますか？",
        "朝起きてすぐに仕事のメールを確認しますか？",
        "仕事の通知音が鳴ると、すぐに確認せずにはいられませんか？",
        "オフの日でも「返信しなければ」というプレッシャーを感じますか？"
    ]
    
    var body: some View {
        NavigationView {
            VStack {
                if !showingResult {
                    VStack(spacing: 30) {
                        // プログレスバー
                        ProgressView(value: Double(currentQuestion + 1), total: Double(questions.count))
                            .tint(.orange)
                            .padding(.horizontal)
                        
                        Text("質問 \(currentQuestion + 1) / \(questions.count)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        Text(questions[currentQuestion])
                            .font(.title2)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Spacer()
                        
                        VStack(spacing: 15) {
                            Button(action: { answerQuestion(true) }) {
                                Text("はい")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.orange)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                            
                            Button(action: { answerQuestion(false) }) {
                                Text("いいえ")
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.green)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                        
                        Spacer()
                    }
                } else {
                    DetachmentResultView(yesCount: answers.filter { $0 }.count, totalCount: questions.count)
                }
            }
            .navigationTitle("デジタルデタッチメント診断")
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
    
    func answerQuestion(_ answer: Bool) {
        answers.append(answer)
        
        if currentQuestion < questions.count - 1 {
            withAnimation {
                currentQuestion += 1
            }
        } else {
            withAnimation {
                showingResult = true
            }
        }
    }
}

struct DetachmentResultView: View {
    let yesCount: Int
    let totalCount: Int
    
    var resultLevel: (title: String, message: String, color: Color, icon: String) {
        let percentage = Double(yesCount) / Double(totalCount)
        
        if percentage >= 0.7 {
            return (
                "要注意！",
                "デジタルデタッチメントが全くできていません。仕事とプライベートの境界線を明確にする必要があります。",
                .red,
                "exclamationmark.triangle.fill"
            )
        } else if percentage >= 0.4 {
            return (
                "改善が必要",
                "オフ時間にも仕事が侵入しています。通知設定の見直しや、メールチェックの時間を決めることから始めましょう。",
                .orange,
                "exclamationmark.circle.fill"
            )
        } else {
            return (
                "良好",
                "デジタルデタッチメントができています。この習慣を維持して、質の高い休養を続けましょう。",
                .green,
                "checkmark.circle.fill"
            )
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 25) {
                Image(systemName: resultLevel.icon)
                    .font(.system(size: 80))
                    .foregroundColor(resultLevel.color)
                
                Text(resultLevel.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("\(yesCount) / \(totalCount) 項目に「はい」と回答")
                    .font(.headline)
                    .foregroundColor(.gray)
                
                Text(resultLevel.message)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 20) {
                    Text("改善のための具体的なアクション")
                        .font(.headline)
                    
                    ForEach(getSuggestions(), id: \.self) { suggestion in
                        HStack(alignment: .top) {
                            Image(systemName: "checkmark.circle")
                                .foregroundColor(.green)
                                .font(.caption)
                                .padding(.top, 2)
                            
                            Text(suggestion)
                                .font(.subheadline)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 15) {
                    Text("なぜデジタルデタッチメントが重要？")
                        .font(.headline)
                    
                    Text("仕事の連絡を見るだけで、脳は「仕事モード」に切り替わります。これにより：")
                        .font(.subheadline)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        BulletPoint(text: "ストレスホルモンが分泌され続ける")
                        BulletPoint(text: "副交感神経が活性化せず、真の休養が取れない")
                        BulletPoint(text: "睡眠の質が低下する")
                        BulletPoint(text: "慢性的な疲労が蓄積する")
                    }
                }
                .padding()
                .background(Color.blue.opacity(0.05))
                .cornerRadius(10)
            }
            .padding()
        }
    }
    
    func getSuggestions() -> [String] {
        var suggestions: [String] = []
        
        if yesCount >= 6 {
            suggestions = [
                "スマホの仕事アプリの通知を完全にオフにする",
                "勤務時間外は仕事用デバイスを別の部屋に置く",
                "メールチェックは1日3回（朝・昼・夕）に限定する",
                "休日は仕事用アプリをログアウトする",
                "「緊急連絡は電話で」というルールを周囲と共有する"
            ]
        } else if yesCount >= 3 {
            suggestions = [
                "22時以降は仕事の通知をオフにする",
                "休日の午前中は仕事デバイスを触らない",
                "食事中はスマホを見ない習慣をつける",
                "寝室にはスマホを持ち込まない",
                "週に1日「デジタル断食日」を設ける"
            ]
        } else {
            suggestions = [
                "現在の良い習慣を維持する",
                "周囲にもデジタルデタッチメントの重要性を伝える",
                "オフ時間の充実した過ごし方を継続する",
                "定期的に自分の習慣を見直す"
            ]
        }
        
        return suggestions
    }
}

struct BulletPoint: View {
    let text: String
    
    var body: some View {
        HStack(alignment: .top) {
            Text("•")
                .fontWeight(.bold)
            Text(text)
                .font(.subheadline)
        }
    }
}

struct DailyTipCard: View {
    let tip: Tip
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                Text("今日の豆知識")
                    .font(.headline)
                Spacer()
            }
            
            Text(tip.title)
                .font(.title3)
                .fontWeight(.semibold)
            
            Text(tip.content)
                .font(.body)
                .lineLimit(isExpanded ? nil : 3)
                .animation(.easeInOut, value: isExpanded)
            
            if !tip.relatedRestTypes.isEmpty {
                HStack {
                    Text("関連する休養:")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    ForEach(tip.relatedRestTypes.prefix(3), id: \.self) { restType in
                        Label(restType.rawValue, systemImage: restType.icon)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(restType.color.opacity(0.2))
                            .foregroundColor(restType.color)
                            .cornerRadius(5)
                    }
                }
            }
            
            Button(action: { isExpanded.toggle() }) {
                Text(isExpanded ? "閉じる" : "続きを読む")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.yellow.opacity(0.1), Color.orange.opacity(0.05)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(15)
        .padding(.horizontal)
    }
}

struct CategoryFilterView: View {
    @Binding var selectedCategory: TipCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                CategoryChip(
                    title: "すべて",
                    isSelected: selectedCategory == nil,
                    action: { selectedCategory = nil }
                )
                
                ForEach(TipCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        title: category.rawValue,
                        isSelected: selectedCategory == category,
                        action: { selectedCategory = category }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.green : Color.gray.opacity(0.2))
                .foregroundColor(isSelected ? .white : .primary)
                .cornerRadius(15)
        }
    }
}

struct TipsListView: View {
    let selectedCategory: TipCategory?
    
    var filteredTips: [Tip] {
        if let category = selectedCategory {
            return TipsRepository.shared.tips.filter { $0.category == category }
        }
        return TipsRepository.shared.tips
    }
    
    var body: some View {
        VStack(spacing: 15) {
            ForEach(filteredTips) { tip in
                TipCard(tip: tip)
            }
        }
        .padding(.horizontal)
    }
}

struct TipCard: View {
    let tip: Tip
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                getCategoryIcon(for: tip.category)
                    .foregroundColor(getCategoryColor(for: tip.category))
                
                VStack(alignment: .leading) {
                    Text(tip.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text(tip.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Spacer()
                
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .foregroundColor(.gray)
                    .font(.caption)
            }
            
            if isExpanded {
                Text(tip.content)
                    .font(.body)
                    .padding(.top, 5)
                
                if !tip.relatedRestTypes.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(tip.relatedRestTypes, id: \.self) { restType in
                                Label(restType.rawValue, systemImage: restType.icon)
                                    .font(.caption2)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(restType.color.opacity(0.2))
                                    .foregroundColor(restType.color)
                                    .cornerRadius(5)
                            }
                        }
                    }
                    .padding(.top, 5)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(10)
        .onTapGesture {
            withAnimation(.easeInOut) {
                isExpanded.toggle()
            }
        }
    }
    
    func getCategoryIcon(for category: TipCategory) -> Image {
        switch category {
        case .basic:
            return Image(systemName: "book.fill")
        case .fatigue:
            return Image(systemName: "battery.25")
        case .restMethod:
            return Image(systemName: "leaf.fill")
        case .lifestyle:
            return Image(systemName: "house.fill")
        case .work:
            return Image(systemName: "briefcase.fill")
        }
    }
    
    func getCategoryColor(for category: TipCategory) -> Color {
        switch category {
        case .basic:
            return .blue
        case .fatigue:
            return .orange
        case .restMethod:
            return .green
        case .lifestyle:
            return .purple
        case .work:
            return .red
        }
    }
}