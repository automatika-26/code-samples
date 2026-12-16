import Foundation

/// Эндпоинты каталога поверх любого `HTTPClient`.
public struct CatalogService: Sendable {
    private let client: any HTTPClient
    private let baseURL: URL
    private let decoder: JSONDecoder

    public init(client: any HTTPClient, baseURL: URL) {
        self.client = client
        self.baseURL = baseURL
        self.decoder = JSONDecoder()
    }

    public func homeFeed() async throws -> HomeFeedDTO {
        try await get("v1/home")
    }

    public func product(id: String) async throws -> ProductDTO {
        try await get("v1/products/\(id)")
    }

    private func get<T: Decodable>(_ path: String) async throws -> T {
        let data = try await client.data(from: baseURL.appending(path: path))
        return try decoder.decode(T.self, from: data)
    }
}
