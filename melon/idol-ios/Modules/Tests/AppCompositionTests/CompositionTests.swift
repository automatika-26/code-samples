@testable import AppComposition
import Cart
import DesignSystem
import Foundation
import ProductFeature
import Testing
import UIKit

@Suite("CachingImageLoader")
struct CachingImageLoaderTests {
    @Test
    func repeatedRequest_hitsDecorateeOnce() async throws {
        let decoratee = ImageLoaderSpy()
        let sut = CachingImageLoader(decoratee: decoratee)
        let url = URL(string: "https://x.test/a.jpg")!

        _ = try await sut.image(for: url)
        _ = try await sut.image(for: url)

        #expect(await decoratee.requests == [url])
    }

    @Test
    func concurrentRequests_shareOneLoad() async throws {
        let decoratee = ImageLoaderSpy(delay: .milliseconds(50))
        let sut = CachingImageLoader(decoratee: decoratee)
        let url = URL(string: "https://x.test/a.jpg")!

        async let first = sut.image(for: url)
        async let second = sut.image(for: url)
        _ = try await (first, second)

        #expect(await decoratee.requests == [url])
    }
}

@Suite("CartAdapter")
struct CartAdapterTests {
    @Test
    @MainActor
    func add_storesLines_andReportsItemCount() async throws {
        let cart = InMemoryCart()
        let counts = CountRecorder()
        let sut = CartAdapter(cart: cart, onCountChange: { counts.values.append($0) })

        try await sut.add([
            CartItem(productID: "ID1", name: "Платье", size: "S", price: 16990),
            CartItem(productID: "ID2", name: "Босоножки", size: nil, price: 12990),
        ])

        #expect(counts.values == [2])
        #expect(await cart.lines().map(\.sku) == ["ID1", "ID2"])
    }
}

@Suite("AppRouter")
@MainActor
struct AppRouterTests {
    @Test
    func openProduct_pushesProduct_andCloseGoesBack() {
        let sut = AppRouter()

        sut.open(.product(id: "ID1"))
        sut.openProduct(id: "ID2")
        sut.close()

        #expect(sut.path == [.product(id: "ID1")])
    }

    @Test
    func handleDeepLink_resetsStackOnHomeTab() {
        let sut = AppRouter()
        sut.selectedTab = .cart
        sut.path = [.section(title: "Поиск")]

        let handled = sut.handle(URL(string: "idol://product/ID6421148703")!)

        #expect(handled)
        #expect(sut.selectedTab == .home)
        #expect(sut.path == [.product(id: "ID6421148703")])
    }
}

actor ImageLoaderSpy: ImageLoading {
    private let delay: Duration
    private(set) var requests: [URL] = []

    init(delay: Duration = .zero) {
        self.delay = delay
    }

    func image(for url: URL) async throws -> UIImage {
        requests.append(url)
        try await Task.sleep(for: delay)
        return UIImage()
    }
}

@MainActor
final class CountRecorder {
    var values: [Int] = []
}
