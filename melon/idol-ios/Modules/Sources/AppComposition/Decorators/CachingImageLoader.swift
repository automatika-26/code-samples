import DesignSystem
import UIKit

/// Декоратор кэша для любого `ImageLoading`: повторный запрос того же адреса
/// не идёт в сеть, а одновременные запросы ждут одну загрузку.
actor CachingImageLoader: ImageLoading {
    private let decoratee: any ImageLoading
    private let cache = NSCache<NSURL, UIImage>()
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    init(decoratee: any ImageLoading, countLimit: Int = 120) {
        self.decoratee = decoratee
        cache.countLimit = countLimit
    }

    func image(for url: URL) async throws -> UIImage {
        if let cached = cache.object(forKey: url as NSURL) { return cached }
        if let task = inFlight[url] { return try await task.value }

        let task = Task { [decoratee] in try await decoratee.image(for: url) }
        inFlight[url] = task
        defer { inFlight[url] = nil }

        let image = try await task.value
        cache.setObject(image, forKey: url as NSURL)
        return image
    }
}
