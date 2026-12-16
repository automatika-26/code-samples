import Arch
import Cart
import CatalogAPI
import DesignSystem
import HomeFeature
import os
import ProductFeature
import SwiftUI

/// Настройки сборки приложения.
public struct AppEnvironment: Sendable {
    /// Задержка демо-бэкенда, чтобы были видны состояния загрузки.
    public var networkDelay: Duration
    /// Писать в лог события и эффекты экранов.
    public var logsStateChanges: Bool

    public init(networkDelay: Duration, logsStateChanges: Bool) {
        self.networkDelay = networkDelay
        self.logsStateChanges = logsStateChanges
    }

    public static let demo = AppEnvironment(networkDelay: .milliseconds(450), logsStateChanges: true)
}

/// Composition root — единственное место, где создаются конкретные типы
/// и модули соединяются адаптерами. Фичи получают только свои порты.
@MainActor
public final class AppComposition {
    private let environment: AppEnvironment
    private let router = AppRouter()
    private let badge = CartBadge()
    private let catalog: CatalogService
    private let imageLoader: any ImageLoading
    private let cart: any CartStoring
    private let logger = Logger(subsystem: "ru.idol.demo", category: "app")

    public init(environment: AppEnvironment = .demo) {
        IdolFonts.register()
        self.environment = environment

        let bundled = BundledHTTPClient()
        catalog = CatalogService(
            client: LoggingHTTPClient(
                decoratee: DelayingHTTPClient(decoratee: bundled, delay: environment.networkDelay),
                logger: Logger(subsystem: "ru.idol.demo", category: "network")
            ),
            baseURL: BundledHTTPClient.catalogBaseURL
        )
        imageLoader = CachingImageLoader(decoratee: HTTPImageLoader(client: bundled))
        cart = InMemoryCart()
    }

    public func makeRootView() -> some View {
        RootView(
            router: router,
            badge: badge,
            homeStore: makeHomeStore(),
            makeProductStore: { [unowned self] in makeProductStore(id: $0) }
        )
        .environment(\.imageLoader, imageLoader)
        .tint(.idolInk)
    }

    /// Открывает диплинк `idol://…`. Возвращает `false`, если ссылка не распознана.
    @discardableResult
    public func open(_ url: URL) -> Bool {
        router.handle(url)
    }

    func makeHomeStore() -> HomeStore {
        HomeModule.makeStore(
            loader: HomeFeedLoaderAdapter(service: catalog),
            router: router,
            decorate: { [environment, logger] reducer in
                guard environment.logsStateChanges else { return reducer }
                return reducer.logged(as: "Home", log: { logger.debug("\($0, privacy: .public)") })
            }
        )
    }

    func makeProductStore(id: String) -> ProductStore {
        ProductModule.makeStore(
            productID: id,
            loader: ProductLoaderAdapter(service: catalog),
            cart: CartAdapter(cart: cart, onCountChange: { [badge] in badge.count = $0 }),
            router: router,
            decorate: { [environment, logger] reducer in
                guard environment.logsStateChanges else { return reducer }
                return reducer.logged(as: "Product \(id)", log: { logger.debug("\($0, privacy: .public)") })
            }
        )
    }
}
