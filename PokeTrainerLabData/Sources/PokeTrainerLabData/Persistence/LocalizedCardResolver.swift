import Foundation
import GRDB
import PokeTrainerLabDomain

struct LocalizedCardResolver: Sendable {
    let fallbackLanguage: CardLanguage
    let mergeStrategy: any CardMergeStrategy

    init(
        fallbackLanguage: CardLanguage = .english,
        mergeStrategy: any CardMergeStrategy = LocalizedFallbackCardMergeStrategy()
    ) {
        self.fallbackLanguage = fallbackLanguage
        self.mergeStrategy = mergeStrategy
    }

    func resolve(_ record: PokemonCardRecord, in db: Database) throws -> PokemonCard {
        let primary = RecordMappers.domain(from: record)
        guard primary.language != fallbackLanguage, primary.rules.isEmpty else { return primary }
        let fallbackRecord = try PokemonCardRecord
            .filter(Column("set_code") == record.setCode
                    && Column("collector_number_full") == record.collectorNumberFull
                    && Column("language") == fallbackLanguage.identifier
                    && Column("rules_json") != "[]")
            .fetchOne(db)
        return mergeStrategy.merge(
            primary: primary,
            fallback: fallbackRecord.map(RecordMappers.domain(from:))
        )
    }

    func resolve(_ records: [PokemonCardRecord], in db: Database) throws -> [PokemonCard] {
        try records.map { try resolve($0, in: db) }
    }
}
