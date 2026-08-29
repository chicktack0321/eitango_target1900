import Foundation

/// 頻出度ランク。各段（基本800 / 重要700 / 難単語400）の中を掲載順に3等分したもの。
/// 通し番号で切ると段とランクがほぼ一致し、段×ランクの絞り込みが空になってしまう。
enum FrequencyRank: String, Codable, CaseIterable, Identifiable {
    case a = "A"
    case b = "B"
    case c = "C"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .a: return "頻出A"
        case .b: return "頻出B"
        case .c: return "頻出C"
        }
    }
}

/// 語彙階層。
///
/// 1900語をひとまとめに回すと、頻出の基本語と難関大でしか出ない語が同じ確率で並び、
/// 学習時間が薄まる。入試での出方が違う3つの段（基本800 / 重要700 / 難単語400）を
/// 属性として持ち、いまどの段を潰しているのかが見える状態にする。
///
/// `rawValue` は英検版から引き継いだ 1/2/3 をそのまま使う。既存ストアの移行と
/// `StudyScope` の比較がこの値に依存しているため、名前だけを入試向けに読み替えている。
enum VocabularyTier: Int, Codable, CaseIterable, Identifiable {
    /// 基本単語800（No.1–800）。長文を読む土台になる最頻出語
    case basic = 1
    /// 重要単語700（No.801–1500）。合否を分ける中心層
    case bridge = 2
    /// 難単語400（No.1501–1900）。難関大で差がつく語
    case core = 3

    var id: Int { rawValue }

    var displayName: String {
        switch self {
        case .basic: return "基本800"
        case .bridge: return "重要700"
        case .core: return "難単語400"
        }
    }

    var summary: String {
        switch self {
        case .basic: return "No.1–800。長文を読む土台になる最頻出語"
        case .bridge: return "No.801–1500。合否を分ける入試の中心層"
        case .core: return "No.1501–1900。難関大で差がつく語"
        }
    }
}

/// 語彙のドメイン（使用文脈）。
/// 入試の長文は環境・科学技術・医療・経済・社会といった話題に偏るため、
/// 苦手な話題だけを集中的に回せるようにする。
enum VocabularyDomain: String, Codable, CaseIterable, Identifiable {
    case daily
    case environment
    case technology
    case health
    case business
    case society
    case education
    case general

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .daily: return "日常生活"
        case .environment: return "環境"
        case .technology: return "科学技術"
        case .health: return "医療・健康"
        case .business: return "経済・ビジネス"
        case .society: return "社会"
        case .education: return "教育・学術"
        case .general: return "一般"
        }
    }
}

/// 単語の出どころ。
///
/// 同梱JSONの単語は改訂のたびに総入れ替えされるが、ユーザーが自分で追加した単語は
/// そこで消えてはいけない。両者を区別できないと、アプリ更新で自作の単語が失われる。
enum WordSource: String, Codable {
    case bundled
    case user
}

enum PartOfSpeech: String, Codable, CaseIterable, Identifiable {
    case noun
    case verb
    case adjective
    case adverb
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .noun: return "名詞"
        case .verb: return "動詞"
        case .adjective: return "形容詞"
        case .adverb: return "副詞"
        case .other: return "その他"
        }
    }
}

/// 単語ごとの習熟段階。
///
/// 直近の正誤で反転させるのではなく、間隔反復の習得段階（`UserProgress.reviewBox`）から導く。
/// 1回正解しただけで「覚えた」にしてしまうと、実際には翌日忘れている語まで覚えた扱いになり、
/// 習熟度の表示が学習の実態と乖離して意味を失うため。
enum LearningStatus: String, Codable, CaseIterable, Identifiable {
    /// 一度も出題していない
    case notStudied
    /// 直近で間違えた、または復習期限が過ぎている
    case needsReview
    /// 正解を重ねている途中（復習間隔は1〜3日）
    case learning
    /// 1週間以上の間隔を空けても正解できた
    case memorized

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .notStudied: return "未学習"
        case .needsReview: return "要復習"
        case .learning: return "学習中"
        case .memorized: return "覚えた"
        }
    }

    /// この段階に到達する条件。画面上の「iマーク」でそのまま見せる。
    var criteria: String {
        switch self {
        case .notStudied: return "まだ一度も出題されていない単語です。"
        case .needsReview: return "直近で間違えたか、復習の期限が来ている単語です。優先して出題されます。"
        case .learning: return "正解を重ねている途中の単語です。1〜3日の間隔で再出題されます。"
        case .memorized: return "1週間以上あけても正解できた単語です。以後は間隔を広げて確認します。"
        }
    }

    /// 単語帳・習熟度バー・凡例で同じ見た目にするため、記号と色は段階自身に持たせる
    var symbolName: String {
        switch self {
        case .notStudied: return "circle"
        case .needsReview: return "exclamationmark.circle.fill"
        case .learning: return "arrow.triangle.2.circlepath.circle.fill"
        case .memorized: return "checkmark.circle.fill"
        }
    }
}
