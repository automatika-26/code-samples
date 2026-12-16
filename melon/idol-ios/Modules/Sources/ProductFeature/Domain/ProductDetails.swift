import Foundation

/// Карточка товара так, как её видит экран. Модель своя у фичи:
/// формат API может меняться, экран — нет.
public struct ProductDetails: Equatable, Sendable {
    public let id: String
    public let article: String
    public let name: String
    public let shareURL: URL?
    public let isNew: Bool
    public let price: Int
    public let oldPrice: Int?
    public let discountPercent: Int?
    public let bonusPoints: Int
    public let gallery: [URL]
    public let colorName: String
    public let sizes: [SizeOption]
    public let fitNote: String
    public let storesCount: Int
    public let delivery: Delivery
    public let description: String
    public let features: [Feature]
    public let measurements: Measurements
    public let composition: String
    public let care: [String]
    public let infoSections: [InfoSection]
    public let wholeLook: WholeLook?
    public let pairsWith: [ProductSummary]
    public let similar: [ProductSummary]

    public init(
        id: String, article: String, name: String, shareURL: URL?, isNew: Bool,
        price: Int, oldPrice: Int?, discountPercent: Int?, bonusPoints: Int,
        gallery: [URL], colorName: String, sizes: [SizeOption], fitNote: String,
        storesCount: Int, delivery: Delivery, description: String, features: [Feature],
        measurements: Measurements, composition: String, care: [String],
        infoSections: [InfoSection], wholeLook: WholeLook?,
        pairsWith: [ProductSummary], similar: [ProductSummary]
    ) {
        self.id = id
        self.article = article
        self.name = name
        self.shareURL = shareURL
        self.isNew = isNew
        self.price = price
        self.oldPrice = oldPrice
        self.discountPercent = discountPercent
        self.bonusPoints = bonusPoints
        self.gallery = gallery
        self.colorName = colorName
        self.sizes = sizes
        self.fitNote = fitNote
        self.storesCount = storesCount
        self.delivery = delivery
        self.description = description
        self.features = features
        self.measurements = measurements
        self.composition = composition
        self.care = care
        self.infoSections = infoSections
        self.wholeLook = wholeLook
        self.pairsWith = pairsWith
        self.similar = similar
    }
}

public struct SizeOption: Equatable, Identifiable, Sendable {
    /// Международное обозначение: XS, S, M…
    public let id: String
    public let ru: String
    public let chest: Int
    public let waist: Int
    public let hips: Int
    public let isAvailable: Bool

    public init(id: String, ru: String, chest: Int, waist: Int, hips: Int, isAvailable: Bool) {
        self.id = id
        self.ru = ru
        self.chest = chest
        self.waist = waist
        self.hips = hips
        self.isAvailable = isAvailable
    }
}

public struct Delivery: Equatable, Sendable {
    public let region: String
    public let options: [DeliveryOption]

    public init(region: String, options: [DeliveryOption]) {
        self.region = region
        self.options = options
    }
}

public struct DeliveryOption: Equatable, Identifiable, Sendable {
    public enum Kind: Equatable, Sendable {
        case courier, express, pickupPoint, store
    }

    public enum Cost: Equatable, Sendable {
        case free
        case from(Int)
    }

    public var id: String { title }
    public let kind: Kind
    public let title: String
    public let eta: String
    public let cost: Cost

    public init(kind: Kind, title: String, eta: String, cost: Cost) {
        self.kind = kind
        self.title = title
        self.eta = eta
        self.cost = cost
    }
}

public struct Feature: Equatable, Identifiable, Sendable {
    public enum Icon: Equatable, Sendable {
        case fabric, collar, zipper
    }

    public var id: String { title }
    public let icon: Icon
    public let title: String

    public init(icon: Icon, title: String) {
        self.icon = icon
        self.title = title
    }
}

public struct Measurements: Equatable, Sendable {
    public struct Row: Equatable, Identifiable, Sendable {
        public var id: Int { number }
        public let number: Int
        public let title: String
        public let centimeters: Int

        public init(number: Int, title: String, centimeters: Int) {
            self.number = number
            self.title = title
            self.centimeters = centimeters
        }
    }

    public let diagramURL: URL?
    public let sizeID: String
    public let modelHeight: Int
    public let rows: [Row]

    public init(diagramURL: URL?, sizeID: String, modelHeight: Int, rows: [Row]) {
        self.diagramURL = diagramURL
        self.sizeID = sizeID
        self.modelHeight = modelHeight
        self.rows = rows
    }
}

public struct InfoSection: Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let body: String

    public init(id: String, title: String, body: String) {
        self.id = id
        self.title = title
        self.body = body
    }
}

public struct WholeLook: Equatable, Sendable {
    public let photoURL: URL?
    public let items: [ProductSummary]

    public init(photoURL: URL?, items: [ProductSummary]) {
        self.photoURL = photoURL
        self.items = items
    }

    public var total: Int { items.reduce(0) { $0 + $1.price } }
}

public struct ProductSummary: Equatable, Identifiable, Sendable {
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

public extension ProductDetails {
    /// «XS и XL закончились — сообщим, когда появятся».
    var soldOutHint: String? {
        let soldOut = sizes.filter { !$0.isAvailable }.map(\.id)
        guard let last = soldOut.last else { return nil }
        let list = soldOut.count == 1 ? last : soldOut.dropLast().joined(separator: ", ") + " и " + last
        let verb = soldOut.count == 1 ? "закончился" : "закончились"
        return "\(list) \(verb) — сообщим, когда появятся"
    }

    func size(_ id: String?) -> SizeOption? {
        sizes.first { $0.id == id }
    }
}
