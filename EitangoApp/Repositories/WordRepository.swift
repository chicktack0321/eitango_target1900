import Foundation
import SwiftData

/// WordMaster への問い合わせを集約する。ViewModelがSwiftDataのクエリ構文に直接依存しないようにする層。
@MainActor
struct WordRepository {
    let context: ModelContext

    func fetchAll() -> [WordMaster] {
        (try? context.fetch(FetchDescriptor<WordMaster>(sortBy: [SortDescriptor(\.wordId)]))) ?? []
    }

    func fetchCount() -> Int {
        (try? context.fetchCount(FetchDescriptor<WordMaster>())) ?? 0
    }

    /// 範囲（`StudyScope`）に入る語を返す。習熟度の集計はこちらを直接使う。
    ///
    /// 全1,900語が無料なので、絞り込む条件はユーザーが選んだ範囲だけ。
    /// 課金で出題範囲を絞っていた頃は権利との積を取っていたが、その掛け合わせは無くなった。
    func fetchWords(matching scope: StudyScope) -> [WordMaster] {
        fetchAll().filter { scope.contains($0) }
    }

    /// クイズ・タイピング・聞き流しの出題母集団。
    /// 既定の範囲を端末の設定から読む点だけが `fetchWords(matching:)` と違う。
    func fetchStudyPool(scope: StudyScope = StudySettings.studyScope) -> [WordMaster] {
        fetchWords(matching: scope)
    }

    /// 指定した範囲に入る語数。出題を始める前に「この条件で何語あるか」を見せるために使う
    func countStudyPool(scope: StudyScope) -> Int {
        fetchStudyPool(scope: scope).count
    }

    func fetch(category: FrequencyRank?, partOfSpeech: PartOfSpeech?) -> [WordMaster] {
        var descriptor = FetchDescriptor<WordMaster>(sortBy: [SortDescriptor(\.wordId)])

        switch (category, partOfSpeech) {
        case let (.some(category), .some(pos)):
            let c = category.rawValue, p = pos.rawValue
            descriptor.predicate = #Predicate { $0.categoryRaw == c && $0.partOfSpeechRaw == p }
        case let (.some(category), nil):
            let c = category.rawValue
            descriptor.predicate = #Predicate { $0.categoryRaw == c }
        case let (nil, .some(pos)):
            let p = pos.rawValue
            descriptor.predicate = #Predicate { $0.partOfSpeechRaw == p }
        case (nil, nil):
            break
        }

        return (try? context.fetch(descriptor)) ?? []
    }
}
