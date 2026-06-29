import Foundation
import PokeTrainerLabDomain

struct CompareLanguageCommand {
    func run(
        databasePath: String,
        setCode: String,
        primary: CardLanguage,
        fallback: CardLanguage
    ) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        let snapshot = try await DataQualitySnapshot.loadLanguageComparison(
            from: database,
            setCode: setCode,
            primaryLanguage: primary.identifier,
            fallbackLanguage: fallback.identifier
        )
        let report = LanguageComparisonAnalyzer().analyze(
            snapshot: snapshot,
            setCode: setCode,
            primaryLanguage: primary.identifier,
            fallbackLanguage: fallback.identifier
        )
        print("language comparison")
        print("set: \(report.setCode)")
        print("primary: \(report.primaryLanguage)")
        print("fallback: \(report.fallbackLanguage)")
        print("cards count primary: \(report.primaryCardsCount)")
        print("cards count fallback: \(report.fallbackCardsCount)")
        print("missing rules primary: \(report.missingRulesPrimary)")
        print("missing rules fallback: \(report.missingRulesFallback)")
        print("fallback available count: \(report.fallbackAvailableCount)")
        print("fallback unavailable count: \(report.fallbackUnavailableCount)")
        print("provider gap all languages: \(report.providerGapAllLanguagesCount)")
        print("")
        print("sample 20 cards:")
        for sample in report.samples.prefix(20) {
            print(
                "- \(sample.collectorNumber) \(sample.name) " +
                "variantID=\(sample.primaryVariantID) classification=\(sample.classification)"
            )
        }
        return .success
    }
}

struct LanguageComparisonAnalyzer {
    func analyze(
        snapshot: DataQualitySnapshot,
        setCode: String,
        primaryLanguage: String,
        fallbackLanguage: String
    ) -> LanguageComparisonReport {
        let primaryCards = snapshot.cards.filter { $0.setCode == setCode && $0.language == primaryLanguage }
        let fallbackCards = snapshot.cards.filter { $0.setCode == setCode && $0.language == fallbackLanguage }
        let fallbackByCollector = Dictionary(grouping: fallbackCards, by: \.collectorNumber).mapValues { cards in
            cards.first(where: { !$0.hasEmptyRules }) ?? cards[0]
        }
        var fallbackAvailable = 0
        var fallbackUnavailable = 0
        var providerGap = 0
        var samples: [LanguageComparisonSample] = []

        for card in primaryCards where card.hasEmptyRules {
            let classification: String
            if let fallback = fallbackByCollector[card.collectorNumber] {
                if fallback.hasEmptyRules {
                    providerGap += 1
                    classification = "provider_gap_all_languages"
                } else {
                    fallbackAvailable += 1
                    classification = "fallback_rules_available"
                }
            } else {
                fallbackUnavailable += 1
                classification = "missing_rules_no_fallback"
            }
            if samples.count < 20 {
                samples.append(LanguageComparisonSample(
                    name: card.name,
                    collectorNumber: card.collectorNumber,
                    primaryVariantID: card.variantID,
                    classification: classification
                ))
            }
        }

        return LanguageComparisonReport(
            setCode: setCode,
            primaryLanguage: primaryLanguage,
            fallbackLanguage: fallbackLanguage,
            primaryCardsCount: primaryCards.count,
            fallbackCardsCount: fallbackCards.count,
            missingRulesPrimary: primaryCards.filter(\.hasEmptyRules).count,
            missingRulesFallback: fallbackCards.filter(\.hasEmptyRules).count,
            fallbackAvailableCount: fallbackAvailable,
            fallbackUnavailableCount: fallbackUnavailable,
            providerGapAllLanguagesCount: providerGap,
            samples: samples
        )
    }
}
