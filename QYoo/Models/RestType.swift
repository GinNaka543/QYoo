import Foundation
import SwiftUI

enum RestCategory: String, CaseIterable {
    case physiological = "生理的休養"
    case psychological = "心理的休養"
    case social = "社会的休養"
    
    var color: Color {
        switch self {
        case .physiological: return .blue
        case .psychological: return .purple
        case .social: return .orange
        }
    }
}

enum RestType: String, CaseIterable, Identifiable {
    case rest = "休息"
    case exercise = "運動"
    case nutrition = "栄養"
    case socializing = "親交"
    case entertainment = "娯楽"
    case creative = "造形・想像"
    case change = "転換"
    
    var id: String { rawValue }
    
    var category: RestCategory {
        switch self {
        case .rest, .exercise, .nutrition:
            return .physiological
        case .socializing, .entertainment, .creative:
            return .psychological
        case .change:
            return .social
        }
    }
    
    var icon: String {
        switch self {
        case .rest: return "bed.double"
        case .exercise: return "figure.walk"
        case .nutrition: return "fork.knife"
        case .socializing: return "person.2"
        case .entertainment: return "tv"
        case .creative: return "paintbrush"
        case .change: return "arrow.triangle.2.circlepath"
        }
    }
    
    var color: Color {
        switch self {
        case .rest: return .indigo
        case .exercise: return .green
        case .nutrition: return .orange
        case .socializing: return .blue
        case .entertainment: return .purple
        case .creative: return .pink
        case .change: return .yellow
        }
    }
    
    var description: String {
        switch self {
        case .rest:
            return "睡眠、昼寝、瞑想など、身体と心を休める活動"
        case .exercise:
            return "軽い運動、ストレッチ、散歩など、身体を動かす活動"
        case .nutrition:
            return "バランスの良い食事、腹八分目、胃腸を休める食事"
        case .socializing:
            return "家族や友人との会話、ペットとの触れ合い"
        case .entertainment:
            return "映画鑑賞、音楽鑑賞、読書など楽しむ活動"
        case .creative:
            return "料理、絵画、手芸など創造的な活動"
        case .change:
            return "環境を変える、部屋の掃除、模様替えなど"
        }
    }
    
    var examples: [String] {
        switch self {
        case .rest:
            return ["7-8時間の睡眠", "20分の昼寝", "深呼吸", "瞑想"]
        case .exercise:
            return ["15分の散歩", "ストレッチ", "ヨガ", "軽い筋トレ"]
        case .nutrition:
            return ["野菜中心の食事", "腹八分目", "水分補給", "消化に良い食事"]
        case .socializing:
            return ["友人とのランチ", "家族との会話", "ペットと遊ぶ", "同僚とのコーヒーブレイク"]
        case .entertainment:
            return ["映画鑑賞", "音楽を聴く", "読書", "ゲーム"]
        case .creative:
            return ["料理", "絵を描く", "日記を書く", "DIY"]
        case .change:
            return ["部屋の掃除", "模様替え", "公園を散歩", "新しい場所を訪れる"]
        }
    }
}