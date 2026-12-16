import Foundation

/// Лента главной — упорядоченный список секций. Порядок и состав задаёт
/// бэкенд, экран лишь рисует каждую секцию: новая секция — новый case,
/// существующие не меняются.
public struct HomeFeed: Equatable, Sendable {
    public var sections: [HomeSection]

    public init(sections: [HomeSection]) {
        self.sections = sections
    }
}

public enum HomeSection: Equatable, Sendable {
    case hero(HeroBanner)
    case audiences([Audience])
    case categories([HomeCategory])
    case productRail(ProductRailSection)
    case lookbook(Lookbook)
    case tiles([PromoTile])
    case promoBanner(PromoBanner)
    case giftCard(GiftCardPromo)
    case subscribe(SubscribeOffer)
}

/// Куда ведёт нажатие. Главная не знает, как устроены другие экраны.
public enum HomeLink: Hashable, Sendable {
    case product(id: String)
    case collection(id: String, title: String)
    case search
    case notifications
}

public struct HomeProduct: Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let imageURL: URL?
    public let price: Int
    public let oldPrice: Int?
    public let discountPercent: Int?
    public let tag: String?

    public init(id: String, name: String, imageURL: URL?, price: Int, oldPrice: Int?, discountPercent: Int?, tag: String?) {
        self.id = id
        self.name = name
        self.imageURL = imageURL
        self.price = price
        self.oldPrice = oldPrice
        self.discountPercent = discountPercent
        self.tag = tag
    }
}

public struct HeroBanner: Equatable, Sendable {
    public let imageURL: URL?
    public let title: String
    public let subtitle: String
    public let actionTitle: String
    public let link: HomeLink
    public let position: Int
    public let total: Int

    public init(imageURL: URL?, title: String, subtitle: String, actionTitle: String, link: HomeLink, position: Int, total: Int) {
        self.imageURL = imageURL
        self.title = title
        self.subtitle = subtitle
        self.actionTitle = actionTitle
        self.link = link
        self.position = position
        self.total = total
    }
}

public struct Audience: Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String

    public init(id: String, title: String) {
        self.id = id
        self.title = title
    }
}

public struct HomeCategory: Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let imageURL: URL?
    public let isSale: Bool

    public let link: HomeLink

    public init(id: String, title: String, imageURL: URL?, isSale: Bool, link: HomeLink) {
        self.id = id
        self.title = title
        self.imageURL = imageURL
        self.isSale = isSale
        self.link = link
    }
}

public struct ProductRailSection: Equatable, Sendable {
    public let id: String
    public let title: String?
    public let subtitle: String?
    public let products: [HomeProduct]
    /// Ссылка «ВСЕ» в заголовке; у ленты без заголовка её нет.
    public let allLink: HomeLink?

    public init(id: String, title: String?, subtitle: String?, products: [HomeProduct], allLink: HomeLink?) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.products = products
        self.allLink = allLink
    }
}

public struct Lookbook: Equatable, Sendable {
    public let overline: String
    public let title: String
    public let subtitle: String
    public let imageURL: URL?
    public let featured: HomeProduct
    public let shootTitle: String
    public let products: [HomeProduct]

    public init(overline: String, title: String, subtitle: String, imageURL: URL?, featured: HomeProduct, shootTitle: String, products: [HomeProduct]) {
        self.overline = overline
        self.title = title
        self.subtitle = subtitle
        self.imageURL = imageURL
        self.featured = featured
        self.shootTitle = shootTitle
        self.products = products
    }
}

public struct PromoTile: Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let imageURL: URL?

    public let link: HomeLink

    public init(id: String, title: String, subtitle: String, imageURL: URL?, link: HomeLink) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.imageURL = imageURL
        self.link = link
    }
}

public struct PromoBanner: Equatable, Sendable {
    public let id: String
    public let overline: String
    public let title: String
    public let actionTitle: String
    public let imageURL: URL?

    public let link: HomeLink

    public init(id: String, overline: String, title: String, actionTitle: String, imageURL: URL?, link: HomeLink) {
        self.id = id
        self.overline = overline
        self.title = title
        self.actionTitle = actionTitle
        self.imageURL = imageURL
        self.link = link
    }
}

public struct GiftCardPromo: Equatable, Sendable {
    public let overline: String
    public let title: String
    public let actionTitle: String
    public let imageURL: URL?

    public let link: HomeLink

    public init(overline: String, title: String, actionTitle: String, imageURL: URL?, link: HomeLink) {
        self.overline = overline
        self.title = title
        self.actionTitle = actionTitle
        self.imageURL = imageURL
        self.link = link
    }
}

public struct SubscribeOffer: Equatable, Sendable {
    public let headline: String
    public let text: String
    public let actionTitle: String

    public let link: HomeLink

    public init(headline: String, text: String, actionTitle: String, link: HomeLink) {
        self.headline = headline
        self.text = text
        self.actionTitle = actionTitle
        self.link = link
    }
}
