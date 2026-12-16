import CatalogAPI
import HomeFeature

/// Адаптер: `CatalogService` (формат API) → порт главной `HomeFeedLoading` (модель экрана).
struct HomeFeedLoaderAdapter: HomeFeedLoading {
    let service: CatalogService

    func loadFeed() async throws -> HomeFeed {
        HomeFeedMapper.map(try await service.homeFeed())
    }
}

enum HomeFeedMapper {
    struct InvalidLink: Error {}

    /// Секции с неизвестным типом или битыми данными пропускаются:
    /// одна ошибка в выдаче не должна ломать всю главную.
    static func map(_ dto: HomeFeedDTO) -> HomeFeed {
        HomeFeed(sections: dto.sections.compactMap { try? section($0) })
    }

    private static func section(_ dto: HomeFeedDTO.SectionDTO) throws -> HomeSection? {
        switch dto {
        case .hero(let hero):
            return .hero(HeroBanner(
                imageURL: hero.image,
                title: hero.title,
                subtitle: hero.subtitle,
                actionTitle: hero.action,
                link: try link(hero.link),
                position: hero.position,
                total: hero.total
            ))
        case .audiences(let audiences):
            return .audiences(audiences.items.map { Audience(id: $0.id, title: $0.title) })
        case .categories(let categories):
            return .categories(try categories.items.map {
                HomeCategory(id: $0.id, title: $0.title, imageURL: $0.image, isSale: $0.isSale ?? false, link: try link($0.link))
            })
        case .productRail(let rail):
            return .productRail(ProductRailSection(
                id: rail.id,
                title: rail.title,
                subtitle: rail.subtitle,
                products: rail.products.map(product),
                allLink: try rail.link.map(link)
            ))
        case .lookbook(let lookbook):
            let products = lookbook.products.map(product)
            guard let featured = products.first(where: { $0.id == lookbook.featuredProductId }) else { return nil }
            return .lookbook(Lookbook(
                overline: lookbook.overline,
                title: lookbook.title,
                subtitle: lookbook.subtitle,
                imageURL: lookbook.image,
                featured: featured,
                shootTitle: lookbook.shootTitle,
                products: products
            ))
        case .tiles(let tiles):
            return .tiles(try tiles.items.map {
                PromoTile(id: $0.id, title: $0.title, subtitle: $0.subtitle, imageURL: $0.image, link: try link($0.link))
            })
        case .banner(let banner):
            return .promoBanner(PromoBanner(
                id: banner.id,
                overline: banner.overline,
                title: banner.title,
                actionTitle: banner.action,
                imageURL: banner.image,
                link: try link(banner.link)
            ))
        case .giftCard(let card):
            return .giftCard(GiftCardPromo(
                overline: card.overline,
                title: card.title,
                actionTitle: card.action,
                imageURL: card.image,
                link: try link(card.link)
            ))
        case .subscribe(let offer):
            return .subscribe(SubscribeOffer(
                headline: offer.headline,
                text: offer.text,
                actionTitle: offer.action,
                link: try link(offer.link)
            ))
        case .unknown:
            return nil
        }
    }

    static func product(_ dto: ProductCardDTO) -> HomeProduct {
        HomeProduct(
            id: dto.id,
            name: dto.name,
            imageURL: dto.image,
            price: dto.price,
            oldPrice: dto.oldPrice,
            discountPercent: dto.discountPercent,
            tag: dto.label
        )
    }

    private static func link(_ string: String) throws -> HomeLink {
        switch DeepLink(string) {
        case .product(let id): .product(id: id)
        case .collection(let id, let title): .collection(id: id, title: title)
        case nil: throw InvalidLink()
        }
    }
}
