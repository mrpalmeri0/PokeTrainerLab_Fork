import Foundation
import PokeTrainerLabData
import PokeTrainerLabDomain

struct SyncCardsCommand {
    func run(databasePath: String, setCode: String, language: CardLanguage) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        let orchestrator = SyncOrchestrator(dataSource: TCGDexCardDataSource(), database: database)
        let result = await orchestrator.syncCards(setCode: setCode, language: language)
        CommandSupport.printSyncResult(result)
        return result.hasFailures ? .runtimeError : .success
    }
}
