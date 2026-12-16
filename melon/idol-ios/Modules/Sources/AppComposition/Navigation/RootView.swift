import DesignSystem
import HomeFeature
import ProductFeature
import SwiftUI

/// Корневой экран: вкладки, стек навигации главной и плавающий таб-бар.
struct RootView: View {
    @Bindable var router: AppRouter
    let badge: CartBadge
    @State var homeStore: HomeStore
    let makeProductStore: @MainActor (String) -> ProductStore

    var body: some View {
        Group {
            switch router.selectedTab {
            case .home:
                NavigationStack(path: $router.path) {
                    HomeView(store: homeStore)
                        .toolbar(.hidden, for: .navigationBar)
                        .navigationDestination(for: AppRoute.self, destination: destination)
                }
            case let tab:
                NavigationStack { SectionPlaceholder(title: tab.title) }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if router.path.isEmpty || router.selectedTab != .home {
                FloatingTabBar(selected: $router.selectedTab, cartCount: badge.count)
            }
        }
        .onOpenURL { router.handle($0) }
    }

    @ViewBuilder
    private func destination(_ route: AppRoute) -> some View {
        switch route {
        case .product(let id):
            ProductScreen(store: makeProductStore(id))
        case .section(let title):
            SectionPlaceholder(title: title)
        }
    }
}

/// Держит хранилище экрана товара, пока экран в стеке.
private struct ProductScreen: View {
    @State private var store: ProductStore

    init(store: @autoclosure () -> ProductStore) {
        _store = State(initialValue: store())
    }

    var body: some View {
        ProductView(store: store)
    }
}

/// Экран для разделов, которых ещё нет в демо.
struct SectionPlaceholder: View {
    let title: String

    var body: some View {
        VStack(spacing: 14) {
            IdolLogo().frame(height: 20)
            Text(title).textRole(.section)
            Text("Раздел появится в следующей версии демо")
                .textRole(.caption)
                .foregroundStyle(Color.idolMuted)
        }
        .foregroundStyle(Color.idolInk)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.idolPaper)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.idolInk, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
