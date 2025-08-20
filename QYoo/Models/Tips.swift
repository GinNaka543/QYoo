import Foundation

struct Tip: Identifiable {
    let id = UUID()
    let title: String
    let content: String
    let category: TipCategory
    let relatedRestTypes: [RestType]
}

enum TipCategory: String, CaseIterable {
    case basic = "基本知識"
    case fatigue = "疲労について"
    case restMethod = "休養方法"
    case lifestyle = "生活習慣"
    case work = "仕事との向き合い方"
}

class TipsRepository {
    static let shared = TipsRepository()
    
    let tips: [Tip] = [
        Tip(
            title: "疲労と疲労感の違い",
            content: "疲労は「活動能力が低下した状態」、疲労感は「不快感」です。甘いものやカフェインで疲労感をマスキングしても、疲労そのものは解消されません。",
            category: .fatigue,
            relatedRestTypes: [.rest, .nutrition]
        ),
        Tip(
            title: "攻めの休養とは",
            content: "従来のただ休むだけでは疲れが取れない現代。主体的に、積極的に休養を取りに行くことが「攻めの休養」です。",
            category: .basic,
            relatedRestTypes: RestType.allCases
        ),
        Tip(
            title: "7つの休養タイプ",
            content: "休養は「休息」だけではありません。運動、栄養、親交、娯楽、造形・想像、転換の7つをバランス良く取り入れましょう。",
            category: .basic,
            relatedRestTypes: RestType.allCases
        ),
        Tip(
            title: "勤務間インターバル",
            content: "EUでは11時間以上の勤務間インターバルが推奨されています。夜の仕事終了から翌朝まで、しっかりとオフ時間を確保しましょう。",
            category: .work,
            relatedRestTypes: [.rest]
        ),
        Tip(
            title: "複合的な休養",
            content: "オリジナルスープ作りで「栄養」「造形・想像」「娯楽」を同時に取れます。友人と公園でピクニックすれば、さらに多くの休養タイプを組み合わせられます。",
            category: .restMethod,
            relatedRestTypes: [.nutrition, .creative, .entertainment, .socializing]
        ),
        Tip(
            title: "瞑想は難しくない",
            content: "瞑想は難しく考える必要はありません。楽しい記憶を思い出したり、行きたい場所をイメージするだけでも効果的です。",
            category: .restMethod,
            relatedRestTypes: [.rest, .creative]
        ),
        Tip(
            title: "環境を変える休養",
            content: "部屋の片付けや模様替えも、環境を変える立派な休養です。気分転換になり、新しい活力を生み出します。",
            category: .restMethod,
            relatedRestTypes: [.change]
        ),
        Tip(
            title: "腹八分目の効果",
            content: "胃腸を休ませる食事は、体を休ませ、長寿にもつながります。満腹まで食べずに腹八分目を心がけましょう。",
            category: .lifestyle,
            relatedRestTypes: [.nutrition]
        ),
        Tip(
            title: "お疲れ様文化への疑問",
            content: "「お疲れ様」が当たり前の日本。でも本来は、疲労のない状態で仕事に臨むことが最善です。疲れていることが普通ではないのです。",
            category: .work,
            relatedRestTypes: [.rest]
        ),
        Tip(
            title: "フィットネス疲労理論",
            content: "パフォーマンス = 体力 - 疲労。疲労があると体力を発揮できません。疲労を取り除くことで、本来の力を発揮できます。",
            category: .fatigue,
            relatedRestTypes: [.rest, .exercise]
        ),
        Tip(
            title: "年齢と休養の関係",
            content: "肉体のピークは10代後半〜20代。年齢を重ねたら、昔と同じ休養方法では不十分です。より積極的な休養を心がけましょう。",
            category: .basic,
            relatedRestTypes: RestType.allCases
        ),
        Tip(
            title: "サイコロジカルデタッチメント",
            content: "ストレスからの切り離し（サイコロジカルデタッチメント）が心の休養には重要。オフ時間は仕事から完全に離れましょう。",
            category: .work,
            relatedRestTypes: [.entertainment, .creative, .change]
        ),
        Tip(
            title: "デジタルデタッチメントの重要性",
            content: "退勤後もメールやSlackをチェックしていませんか？仕事の連絡を見るだけで脳は仕事モードに切り替わり、真の休養が取れません。",
            category: .work,
            relatedRestTypes: [.rest, .change]
        ),
        Tip(
            title: "通知オフの勧め",
            content: "スマホの仕事関連の通知を夜間はオフに。「見なければ」という強迫観念から解放され、質の高い休養時間を確保できます。",
            category: .work,
            relatedRestTypes: [.rest]
        ),
        Tip(
            title: "メールチェックの時間を決める",
            content: "メールは朝・昼・夕方の3回など、時間を決めてチェック。常時確認は集中力を奪い、疲労を蓄積させます。",
            category: .work,
            relatedRestTypes: [.rest, .change]
        ),
        Tip(
            title: "休日のデジタル断食",
            content: "週に1日、仕事のデバイスから完全に離れる日を作りましょう。心身のリセットに効果的です。",
            category: .lifestyle,
            relatedRestTypes: [.rest, .change, .creative]
        )
    ]
    
    func getTip(for restType: RestType? = nil) -> Tip {
        if let restType = restType {
            let filteredTips = tips.filter { $0.relatedRestTypes.contains(restType) }
            return filteredTips.randomElement() ?? tips.randomElement()!
        }
        return tips.randomElement()!
    }
    
    func getDailyTip() -> Tip {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let index = dayOfYear % tips.count
        return tips[index]
    }
}