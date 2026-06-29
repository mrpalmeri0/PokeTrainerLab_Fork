import Foundation

struct ReportCommand {
    func run(databasePath: String, scope: DataQualityScope, outputPath: String) async throws -> CLIExitCode {
        let database = try CommandSupport.database(path: databasePath)
        let snapshot = try await DataQualitySnapshot.load(from: database, scope: scope)
        let report = DataQualityValidator().validate(snapshot: snapshot, databasePath: databasePath, scope: scope)
        let markdown = MarkdownDataQualityReportRenderer().render(report)
        let outputURL = URL(fileURLWithPath: outputPath)
        try FileManager.default.createDirectory(
            at: outputURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try markdown.write(to: outputURL, atomically: true, encoding: .utf8)
        print("Report generated: \(outputPath)")
        return .success
    }
}
