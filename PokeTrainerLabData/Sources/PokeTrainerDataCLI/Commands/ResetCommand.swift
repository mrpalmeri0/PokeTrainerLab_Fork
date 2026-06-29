import Foundation

struct ResetCommand {
    func run(databasePath: String) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        try await database.eraseAllRows()
        print("Database reset complete.")
        print("database: \(databasePath)")
        return .success
    }
}
