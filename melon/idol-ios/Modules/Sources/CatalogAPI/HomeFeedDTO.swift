import Foundation

/// Ответ `GET /v1/home`. Секции различаются полем `type`;
/// незнакомый тип декодируется в `.unknown`, и старое приложение не падает на новой выдаче.
public struct HomeFeedDTO: Decodable, Sendable {
    public let sections: [SectionDTO]

    public enum SectionDTO: Decodable, Sendable {
        case hero(HeroDTO)
        case audiences(AudiencesDTO)
        case categories(CategoriesDTO)
        case productRail(ProductRailDTO)
        case lookbook(LookbookDTO)
        case tiles(TilesDTO)
        case banner(BannerDTO)
        case giftCard(GiftCardDTO)
        case subscribe(SubscribeDTO)
        case unknown(type: String)

        private enum CodingKeys: String, CodingKey { case type }

        public init(from decoder: Decoder) throws {
            let type = try decoder.container(keyedBy: CodingKeys.self).decode(String.self, forKey: .type)
            switch type {
            case "hero": self = .hero(try HeroDTO(from: decoder))
            case "audiences": self = .audiences(try AudiencesDTO(from: decoder))
            case "categories": self = .categories(try CategoriesDTO(from: decoder))
            case "product_rail": self = .productRail(try ProductRailDTO(from: decoder))
            case "lookbook": self = .lookbook(try LookbookDTO(from: decoder))
            case "tiles": self = .tiles(try TilesDTO(from: decoder))
            case "banner": self = .banner(try BannerDTO(from: decoder))
            case "gift_card": self = .giftCard(try GiftCardDTO(from: decoder))
            case "subscribe": self = .subscribe(try SubscribeDTO(from: decoder))
            default: self = .unknown(type: type)
            }
        }
    }
}

/// Ссылка из выдачи: `idol://product/ID6421148703`, `idol://collection/new?title=…`.
public typealias DeepLinkDTO = String

public struct ProductCardDTO: Decodable, Sendable {
    public let id: String
    public let name: String
    public let image: URL?
    public let price: Int
    public let oldPrice: Int?
    public let discountPercent: Int?
    public let label: String?
}

public struct HeroDTO: Decodable, Sendable {
    public let image: URL?
    public let title: String
    public let subtitle: String
    public let action: String
    public let link: DeepLinkDTO
    public let position: Int
    public let total: Int
}

public struct AudiencesDTO: Decodable, Sendable {
    public struct Item: Decodable, Sendable {
        public let id: String
        public let title: String
    }

    public let items: [Item]
}

public struct CategoriesDTO: Decodable, Sendable {
    public struct Item: Decodable, Sendable {
        public let id: String
        public let title: String
        public let image: URL?
        public let isSale: Bool?
        public let link: DeepLinkDTO
    }

    public let items: [Item]
}

public struct ProductRailDTO: Decodable, Sendable {
    public let id: String
    public let title: String?
    public let subtitle: String?
    public let link: DeepLinkDTO?
    public let products: [ProductCardDTO]
}

public struct LookbookDTO: Decodable, Sendable {
    public let overline: String
    public let title: String
    public let subtitle: String
    public let image: URL?
    public let featuredProductId: String
    public let shootTitle: String
    public let products: [ProductCardDTO]
}

public struct TilesDTO: Decodable, Sendable {
    public struct Item: Decodable, Sendable {
        public let id: String
        public let title: String
        public let subtitle: String
        public let image: URL?
        public let link: DeepLinkDTO
    }

    public let items: [Item]
}

public struct BannerDTO: Decodable, Sendable {
    public let id: String
    public let overline: String
    public let title: String
    public let action: String
    public let image: URL?
    public let link: DeepLinkDTO
}

public struct GiftCardDTO: Decodable, Sendable {
    public let overline: String
    public let title: String
    public let action: String
    public let image: URL?
    public let link: DeepLinkDTO
}

public struct SubscribeDTO: Decodable, Sendable {
    public let headline: String
    public let text: String
    public let action: String
    public let link: DeepLinkDTO
}
