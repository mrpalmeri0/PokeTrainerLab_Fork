import XCTest
@testable import PokeTrainerDataCLI

final class CLIArgumentsTests: XCTestCase {
    func test_parseResetWithDatabase() throws {
        let arguments = try CLIArguments.parse([
            "PokeTrainerDataCLI",
            "reset",
            "--database",
            "../Data/poketrainerlab.sqlite"
        ])

        XCTAssertEqual(arguments.command, .reset(database: "../Data/poketrainerlab.sqlite"))
    }

    func test_parseSetLanguageAndOutput() throws {
        let arguments = try CLIArguments.parse([
            "PokeTrainerDataCLI",
            "report-set",
            "--database",
            "../Data/poketrainerlab.sqlite",
            "--set",
            "sv10",
            "--language",
            "it-IT",
            "--output",
            "../DataReports/sv10.md"
        ])

        XCTAssertEqual(
            arguments.command,
            .reportSet(
                database: "../Data/poketrainerlab.sqlite",
                set: "sv10",
                language: .init(identifier: "it-IT"),
                output: "../DataReports/sv10.md"
            )
        )
    }

    func test_parseSyncCatalogWithDatabaseAndLanguage() throws {
        let arguments = try CLIArguments.parse([
            "PokeTrainerDataCLI",
            "sync-catalog",
            "--database",
            "../Data/poketrainerlab.sqlite",
            "--language",
            "it-IT"
        ])

        XCTAssertEqual(
            arguments.command,
            .syncCatalog(database: "../Data/poketrainerlab.sqlite", language: .init(identifier: "it-IT"))
        )
    }

    func test_parseCompareLanguage() throws {
        let arguments = try CLIArguments.parse([
            "PokeTrainerDataCLI",
            "compare-language",
            "--database",
            "../Data/poketrainerlab.sqlite",
            "--set",
            "bw7",
            "--primary",
            "it-IT",
            "--fallback",
            "en-US"
        ])

        XCTAssertEqual(
            arguments.command,
            .compareLanguage(
                database: "../Data/poketrainerlab.sqlite",
                set: "bw7",
                primary: .init(identifier: "it-IT"),
                fallback: .init(identifier: "en-US")
            )
        )
    }

    func test_parseReportResolved() throws {
        let arguments = try CLIArguments.parse([
            "PokeTrainerDataCLI",
            "report-resolved",
            "--database",
            "../Data/poketrainerlab.sqlite",
            "--language",
            "it-IT",
            "--fallback",
            "en-US",
            "--output",
            "../DataReports/resolved-data-quality.md"
        ])

        XCTAssertEqual(
            arguments.command,
            .reportResolved(
                database: "../Data/poketrainerlab.sqlite",
                language: .init(identifier: "it-IT"),
                fallback: .init(identifier: "en-US"),
                output: "../DataReports/resolved-data-quality.md"
            )
        )
    }
}
