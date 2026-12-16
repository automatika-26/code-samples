import CatalogAPI
import ProductFeature

/// Адаптер: `CatalogService` → порт экрана товара `ProductLoading`.
struct ProductLoaderAdapter: ProductLoading {
    let service: CatalogService

    func loadProduct(id: String) async throws -> ProductDetails {
        try ProductMapper.map(try await service.product(id: id))
    }
}

enum ProductMapper {
    struct UnknownValue: Error, Equatable {
        let field: String
        let value: String
    }

    static func map(_ dto: ProductDTO) throws -> ProductDetails {
        ProductDetails(
            id: dto.id,
            article: dto.article,
            name: dto.name,
            shareURL: dto.url,
            isNew: dto.labels.contains("Новинка"),
            price: dto.price,
            oldPrice: dto.oldPrice,
            discountPercent: dto.discountPercent,
            bonusPoints: dto.bonusPoints,
            gallery: dto.images,
            colorName: dto.color,
            sizes: dto.sizes.map {
                SizeOption(id: $0.int, ru: $0.ru, chest: $0.chest, waist: $0.waist, hips: $0.hips, isAvailable: $0.inStock)
            },
            fitNote: dto.fitNote,
            storesCount: dto.storesCount,
            delivery: Delivery(
                region: dto.delivery.region,
                options: try dto.delivery.options.map {
                    DeliveryOption(
                        kind: try deliveryKind($0.kind),
                        title: $0.title,
                        eta: $0.eta,
                        cost: $0.priceFrom == 0 ? .free : .from($0.priceFrom)
                    )
                }
            ),
            description: dto.description,
            // Иконку, которой приложение не знает, проще не показывать, чем падать.
            features: dto.features.compactMap { feature in
                featureIcon(feature.icon).map { Feature(icon: $0, title: feature.title) }
            },
            measurements: Measurements(
                diagramURL: dto.measurements.diagram,
                sizeID: dto.measurements.size,
                modelHeight: dto.measurements.height,
                rows: dto.measurements.rows.enumerated().map {
                    Measurements.Row(number: $0.offset + 1, title: $0.element.title, centimeters: $0.element.cm)
                }
            ),
            composition: dto.composition,
            care: dto.care,
            infoSections: dto.info.map { InfoSection(id: $0.id, title: $0.title, body: $0.body) },
            wholeLook: dto.look.map { WholeLook(photoURL: $0.image, items: $0.items.map(summary)) },
            pairsWith: dto.pairsWith.map(summary),
            similar: dto.similar.map(summary)
        )
    }

    static func summary(_ dto: ProductCardDTO) -> ProductSummary {
        ProductSummary(
            id: dto.id,
            name: dto.name,
            imageURL: dto.image,
            price: dto.price,
            oldPrice: dto.oldPrice,
            discountPercent: dto.discountPercent,
            tag: dto.label
        )
    }

    private static func deliveryKind(_ value: String) throws -> DeliveryOption.Kind {
        switch value {
        case "courier": .courier
        case "express": .express
        case "pickup_point": .pickupPoint
        case "store": .store
        default: throw UnknownValue(field: "delivery.kind", value: value)
        }
    }

    private static func featureIcon(_ value: String) -> Feature.Icon? {
        switch value {
        case "fabric": .fabric
        case "collar": .collar
        case "zipper": .zipper
        default: nil
        }
    }
}
