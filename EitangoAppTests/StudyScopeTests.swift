import XCTest
@testable import EitangoApp

/// 出題・集計の範囲を絞る条件をテストする。
///
/// 「自分で追加した単語は、段や分野をどう絞っても必ず出る」という例外が絡むため、
/// 条件の組み合わせを個別に押さえる。
final class StudyScopeTests: XCTestCase {

    private func word(
        id: String = "w1",
        tier: VocabularyTier = .core,
        category: FrequencyRank = .a,
        domain: VocabularyDomain = .general,
        source: WordSource = .bundled
    ) -> WordMaster {
        WordMaster(
            wordId: id,
            word: "word",
            meaning: "意味",
            example: "",
            frequencyCount: 0,
            category: category,
            partOfSpeech: .noun,
            source: source,
            tier: tier,
            domain: domain
        )
    }

    // MARK: - 階層

    /// 既定では全1,900語（基本800を含む）が出題対象になる。
    /// 入試1900語では基本800も覚える対象で、外すと最頻出語が一度も出題されない。
    func testDefaultScopeCoversEveryTier() {
        let scope = StudyScope.default

        XCTAssertTrue(scope.contains(word(tier: .basic)))
        XCTAssertTrue(scope.contains(word(tier: .bridge)))
        XCTAssertTrue(scope.contains(word(tier: .core)))
    }

    /// 階層を選ぶと、その階層だけになる
    func testSelectingTierNarrowsToThatTierOnly() {
        var scope = StudyScope.default
        scope.tier = .basic

        XCTAssertTrue(scope.contains(word(tier: .basic)))
        XCTAssertFalse(scope.contains(word(tier: .core)))
    }

    // MARK: - 頻出度・分野

    func testCategoryAndDomainNarrowTheScope() {
        var scope = StudyScope.default
        scope.category = .a
        scope.domain = .environment

        XCTAssertTrue(
            scope.contains(word(category: .a, domain: .environment))
        )
        XCTAssertFalse(
            scope.contains(word(category: .b, domain: .environment))
        )
        XCTAssertFalse(
            scope.contains(word(category: .a, domain: .health))
        )
    }

    // MARK: - 自分で追加した単語

    /// 自分で入れた語が出てこないのは、どんな理由であれ意図に反する。
    /// 階層でも分野でも弾かれないこと。
    func testUserWordIsAlwaysIncluded() {
        var scope = StudyScope.default
        scope.tier = .basic
        scope.domain = .environment

        let mine = word(tier: .core, domain: .health, source: .user)

        XCTAssertTrue(scope.contains(mine))
    }

    /// 「自分の単語のみ」を選ぶと、同梱の語は他の条件に関わらず外れる
    func testOnlyUserWordsExcludesEverythingElse() {
        var scope = StudyScope.default
        scope.onlyUserWords = true

        XCTAssertTrue(scope.contains(word(source: .user)))
        XCTAssertFalse(scope.contains(word(source: .bundled)))
    }

    // MARK: - 未指定

    /// 段を選んでいなければ、出題も習熟度の集計も全段が対象になること。
    /// 課金で出題範囲を絞っていた頃はここが用途ごとに違ったが、いまは一本化されている。
    func testUnspecifiedTierCoversEveryTier() {
        let scope = StudyScope.default

        for tier in VocabularyTier.allCases {
            XCTAssertTrue(scope.contains(word(tier: tier)), "\(tier) が対象から外れている")
        }
    }

    // MARK: - 表示

    func testSummaryDescribesTheScope() {
        XCTAssertEqual(StudyScope.default.summary, "すべて")

        var scope = StudyScope.default
        scope.tier = .core
        scope.domain = .environment
        XCTAssertEqual(scope.summary, "難単語400 / 環境")

        scope.onlyUserWords = true
        XCTAssertEqual(scope.summary, "自分で追加した単語のみ")
    }
}
