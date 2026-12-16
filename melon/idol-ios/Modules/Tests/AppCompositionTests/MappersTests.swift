@testable import AppComposition
import CatalogAPI
import Foundation
import HomeFeature
import ProductFeature
import Testing

@Suite("DeepLink")
struct DeepLinkTests {
    @Test(arguments: [
        ("idol://product/ID6421148703", DeepLink.product(id: "ID6421148703")),
        ("idol://collection/new?title=Новинки", DeepLink.collection(id: "new", title: "Новинки")),
        ("idol://collection/sale", DeepLink.collection(id: "sale", title: "sale")),
    ])
    func parsesSupportedLinks(_ string: String, _ expected: DeepLink) {
        #expect(DeepLink(string) == expected)
    }

    @Test(arguments: ["https://idol.ru/product/1", "idol://unknown/1", "idol://product", "не ссылка"])
    func rejectsUnsupportedLinks(_ string: String) {
        #expect(DeepLink(string) == nil)
    }
}

@Suite("Mappers on demo backend")
struct MappersTests {
    private let service = CatalogService(client: BundledHTTPClient(), baseURL: BundledHTTPClient.catalogBaseURL)

    @Test
    func homeFeed_mapsEverySectionOfFixture() async throws {
        let feed = HomeFeedMapper.map(try await service.homeFeed())

        #expect(feed.sections.count == 10)
        guard case .hero(let hero) = feed.sections.first else {
            Issue.record("Первой должна идти главная баннерная секция")
            return
        }
        #expect(hero.link == .collection(id: "sale", title: "Распродажа"))
    }

    @Test
    func homeFeed_skipsSectionWithBrokenLink() throws {
        let json = #"""
        {"sections":[
          {"type":"subscribe","headline":"−10%","text":"","action":"","link":"broken"},
          {"type":"audiences","items":[{"id":"women","title":"Женщинам"}]}
        ]}
        """#
        let dto = try JSONDecoder().decode(HomeFeedDTO.self, from: Data(json.utf8))

        let feed = HomeFeedMapper.map(dto)

        #expect(feed.sections == [.audiences([Audience(id: "women", title: "Женщинам")])])
    }

    @Test
    func product_mapsArgentFixture() async throws {
        let product = try ProductMapper.map(try await service.product(id: "ID6421148703"))

        #expect(product.isNew)
        #expect(product.discountPercent == 35)
        #expect(product.sizes.filter(\.isAvailable).map(\.id) == ["S", "M", "L"])
        #expect(product.delivery.options.map(\.cost) == [.free, .from(1500), .free, .free])
        #expect(product.measurements.rows.map(\.number) == [1, 2, 3, 4, 5])
        #expect(product.wholeLook?.total == 29980)
        #expect(product.features.count == 3)
    }
}
