import ProductFeature
import Testing

@Suite("ProductEffectHandler")
struct ProductEffectHandlerTests {
    @Test
    @MainActor
    func addToCart_success_passesItemsToCart() async {
        let cart = CartSpy(error: nil)
        let sut = makeSUT(cart: cart)
        let items = [CartItem(productID: "ID1", name: "Платье", size: "S", price: 16990)]

        let events = await collect(sut.handle(.addToCart(items)))

        #expect(events == [.addedToCart])
        #expect(await cart.received == [items])
    }

    @Test
    @MainActor
    func addToCart_failure_reportsError() async {
        let sut = makeSUT(cart: CartSpy(error: StubError()))

        let events = await collect(sut.handle(.addToCart([])))

        guard case .addToCartFailed = events.first else {
            Issue.record("Ожидалась ошибка добавления")
            return
        }
    }

    @Test
    @MainActor
    func load_failure_reportsUnavailableProduct() async {
        let sut = makeSUT(loader: ProductLoaderStub(result: .failure(StubError())))

        let events = await collect(sut.handle(.load(id: "ID1")))

        guard case .productFailed = events.first else {
            Issue.record("Ожидалась ошибка загрузки")
            return
        }
    }

    @Test
    @MainActor
    func dismissToastLater_emitsDismissAfterDelay() async {
        let sut = makeSUT()

        let events = await collect(sut.handle(.dismissToastLater))

        #expect(events == [.toastDismissed])
    }

    @Test
    @MainActor
    func navigationEffects_forwardToRouter() async {
        let router = ProductRouterSpy()
        let sut = makeSUT(router: router)

        _ = await collect(sut.handle(.openProduct(id: "ID9")))
        _ = await collect(sut.handle(.close))

        #expect(router.calls == ["open ID9", "close"])
    }

    @MainActor
    private func makeSUT(
        loader: ProductLoaderStub = ProductLoaderStub(result: .success(.stub())),
        cart: CartSpy = CartSpy(error: nil),
        router: ProductRouterSpy = ProductRouterSpy()
    ) -> ProductEffectHandler {
        ProductEffectHandler(loader: loader, cart: cart, router: router, toastDuration: .zero)
    }
}

struct StubError: Error {}

struct ProductLoaderStub: ProductLoading {
    let result: Result<ProductDetails, Error>

    func loadProduct(id: String) async throws -> ProductDetails {
        try result.get()
    }
}

actor CartSpy: CartAdding {
    private let error: Error?
    private(set) var received: [[CartItem]] = []

    init(error: Error?) {
        self.error = error
    }

    func add(_ items: [CartItem]) async throws {
        received.append(items)
        if let error { throw error }
    }
}

@MainActor
final class ProductRouterSpy: ProductRouting {
    private(set) var calls: [String] = []

    func close() {
        calls.append("close")
    }

    func openProduct(id: String) {
        calls.append("open \(id)")
    }
}

func collect<Event>(_ stream: AsyncStream<Event>) async -> [Event] {
    var events: [Event] = []
    for await event in stream {
        events.append(event)
    }
    return events
}
