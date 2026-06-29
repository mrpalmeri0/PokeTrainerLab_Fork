import Foundation

enum DataQualitySeverity: String, Equatable {
    case error
    case warning
}

struct DataQualityIssue: Equatable {
    let severity: DataQualitySeverity
    let code: String
    let message: String
    let entity: String
    let entityID: String?
}
