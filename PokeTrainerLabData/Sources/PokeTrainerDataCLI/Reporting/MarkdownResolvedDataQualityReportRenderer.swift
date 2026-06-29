import Foundation

struct MarkdownResolvedReportRenderer {
    func render(_ report: ResolvedDataQualityReport) -> String {
        var lines: [String] = []
        lines.append("# Resolved Data Quality Report")
        lines.append("")
        appendDatabase(report, to: &lines)
        appendSummary(report, to: &lines)
        appendSets(report.sets, to: &lines)
        return lines.joined(separator: "\n") + "\n"
    }

    private func appendDatabase(_ report: ResolvedDataQualityReport, to lines: inout [String]) {
        lines.append("## Database")
        lines.append("")
        lines.append("* path: \(report.databasePath)")
        lines.append("* generated at: \(ISO8601DateFormatter().string(from: report.generatedAt))")
        lines.append("* primary language: \(report.primaryLanguage)")
        lines.append("* fallback language: \(report.fallbackLanguage)")
        lines.append("")
    }

    private func appendSummary(_ report: ResolvedDataQualityReport, to lines: inout [String]) {
        lines.append("## Summary")
        lines.append("")
        lines.append("* raw primary cards count: \(report.rawPrimaryCardsCount)")
        lines.append("* fallback cards count: \(report.fallbackCardsCount)")
        lines.append("* raw missing rules: \(report.rawMissingRules)")
        lines.append("* resolved missing rules: \(report.resolvedMissingRules)")
        lines.append("* rules recovered by fallback: \(report.rulesRecoveredByFallback)")
        lines.append("* unresolved missing rules: \(report.unresolvedMissingRules)")
        lines.append("")
    }

    private func appendSets(_ rows: [ResolvedSetQualityRow], to lines: inout [String]) {
        lines.append("## Sets")
        lines.append("")
        if rows.isEmpty {
            lines.append("No raw missing rules found.")
            lines.append("")
            return
        }
        lines.append("| set_code | raw_missing_rules | recovered_by_fallback | still_missing_after_resolve |")
        lines.append("|---|---:|---:|---:|")
        for row in rows {
            lines.append(
                "| \(row.setCode) | \(row.rawMissingRules) | " +
                "\(row.recoveredByFallback) | \(row.stillMissingAfterResolve) |"
            )
        }
        lines.append("")
    }
}
