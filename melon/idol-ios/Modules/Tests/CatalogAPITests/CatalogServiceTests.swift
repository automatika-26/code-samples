import CatalogAPI
import Foundation
import Testing

@Suite("CatalogService")
struct CatalogServiceTests {
    @Test
    func homeFeed_requestsHomeEndpoint() async throws {
        let client = HTTPClientSpy(response: Data(#"{"sections":[]}"#.utf8))
        let sut = CatalogService(client: client, baseURL: URL(string: "https://api.example.test")!)

        _ = try await sut.homeFeed()

        #expect(await client.requests == [URL(string: "https://api.example.test/v1/home")!])
    }

    @Test
    func homeFeed_unknownSectionType_decodesAsUnknown() async throws {
        let json = #"{"sections":[{"type":"stories","items":[]}]}"#
        let sut = CatalogService(client: HTTPClientSpy(response: Data(json.utf8)), baseURL: URL(string: "https://x.test")!)

        let feed = try await sut.homeFeed()

        guard case .unknown(let type) = try #require(feed.sections.first) else {
            Issue.record("Ожидалась неизвестная секция")
            return
        }
        #expect(type == "stories")
    }

    @Test
    func bundledBackend_servesHomeFixture() async throws {
        let sut = CatalogService(client: BundledHTTPClient(), baseURL: BundledHTTPClient.catalogBaseURL)

        let feed = try await sut.homeFeed()

        #expect(feed.sections.count == 10)
        #expect(feed.sections.allSatisfy { if case .unknown = $0 { false } else { true } })
    }

    @Test
    func bundledBackend_servesArgentFixture() async throws {
        let sut = CatalogService(client: BundledHTTPClient(), baseURL: BundledHTTPClient.catalogBaseURL)

        let product = try await sut.product(id: "ID6421148703")

        #expect(product.name == "Платье Argent из вискозы")
        #expect(product.price == 16990)
        #expect(product.images.count == 8)
        #expect(product.sizes.map(\.int) == ["XS", "S", "M", "L", "XL"])
    }

    @Test
    func bundledBackend_missingProduct_throwsNotFound() async {
        let sut = CatalogService(client: BundledHTTPClient(), baseURL: BundledHTTPClient.catalogBaseURL)

        await #expect(throws: HTTPError.self) {
            try await sut.product(id: "ID0000000000")
        }
    }

    @Test
    func bundledBackend_servesEveryMediaReferencedByFixtures() async throws {
        let client = BundledHTTPClient()
        let base = BundledHTTPClient.catalogBaseURL
        let fixtures = [
            try await client.data(from: base.appending(path: "v1/home")),
            try await client.data(from: base.appending(path: "v1/products/ID6421148703")),
        ]
        let urls = fixtures
            .flatMap { String(decoding: $0, as: UTF8.self).matches(of: /bundle:\/\/media\/[\w\-]+\.jpg/) }
            .compactMap { URL(string: String($0.output)) }

        #expect(urls.count > 20)
        for url in Set(urls) {
            #expect(try await !client.data(from: url).isEmpty, "Нет файла для \(url)")
        }
    }
}

actor HTTPClientSpy: HTTPClient {
    private let response: Data
    private(set) var requests: [URL] = []

    init(response: Data) {
        self.response = response
    }

    func data(from url: URL) async throws -> Data {
        requests.append(url)
        return response
    }
}
