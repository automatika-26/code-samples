import CatalogAPI
import Foundation
import os

/// Декоратор: пишет в системный лог каждый запрос, его длительность и ошибку.
struct LoggingHTTPClient: HTTPClient {
    let decoratee: any HTTPClient
    let logger: Logger

    func data(from url: URL) async throws -> Data {
        let clock = ContinuousClock()
        let start = clock.now
        do {
            let data = try await decoratee.data(from: url)
            logger.debug("GET \(url.absoluteString, privacy: .public) — \(data.count) B, \(clock.now - start)")
            return data
        } catch {
            logger.error("GET \(url.absoluteString, privacy: .public) — \(error.localizedDescription, privacy: .public)")
            throw error
        }
    }
}
