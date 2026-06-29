import Foundation

enum DataQualityScope: Equatable {
    case database
    case set(code: String, language: String)

    var description: String {
        switch self {
        case .database:
            return "database"
        case let .set(code, language):
            return "set \(code) / \(language)"
        }
    }
}

struct DataQualitySummary: Equatable {
    let seriesCount: Int
    let setsCount: Int
    let cardsCount: Int
    let ownershipRowsCount: Int
    let decksCount: Int?
    let uniqueVariantIDCount: Int
    let uniqueFunctionalCardIDCount: Int
    let uniqueDeckLimitIDCount: Int
    let duplicateVariantIDCount: Int
    let pokemonCount: Int
    let trainerCount: Int
    let energyCount: Int
    let unknownTypeCount: Int
    let cardsWithImageCount: Int
    let cardsWithoutImageCount: Int
    let totalOwnedCopies: Int
    let negativeOwnershipRowsCount: Int
}

struct DataQualityReport: Equatable {
    let databasePath: String
    let generatedAt: Date
    let scope: DataQualityScope
    let summary: DataQualitySummary
    let languageFallbackAnalysis: LanguageFallbackAnalysis
    let issues: [DataQualityIssue]
    let limitations: [String]

    var errorsCount: Int {
        issues.filter { $0.severity == .error }.count
    }

    var warningsCount: Int {
        issues.filter { $0.severity == .warning }.count
    }

    var hasBlockingErrors: Bool {
        errorsCount > 0
    }
}

struct DataQualitySnapshot: Equatable {
    let series: [SeriesDiagnosticRow]
    let sets: [SetDiagnosticRow]
    let cards: [CardDiagnosticRow]
    let ownerships: [OwnershipDiagnosticRow]
}

struct SeriesDiagnosticRow: Equatable {
    let id: String
    let name: String
    let numberOfSet: Int
}

struct SetDiagnosticRow: Equatable {
    let code: String
    let language: String
    let name: String
    let recordsCount: Int
}

struct CardDiagnosticRow: Equatable {
    let id: String
    let language: String
    let setCode: String
    let name: String
    let cardType: String
    let collectorNumber: String
    let rarity: String?
    let variantID: String
    let functionalCardID: String
    let deckLimitID: String
    let imageFront: String?
    let pokemonDetailsJSON: String?
    let trainerDetailsJSON: String?
    let energyDetailsJSON: String?
    let rulesJSON: String
    let sourceProvider: String
}

struct OwnershipDiagnosticRow: Equatable {
    let variantID: String
    let copiesCount: Int
}

struct LanguageFallbackAnalysis: Equatable {
    let primaryLanguage: String
    let fallbackLanguage: String
    let cardsWithMissingLocalizedRules: Int
    let fallbackAvailable: Int
    let fallbackUnavailable: Int
    let providerGapAllLanguages: Int
    let topSetsByFallbackAvailability: [SetFallbackAvailability]

    static let empty = LanguageFallbackAnalysis(
        primaryLanguage: "it-IT",
        fallbackLanguage: "en-US",
        cardsWithMissingLocalizedRules: 0,
        fallbackAvailable: 0,
        fallbackUnavailable: 0,
        providerGapAllLanguages: 0,
        topSetsByFallbackAvailability: []
    )
}

struct SetFallbackAvailability: Equatable {
    let setCode: String
    let missingLocalizedRules: Int
    let fallbackAvailable: Int
    let fallbackUnavailable: Int
    let providerGapAllLanguages: Int
}

struct LanguageComparisonReport: Equatable {
    let setCode: String
    let primaryLanguage: String
    let fallbackLanguage: String
    let primaryCardsCount: Int
    let fallbackCardsCount: Int
    let missingRulesPrimary: Int
    let missingRulesFallback: Int
    let fallbackAvailableCount: Int
    let fallbackUnavailableCount: Int
    let providerGapAllLanguagesCount: Int
    let samples: [LanguageComparisonSample]
}

struct LanguageComparisonSample: Equatable {
    let name: String
    let collectorNumber: String
    let primaryVariantID: String
    let classification: String
}

struct ResolvedDataQualityReport: Equatable {
    let databasePath: String
    let generatedAt: Date
    let primaryLanguage: String
    let fallbackLanguage: String
    let rawPrimaryCardsCount: Int
    let fallbackCardsCount: Int
    let rawMissingRules: Int
    let resolvedMissingRules: Int
    let rulesRecoveredByFallback: Int
    let unresolvedMissingRules: Int
    let sets: [ResolvedSetQualityRow]
}

struct ResolvedSetQualityRow: Equatable {
    let setCode: String
    let rawMissingRules: Int
    let recoveredByFallback: Int
    let stillMissingAfterResolve: Int
}

struct ResolvedRawCardRow: Equatable {
    let id: String
    let language: String
    let setCode: String
    let collectorNumber: String
    let rulesJSON: String

    var hasEmptyRules: Bool {
        rulesJSON == "[]" || rulesJSON.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
