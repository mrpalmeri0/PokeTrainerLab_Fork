import Foundation

struct MarkdownDataQualityReportRenderer {
    func render(_ report: DataQualityReport) -> String {
        var lines: [String] = []
        lines.append("# Data Quality Report")
        lines.append("")
        appendSummary(report, to: &lines)
        appendDatabase(report, to: &lines)
        appendCardIdentity(report, to: &lines)
        appendCardTypes(report, to: &lines)
        appendImages(report, to: &lines)
        appendLanguageFallbackAnalysis(report.languageFallbackAnalysis, to: &lines)
        appendOwnership(report, to: &lines)
        appendIssues(title: "Errors", issues: report.issues.filter { $0.severity == .error }, empty: "No blocking errors.", to: &lines)
        appendIssues(title: "Warnings", issues: report.issues.filter { $0.severity == .warning }, empty: "No warnings.", to: &lines)
        appendLimitations(report.limitations, to: &lines)
        lines.append("## SQL Debug Queries")
        lines.append("")
        lines.append(SQLDebugQueryCatalog.markdown(scope: report.scope))
        lines.append("")
        return lines.joined(separator: "\n")
    }

    private func appendSummary(_ report: DataQualityReport, to lines: inout [String]) {
        lines.append("## Summary")
        lines.append("")
        lines.append("* series count: \(report.summary.seriesCount)")
        lines.append("* sets count: \(report.summary.setsCount)")
        lines.append("* cards count: \(report.summary.cardsCount)")
        lines.append("* ownership rows count: \(report.summary.ownershipRowsCount)")
        if let decksCount = report.summary.decksCount {
            lines.append("* decks count: \(decksCount)")
        }
        lines.append("* errors count: \(report.errorsCount)")
        lines.append("* warnings count: \(report.warningsCount)")
        lines.append("")
    }

    private func appendDatabase(_ report: DataQualityReport, to lines: inout [String]) {
        lines.append("## Database")
        lines.append("")
        lines.append("* path: \(report.databasePath)")
        lines.append("* generated at: \(ISO8601DateFormatter().string(from: report.generatedAt))")
        lines.append("* scope: \(report.scope.description)")
        lines.append("")
    }

    private func appendCardIdentity(_ report: DataQualityReport, to lines: inout [String]) {
        lines.append("## Card Identity")
        lines.append("")
        lines.append("* unique variantID count: \(report.summary.uniqueVariantIDCount)")
        lines.append("* unique functionalCardID count: \(report.summary.uniqueFunctionalCardIDCount)")
        lines.append("* unique deckLimitID count: \(report.summary.uniqueDeckLimitIDCount)")
        lines.append("* duplicate variantID count: \(report.summary.duplicateVariantIDCount)")
        lines.append("")
    }

    private func appendCardTypes(_ report: DataQualityReport, to lines: inout [String]) {
        lines.append("## Card Types")
        lines.append("")
        lines.append("* pokemon: \(report.summary.pokemonCount)")
        lines.append("* trainer: \(report.summary.trainerCount)")
        lines.append("* energy: \(report.summary.energyCount)")
        lines.append("* unknown: \(report.summary.unknownTypeCount)")
        lines.append("")
    }

    private func appendImages(_ report: DataQualityReport, to lines: inout [String]) {
        lines.append("## Images")
        lines.append("")
        lines.append("* cards with image: \(report.summary.cardsWithImageCount)")
        lines.append("* cards without image: \(report.summary.cardsWithoutImageCount)")
        lines.append("")
    }

    private func appendLanguageFallbackAnalysis(_ analysis: LanguageFallbackAnalysis, to lines: inout [String]) {
        lines.append("## Language Fallback Analysis")
        lines.append("")
        lines.append("* primary language: \(analysis.primaryLanguage)")
        lines.append("* fallback language: \(analysis.fallbackLanguage)")
        lines.append("* cards with missing localized rules: \(analysis.cardsWithMissingLocalizedRules)")
        lines.append("* fallback en-US available: \(analysis.fallbackAvailable)")
        lines.append("* fallback unavailable: \(analysis.fallbackUnavailable)")
        lines.append("* provider gap all languages: \(analysis.providerGapAllLanguages)")
        lines.append("")
        lines.append("### Top Sets By Fallback Availability")
        lines.append("")
        if analysis.topSetsByFallbackAvailability.isEmpty {
            lines.append("No missing localized rules found.")
        } else {
            for row in analysis.topSetsByFallbackAvailability {
                lines.append(
                    "* \(row.setCode): missing=\(row.missingLocalizedRules), " +
                    "fallback=\(row.fallbackAvailable), unavailable=\(row.fallbackUnavailable), " +
                    "providerGap=\(row.providerGapAllLanguages)"
                )
            }
        }
        lines.append("")
    }

    private func appendOwnership(_ report: DataQualityReport, to lines: inout [String]) {
        lines.append("## Ownership")
        lines.append("")
        lines.append("* rows count: \(report.summary.ownershipRowsCount)")
        lines.append("* total owned copies: \(report.summary.totalOwnedCopies)")
        lines.append("* negative rows count: \(report.summary.negativeOwnershipRowsCount)")
        lines.append("")
    }

    private func appendIssues(title: String, issues: [DataQualityIssue], empty: String, to lines: inout [String]) {
        lines.append("## \(title)")
        lines.append("")
        if issues.isEmpty {
            lines.append(empty)
        } else {
            for issue in issues {
                let id = issue.entityID.map { " (\($0))" } ?? ""
                lines.append("* [\(issue.code)] \(issue.entity)\(id): \(issue.message)")
            }
        }
        lines.append("")
    }

    private func appendLimitations(_ limitations: [String], to lines: inout [String]) {
        guard !limitations.isEmpty else { return }
        lines.append("## Limitations")
        lines.append("")
        for limitation in limitations {
            lines.append("* \(limitation)")
        }
        lines.append("")
    }
}
