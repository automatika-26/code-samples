import SwiftUI
import UIKit

/// Абстракция загрузки изображений, которой владеет дизайн-система.
/// Откуда берутся байты — сеть, бандл или кэш — решает composition root.
public protocol ImageLoading: Sendable {
    func image(for url: URL) async throws -> UIImage
}

public extension EnvironmentValues {
    @Entry var imageLoader: any ImageLoading = MissingImageLoader()
}

/// Значение по умолчанию: ничего не грузит, `RemoteImage` показывает плашку.
public struct MissingImageLoader: ImageLoading {
    public struct NotConfigured: Error {}

    public init() {}

    public func image(for url: URL) async throws -> UIImage {
        throw NotConfigured()
    }
}

/// Изображение по адресу. Пока картинка грузится или если её нет,
/// виден фон `mist` — как пустая карточка в каталоге idol.ru.
public struct RemoteImage: View {
    private let url: URL?
    private let contentMode: ContentMode
    private let alignment: Alignment
    private let zoom: CGFloat

    @Environment(\.imageLoader) private var loader
    @State private var loaded: Loaded?

    private struct Loaded: Equatable {
        let url: URL
        let image: UIImage
    }

    /// - Parameter zoom: увеличение для пэкшотов: на фото idol.ru у вещи большие поля.
    public init(_ url: URL?, contentMode: ContentMode = .fill, alignment: Alignment = .center, zoom: CGFloat = 1) {
        self.url = url
        self.contentMode = contentMode
        self.alignment = alignment
        self.zoom = zoom
    }

    public var body: some View {
        Color.idolMist
            .overlay(alignment: alignment) {
                if let loaded, loaded.url == url {
                    Image(uiImage: loaded.image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .scaleEffect(zoom, anchor: .center)
                        .transition(.opacity)
                }
            }
            .clipped()
            .animation(.easeOut(duration: 0.2), value: loaded)
            .task(id: url) { await load() }
            .accessibilityHidden(true)
    }

    private func load() async {
        guard let url, loaded?.url != url else { return }
        if let image = try? await loader.image(for: url), !Task.isCancelled {
            loaded = Loaded(url: url, image: image)
        }
    }
}
