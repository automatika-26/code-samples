import Foundation
import HomeFeature
import Observation
import ProductFeature

enum AppRoute: Hashable {
    case product(id: String)
    case section(title: String)
}

enum AppTab: String, CaseIterable, Identifiable {
    case home, catalog, favorites, cart, profile

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: "Главная"
        case .catalog: "Каталог"
        case .favorites: "Избранное"
        case .cart: "Корзина"
        case .profile: "Профиль"
        }
    }

    var icon: String {
        switch self {
        case .home: "house"
        case .catalog: "square.grid.2x2"
        case .favorites: "heart"
        case .cart: "bag"
        case .profile: "person"
        }
    }
}

/// Навигация приложения. Реализует порты маршрутизации обеих фич:
/// фичи просят «открой товар», а как это выглядит — решает только приложение.
@MainActor
@Observable
final class AppRouter: HomeRouting, ProductRouting {
    var selectedTab: AppTab = .home
    var path: [AppRoute] = []

    // MARK: HomeRouting

    func open(_ link: HomeLink) {
        switch link {
        case .product(let id): path.append(.product(id: id))
        case .collection(_, let title): path.append(.section(title: title))
        case .search: path.append(.section(title: "Поиск"))
        case .notifications: path.append(.section(title: "Уведомления"))
        }
    }

    // MARK: ProductRouting

    func close() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func openProduct(id: String) {
        path.append(.product(id: id))
    }

    // MARK: Deep links

    /// Открывает ссылку извне: с сайта, из пуша или `xcrun simctl openurl`.
    @discardableResult
    func handle(_ url: URL) -> Bool {
        guard let link = DeepLink(url.absoluteString) else { return false }
        selectedTab = .home
        switch link {
        case .product(let id): path = [.product(id: id)]
        case .collection(_, let title): path = [.section(title: title)]
        }
        return true
    }
}

/// Число вещей в корзине для бейджа таб-бара.
@MainActor
@Observable
final class CartBadge {
    var count = 0
}
