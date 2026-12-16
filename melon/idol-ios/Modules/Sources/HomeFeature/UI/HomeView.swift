import DesignSystem
import SwiftUI

/// Экран главной. Получает готовое хранилище и только отображает состояние;
/// каждое действие пользователя — событие в `store.send`.
public struct HomeView: View {
    private let store: HomeStore

    public init(store: HomeStore) {
        self.store = store
    }

    public var body: some View {
        content
            .task { store.send(.onAppear) }
    }

    @ViewBuilder
    private var content: some View {
        switch store.state.phase {
        case .loading:
            LoadingStateView()
        case .failed(let message):
            ErrorStateView(title: "Витрина недоступна", message: message) {
                store.send(.retryTapped)
            }
        case .loaded(let feed):
            HomeFeedView(feed: feed, state: store.state, send: { store.send($0) })
                .refreshable { await store.send(.refreshPulled)?.value }
        }
    }
}

struct HomeFeedView: View {
    let feed: HomeFeed
    let state: HomeState
    let send: (HomeEvent) -> Void

    var body: some View {
        GeometryReader { geometry in
            let statusBarHeight = geometry.safeAreaInsets.top
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(feed.sections.enumerated()), id: \.offset) { _, section in
                        sectionView(section, topInset: statusBarHeight)
                    }
                }
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
            // Полоса цвета баннера под статус-баром: белый текст читается при любой прокрутке.
            .overlay(alignment: .top) {
                Color.idolBand.frame(height: statusBarHeight).ignoresSafeArea(edges: .top)
            }
        }
        .background(Color.idolPaper)
    }

    @ViewBuilder
    private func sectionView(_ section: HomeSection, topInset: CGFloat) -> some View {
        switch section {
        case .hero(let banner):
            HeroSection(banner: banner, topInset: topInset, send: send)
        case .audiences(let audiences):
            AudienceSwitch(audiences: audiences, selectedID: state.selectedAudienceID) {
                send(.audienceSelected(id: $0))
            }
        case .categories(let categories):
            CategoryRail(categories: categories) { send(.linkTapped($0.link)) }
        case .productRail(let rail):
            ProductRailView(rail: rail, favorites: state.favorites, send: send)
        case .lookbook(let lookbook):
            LookbookSection(lookbook: lookbook, send: send)
        case .tiles(let tiles):
            PromoTilesSection(tiles: tiles) { send(.linkTapped($0.link)) }
        case .promoBanner(let banner):
            PromoBannerSection(banner: banner) { send(.linkTapped(banner.link)) }
        case .giftCard(let promo):
            GiftCardSection(promo: promo) { send(.linkTapped(promo.link)) }
        case .subscribe(let offer):
            SubscribeSection(offer: offer) { send(.linkTapped(offer.link)) }
        }
    }
}

extension HomeProduct {
    func cardModel(isFavorite: Bool) -> ProductCardModel {
        ProductCardModel(
            id: id,
            imageURL: imageURL,
            name: name,
            price: price,
            oldPrice: oldPrice,
            discountPercent: discountPercent,
            tag: tag,
            isFavorite: isFavorite
        )
    }
}
