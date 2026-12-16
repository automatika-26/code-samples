import DesignSystem
import SwiftUI

/// «НОВИНКИ» и другие подборки: заголовок со ссылкой «ВСЕ» и лента карточек.
struct ProductRailView: View {
    let rail: ProductRailSection
    let favorites: Set<String>
    let send: (HomeEvent) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let title = rail.title {
                SectionHeader(
                    title,
                    subtitle: rail.subtitle,
                    actionTitle: rail.allLink == nil ? nil : "Все",
                    action: rail.allLink.map { link in { send(.linkTapped(link)) } }
                )
            }
            ProductRail(
                rail.products.map { $0.cardModel(isFavorite: favorites.contains($0.id)) },
                onTap: { send(.linkTapped(.product(id: $0))) },
                onFavorite: { send(.favoriteToggled(productID: $0)) }
            )
        }
        .padding(.vertical, rail.title == nil ? 24 : Spacing.section)
    }
}
