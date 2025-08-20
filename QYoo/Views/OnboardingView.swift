import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @EnvironmentObject var dataController: DataController
    @State private var currentPage = 0
    
    var body: some View {
        VStack {
            TabView(selection: $currentPage) {
                OnboardingPage1()
                    .tag(0)
                OnboardingPage2()
                    .tag(1)
                OnboardingPage3()
                    .tag(2)
                OnboardingPage4()
                    .tag(3)
                OnboardingPage5()
                    .tag(4)
            }
            .tabViewStyle(PageTabViewStyle())
            .indexViewStyle(PageIndexViewStyle(backgroundDisplayMode: .always))
            
            HStack {
                if currentPage > 0 {
                    Button("戻る") {
                        withAnimation {
                            currentPage -= 1
                        }
                    }
                    .padding()
                }
                
                Spacer()
                
                if currentPage < 4 {
                    Button("次へ") {
                        withAnimation {
                            currentPage += 1
                        }
                    }
                    .padding()
                } else {
                    Button("始める") {
                        dataController.userSettings.hasCompletedOnboarding = true
                        dataController.userSettings.trialStartDate = Date()
                        dataController.saveSettings()
                        hasCompletedOnboarding = true
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding()
                }
            }
        }
    }
}

struct OnboardingPage1: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)
            
            Text("QYoo!へようこそ")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("休養学に基づいた\n新しい休養習慣を始めましょう")
                .font(.title2)
                .multilineTextAlignment(.center)
                .padding()
            
            VStack(alignment: .leading, spacing: 15) {
                Label("疲労を科学的に理解", systemImage: "brain")
                Label("7つの休養タイプを活用", systemImage: "leaf")
                Label("攻めの休養で活力向上", systemImage: "bolt.fill")
            }
            .font(.title3)
            .padding()
        }
        .padding()
    }
}

struct OnboardingPage2: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("疲労と疲労感の違い")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading) {
                    Text("疲労とは")
                        .font(.headline)
                        .foregroundColor(.blue)
                    Text("「活動能力が低下した状態」")
                        .font(.body)
                    Text("実際のパフォーマンス低下")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(10)
                
                VStack(alignment: .leading) {
                    Text("疲労感とは")
                        .font(.headline)
                        .foregroundColor(.purple)
                    Text("「疲労に伴う不快感」")
                        .font(.body)
                    Text("主観的な感覚")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding()
                .background(Color.purple.opacity(0.1))
                .cornerRadius(10)
                
                HStack {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundColor(.red)
                    Text("甘いものやカフェインは疲労感をマスキングするだけ！")
                        .font(.caption)
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
            }
            .padding()
        }
        .padding()
    }
}

struct OnboardingPage3: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.run")
                .font(.system(size: 60))
                .foregroundColor(.green)
            
            Text("攻めの休養")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("従来の「ただ休む」では\n疲れが取れない現代")
                .font(.title3)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 15) {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                    Text("受動的な休養")
                    Spacer()
                    Text("寝るだけ、何もしない")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("攻めの休養")
                    Spacer()
                    Text("主体的・積極的に休養を取る")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            Text("「活力」を蓄えるための\n積極的な休養が必要です")
                .font(.title3)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
    }
}

struct OnboardingPage4: View {
    let restTypes = RestType.allCases
    
    var body: some View {
        VStack(spacing: 15) {
            Text("7つの休養タイプ")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("休養は「休息」だけではありません")
                .font(.title3)
            
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(RestCategory.allCases, id: \.self) { category in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(category.rawValue)
                                .font(.headline)
                                .foregroundColor(category.color)
                            
                            ForEach(restTypes.filter { $0.category == category }) { restType in
                                HStack {
                                    Image(systemName: restType.icon)
                                        .foregroundColor(restType.color)
                                        .frame(width: 30)
                                    
                                    VStack(alignment: .leading) {
                                        Text(restType.rawValue)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                        Text(restType.examples.prefix(2).joined(separator: "、"))
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding()
                        .background(category.color.opacity(0.05))
                        .cornerRadius(10)
                    }
                }
            }
        }
        .padding()
    }
}

struct OnboardingPage5: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("オフファースト")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Image(systemName: "moon.stars.fill")
                        .foregroundColor(.indigo)
                    VStack(alignment: .leading) {
                        Text("勤務間インターバル")
                            .font(.headline)
                        Text("EU推奨: 11時間以上")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                HStack {
                    Image(systemName: "iphone.slash")
                        .foregroundColor(.red)
                    VStack(alignment: .leading) {
                        Text("デジタルデタッチメント")
                            .font(.headline)
                        Text("仕事メールは翌朝にまとめて")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                HStack {
                    Image(systemName: "battery.100")
                        .foregroundColor(.green)
                    VStack(alignment: .leading) {
                        Text("疲労のない状態で活動")
                            .font(.headline)
                        Text("パフォーマンス = 体力 - 疲労")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(10)
            
            Text("40日間無料でお試しいただけます")
                .font(.title3)
                .fontWeight(.semibold)
                .padding()
                .background(Color.green.opacity(0.2))
                .cornerRadius(10)
        }
        .padding()
    }
}