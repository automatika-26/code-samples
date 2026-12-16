import Foundation

/// Ответ `GET /v1/products/{id}`.
public struct ProductDTO: Decodable, Sendable {
    public let id: String
    public let article: String
    public let name: String
    public let url: URL?
    public let labels: [String]
    public let price: Int
    public let oldPrice: Int?
    public let discountPercent: Int?
    public let bonusPoints: Int
    public let images: [URL]
    public let color: String
    public let sizes: [SizeDTO]
    public let fitNote: String
    public let storesCount: Int
    public let delivery: DeliveryDTO
    public let description: String
    public let features: [FeatureDTO]
    public let measurements: MeasurementsDTO
    public let composition: String
    public let care: [String]
    public let info: [InfoDTO]
    public let look: LookDTO?
    public let pairsWith: [ProductCardDTO]
    public let similar: [ProductCardDTO]

    public struct SizeDTO: Decodable, Sendable {
        public let int: String
        public let ru: String
        public let chest: Int
        public let waist: Int
        public let hips: Int
        public let inStock: Bool
    }

    public struct DeliveryDTO: Decodable, Sendable {
        public struct Option: Decodable, Sendable {
            public let kind: String
            public let title: String
            public let eta: String
            /// `0` — бесплатно, иначе «от N ₽».
            public let priceFrom: Int
        }

        public let region: String
        public let options: [Option]
    }

    public struct FeatureDTO: Decodable, Sendable {
        public let icon: String
        public let title: String
    }

    public struct MeasurementsDTO: Decodable, Sendable {
        public struct Row: Decodable, Sendable {
            public let title: String
            public let cm: Int
        }

        public let diagram: URL?
        public let size: String
        public let height: Int
        public let rows: [Row]
    }

    public struct InfoDTO: Decodable, Sendable {
        public let id: String
        public let title: String
        public let body: String
    }

    public struct LookDTO: Decodable, Sendable {
        public let image: URL?
        public let items: [ProductCardDTO]
    }
}
