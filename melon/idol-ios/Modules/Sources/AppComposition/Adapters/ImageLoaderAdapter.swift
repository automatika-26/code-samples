import CatalogAPI
import DesignSystem
import UIKit

/// Адаптер: транспорт каталога `HTTPClient` → порт дизайн-системы `ImageLoading`.
/// Декодирует картинку под размер экрана вне главного потока.
struct HTTPImageLoader: ImageLoading {
    struct UndecodableImage: Error {}

    let client: any HTTPClient

    func image(for url: URL) async throws -> UIImage {
        let data = try await client.data(from: url)
        guard let image = UIImage(data: data) else { throw UndecodableImage() }
        return await image.byPreparingForDisplay() ?? image
    }
}
