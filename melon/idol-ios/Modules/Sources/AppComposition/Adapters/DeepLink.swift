import Foundation

/// Разбор ссылок из выдачи каталога: `idol://product/{id}`, `idol://collection/{id}?title=…`.
enum DeepLink: Equatable {
    case product(id: String)
    case collection(id: String, title: String)

    init?(_ string: String) {
        guard
            let url = URL(string: string),
            url.scheme == "idol",
            let host = url.host(),
            let id = url.pathComponents.dropFirst().first
        else { return nil }

        switch host {
        case "product":
            self = .product(id: id)
        case "collection":
            let title = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first { $0.name == "title" }?.value
            self = .collection(id: id, title: title ?? id)
        default:
            return nil
        }
    }
}
