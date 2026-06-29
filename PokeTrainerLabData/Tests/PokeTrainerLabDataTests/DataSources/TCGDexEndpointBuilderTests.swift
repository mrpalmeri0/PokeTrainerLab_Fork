import XCTest
import PokeTrainerLabDomain
@testable import PokeTrainerLabData

final class TCGDexEndpointBuilderTests: XCTestCase {
    private let english = CardLanguage.english

    func test_setsListURL_doesNotApplyPocketFilter() throws {
        let builder = TCGDexEndpointBuilder(baseURL: try XCTUnwrap(URL(string: "https://api.tcgdex.net/v2")))

        let url = try XCTUnwrap(builder.setsListURL(language: english))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

        XCTAssertEqual(components.path, "/v2/en/sets")
        XCTAssertNil(components.queryItems)
    }

    func test_seriesListURL_excludesPocketSets() throws {
        let builder = TCGDexEndpointBuilder(baseURL: try XCTUnwrap(URL(string: "https://api.tcgdex.net/v2")))

        let url = try XCTUnwrap(builder.seriesListURL(language: english))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

        XCTAssertEqual(components.path, "/v2/en/series")
        XCTAssertEqual(components.queryItems, [URLQueryItem(name: "id", value: "not:tcgp")])
    }

    func test_seriesDetailURL_buildsSeriesDetailPath() throws {
        let builder = TCGDexEndpointBuilder(baseURL: try XCTUnwrap(URL(string: "https://api.tcgdex.net/v2")))

        let url = try XCTUnwrap(builder.seriesDetailURL(language: english, seriesID: "me"))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))

        XCTAssertEqual(components.path, "/v2/en/series/me")
        XCTAssertNil(components.queryItems)
    }

    func test_fetchSeries_usesFilteredSeriesListThenSeriesDetail() async throws {
        let httpClient = TCGDexHTTPSpy(responses: [
            "/v2/en/series?id=not:tcgp": #"[{"id":"sv","name":"Scarlet & Violet"}]"#,
            "/v2/en/series/sv": Self.seriesDetailJSON
        ])
        let dataSource = TCGDexCardDataSource(httpClient: httpClient)

        let series = try await dataSource.fetchSeries(language: english)

        XCTAssertEqual(series.first?.id, "sv")
        XCTAssertEqual(series.first?.numberOfSet, 1)
        XCTAssertEqual(httpClient.requestedURLs.map(\.pathAndQuery), ["/v2/en/series?id=not:tcgp", "/v2/en/series/sv"])
    }

    func test_syncMetadata_usesHierarchicalSeriesSetsAndDoesNotPersistPocketSets() async throws {
        let httpClient = TCGDexHTTPSpy(responses: [
            "/v2/en/series?id=not:tcgp": #"[{"id":"sv","name":"Scarlet & Violet"}]"#,
            "/v2/en/series/sv": Self.seriesDetailJSON,
            "/v2/en/sets/sv01": Self.setDetailJSON
        ])
        let database = try AppDatabase.inMemory()
        let dataSource = TCGDexCardDataSource(httpClient: httpClient)
        let orchestrator = SyncOrchestrator(dataSource: dataSource, database: database)

        let result = await orchestrator.syncMetadata(languages: [english])
        let series = try await database.seriesRepository.all()
        let sets = try await database.cardSetRepository.sets(language: english)

        XCTAssertFalse(result.hasFailures)
        XCTAssertEqual(series.map(\.id), ["sv"])
        XCTAssertEqual(sets.map(\.seriesID), ["sv"])
        XCTAssertFalse(sets.contains { $0.seriesID == "tcgp" })
        XCTAssertFalse(httpClient.requestedURLs.map(\.pathAndQuery).contains("/v2/en/sets"))
    }

    private static let seriesDetailJSON = """
    { "id":"sv", "name":"Scarlet & Violet",
      "sets":[{"id":"sv01","name":"Scarlet & Violet","cardCount":{"total":198}}] }
    """

    private static let setDetailJSON = """
    { "id":"sv01", "name":"Scarlet & Violet", "abbreviation":{"official":"SVI"},
      "cardCount":{"total":198,"official":198}, "serie":{"id":"sv","name":"Scarlet & Violet"} }
    """
}

private final class TCGDexHTTPSpy: HTTPDataClient, @unchecked Sendable {
    private let responses: [String: String]
    private let lock = NSLock()
    private var urls: [URL] = []

    init(responses: [String: String]) {
        self.responses = responses
    }

    var requestedURLs: [URL] {
        lock.withLock { urls }
    }

    func data(from url: URL) async throws -> Data {
        lock.withLock { urls.append(url) }
        guard let response = responses[url.pathAndQuery],
              let data = response.data(using: .utf8)
        else {
            throw CardDataSourceError.malformedResponse(detail: "Missing stub for \(url.pathAndQuery)")
        }
        return data
    }
}

private extension NSLock {
    func withLock<T>(_ body: () throws -> T) rethrows -> T {
        lock()
        defer { unlock() }
        return try body()
    }
}

private extension URL {
    var pathAndQuery: String {
        var value = path
        if let query { value += "?\(query)" }
        return value
    }
}
