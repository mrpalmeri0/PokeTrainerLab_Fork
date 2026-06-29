import Foundation

struct ValidateCommand {
    func run(databasePath: String, scope: DataQualityScope) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        let snapshot = try await DataQualitySnapshot.load(from: database, scope: scope)
        let report = DataQualityValidator().validate(snapshot: snapshot, databasePath: databasePath, scope: scope)
        print("Data quality validation")
        print("scope: \(scope.description)")
        print("series: \(report.summary.seriesCount)")
        print("sets: \(report.summary.setsCount)")
        print("cards: \(report.summary.cardsCount)")
        print("errors: \(report.errorsCount)")
        print("warnings: \(report.warningsCount)")
        for limitation in report.limitations {
            print("limitation: \(limitation)")
        }
        return DataQualityValidator().exitCode(for: report)
    }
}
