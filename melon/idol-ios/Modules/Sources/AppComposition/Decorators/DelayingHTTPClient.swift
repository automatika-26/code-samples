import CatalogAPI
import Foundation

/// Декоратор: добавляет сетевую задержку к любому клиенту. В демо делает
/// заметными состояния загрузки, не трогая ни клиент, ни экраны.
struct DelayingHTTPClient: HTTPClient {
    let decoratee: any HTTPClient
    let delay: Duration

    func data(from url: URL) async throws -> Data {
        try await Task.sleep(for: delay)
        return try await decoratee.data(from: url)
    }
}
