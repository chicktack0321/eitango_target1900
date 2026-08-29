import Foundation

/// 対象試験に依存する値と、外部に公開しているURLの置き場所。
///
/// 英検2級版・準1級版などを別アプリとして出す方針のため、版ごとに変わる値が
/// コードのあちこちに散っていると横展開のたびに取りこぼす。ここ1か所と
/// `vocab/master.json` を差し替えれば別の版を出せる状態にしておく。
enum AppConfig {

    // MARK: - 対象

    /// 画面に出す対象レベルの表記
    static let levelDisplayName = "大学入試 頻出1900語"

    /// アプリ名（ホーム画面のアイコン下は Info.plist の CFBundleDisplayName が担う）
    static let appDisplayName = "英単語1900"

    /// 同梱する語彙データ（拡張子を除いたファイル名）
    static let seedResourceName = "word_master_seed"

    // MARK: - 出典

    /// 収録語は市販の単語帳そのものではなく、大学入試の頻出語から独自に構成している。
    /// 特定の書籍と提携していると誤解させないため、アプリ内とストアの説明文の両方に同じ文言を出す。
    static let sourceNotice = """
    本アプリは大学入試で頻出する英単語1900語を独自に収録した学習アプリです。\
    特定の書籍・出版社と提携し、またはその承認を受けたものではありません。
    """

    // MARK: - 公開ページ

    /// App Store Connect にも同じURLを登録する（プライバシーポリシーは全アプリで必須）
    static let privacyPolicyURL = URL(string: "https://sites.google.com/view/eitango-tokkun/privacy-policy")!
    static let supportURL = URL(string: "https://sites.google.com/view/eitango-tokkun/support")!
}
