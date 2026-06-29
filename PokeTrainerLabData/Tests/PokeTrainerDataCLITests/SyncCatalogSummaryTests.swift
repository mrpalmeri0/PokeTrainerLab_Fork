import XCTest
import PokeTrainerLabDomain
@testable import PokeTrainerDataCLI
@testable import PokeTrainerLabData

final class SyncCatalogSummaryTests: XCTestCase {
    func test_recordAggregatesSuccessfulAndFailedSetResults() {
        var summary = SyncCatalogSummary(metadataResult: SyncResult(
            provider: .tcgDex,
            languages: [.init(identifier: "it-IT")],
            seriesUpserted: 2,
            seriesSkipped: 3,
            setsUpserted: 4,
            setsSkipped: 5
        ))

        summary.record(setResult: SyncResult(provider: .tcgDex, cardsUpserted: 10, cardsSkipped: 1))
        summary.record(setResult: SyncResult(
            provider: .tcgDex,
            cardsUpserted: 2,
            cardsSkipped: 3,
            failures: [
                SyncFailure(
                    stage: .cards,
                    language: .init(identifier: "it-IT"),
                    setCode: "sv10",
                    message: "failed"
                )
            ]
        ))

        XCTAssertEqual(summary.seriesUpserted, 2)
        XCTAssertEqual(summary.seriesSkipped, 3)
        XCTAssertEqual(summary.setsUpserted, 4)
        XCTAssertEqual(summary.setsSkipped, 5)
        XCTAssertEqual(summary.totalSetsProcessed, 2)
        XCTAssertEqual(summary.successfulSets, 1)
        XCTAssertEqual(summary.failedSets, 1)
        XCTAssertEqual(summary.totalCardsUpserted, 12)
        XCTAssertEqual(summary.totalCardsSkipped, 4)
        XCTAssertEqual(summary.totalFailures, 1)
        XCTAssertEqual(summary.exitCode, .validationFailed)
    }
}
