import XCTest
@testable import PokeTrainerDataCLI

final class LanguageComparisonAnalyzerTests: XCTestCase {
    func test_analyzeClassifiesFallbackAvailability() {
        let snapshot = DataQualitySnapshot(
            series: [],
            sets: [],
            cards: [
                card(number: "1", language: "it-IT", rulesJSON: "[]"),
                card(number: "1", language: "en-US", rulesJSON: "[{}]"),
                card(number: "2", language: "it-IT", rulesJSON: "[]"),
                card(number: "2", language: "en-US", rulesJSON: "[]"),
                card(number: "3", language: "it-IT", rulesJSON: "[]")
            ],
            ownerships: []
        )

        let report = LanguageComparisonAnalyzer().analyze(
            snapshot: snapshot,
            setCode: "bw7",
            primaryLanguage: "it-IT",
            fallbackLanguage: "en-US"
        )

        XCTAssertEqual(report.primaryCardsCount, 3)
        XCTAssertEqual(report.fallbackCardsCount, 2)
        XCTAssertEqual(report.missingRulesPrimary, 3)
        XCTAssertEqual(report.missingRulesFallback, 1)
        XCTAssertEqual(report.fallbackAvailableCount, 1)
        XCTAssertEqual(report.fallbackUnavailableCount, 1)
        XCTAssertEqual(report.providerGapAllLanguagesCount, 1)
        XCTAssertEqual(report.samples.map(\.classification), [
            "fallback_rules_available",
            "provider_gap_all_languages",
            "missing_rules_no_fallback"
        ])
    }

    private func card(number: String, language: String, rulesJSON: String) -> CardDiagnosticRow {
        CardDiagnosticRow(
            id: "bw7-\(number)_\(language)",
            language: language,
            setCode: "bw7",
            name: "Card \(number)",
            cardType: "POKEMON",
            collectorNumber: number,
            rarity: "Rare",
            variantID: "bw7-\(number)_\(language)",
            functionalCardID: "func_\(number)",
            deckLimitID: "deck_\(number)",
            imageFront: "https://example.com/\(number).webp",
            pokemonDetailsJSON: "{}",
            trainerDetailsJSON: nil,
            energyDetailsJSON: nil,
            rulesJSON: rulesJSON,
            sourceProvider: "tcgDex"
        )
    }
}
