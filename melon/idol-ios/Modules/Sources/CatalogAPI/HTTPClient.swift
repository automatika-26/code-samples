import Foundation

/// Транспорт каталога. Модуль владеет этим протоколом и не знает,
/// кто его реализует: настоящая сеть, демо-бандл или тестовая заглушка.
public protocol HTTPClient: Sendable {
    func data(from url: URL) async throws -> Data
}

public enum HTTPError: Error, Equatable {
    case notFound(URL)
    case status(Int, URL)
}

/// Реальная сеть через `URLSession`.
public struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    public init(session: URLSession) {
        self.session = session
    }

    public func data(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse else { return data }
        switch http.statusCode {
        case 200..<300: return data
        case 404: throw HTTPError.notFound(url)
        default: throw HTTPError.status(http.statusCode, url)
        }
    }
}

/// Демо-бэкенд: отдаёт JSON и фотографии из ресурсов модуля.
///
/// Адреса вида `bundle://catalog/v1/home` и `bundle://media/argent-01.jpg`
/// отображаются на `Fixtures/v1/home.json` и `Media/argent-01.jpg`.
public struct BundledHTTPClient: HTTPClient {
    public static let catalogBaseURL = URL(string: "bundle://catalog")!

    private let bundle: Bundle

    public init() {
        self.bundle = .module
    }

    public func data(from url: URL) async throws -> Data {
        guard let file = resource(for: url) else { throw HTTPError.notFound(url) }
        return try Data(contentsOf: file, options: .mappedIfSafe)
    }

    private func resource(for url: URL) -> URL? {
        guard url.scheme == "bundle", let host = url.host() else { return nil }
        let path = url.path(percentEncoded: false)
        let relative: String
        switch host {
        case "catalog": relative = "Fixtures" + path + ".json"
        case "media": relative = "Media" + path
        default: return nil
        }
        guard let root = bundle.resourceURL else { return nil }
        let file = root.appending(path: relative)
        return FileManager.default.fileExists(atPath: file.path(percentEncoded: false)) ? file : nil
    }
}
