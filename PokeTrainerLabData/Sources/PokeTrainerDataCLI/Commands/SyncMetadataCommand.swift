import Foundation
import PokeTrainerLabData
import PokeTrainerLabDomain

struct SyncMetadataCommand {
    func run(databasePath: String, language: CardLanguage) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        let orchestrator = SyncOrchestrator(dataSource: TCGDexCardDataSource(), database: database)
        let result = await orchestrator.syncMetadata(languages: [language])
        CommandSupport.printSyncResult(result)
        return result.hasFailures ? .runtimeError : .success
    }
}
