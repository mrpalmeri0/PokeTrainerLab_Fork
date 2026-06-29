import Foundation

public struct RepositoryScore: Codable, Equatable {
    public struct Area: Codable, Equatable {
        public let name: String
        public let score: Int
        public let maximum: Int
    }

    public let total: Int
    public let maximum: Int
    public let label: String
    public let breakdown: [Area]
    public let recommendations: [String]
}
