import Foundation

enum CLIExitCode: Int32 {
    case success = 0
    case validationFailed = 1
    case usageError = 2
    case runtimeError = 3
}
