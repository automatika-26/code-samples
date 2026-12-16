import Arch

public struct ProductEffectHandler: EffectHandler {
    private let loader: any ProductLoading
    private let cart: any CartAdding
    private let router: any ProductRouting
    private let toastDuration: Duration

    public init(
        loader: any ProductLoading,
        cart: any CartAdding,
        router: any ProductRouting,
        toastDuration: Duration = .seconds(2)
    ) {
        self.loader = loader
        self.cart = cart
        self.router = router
        self.toastDuration = toastDuration
    }

    public func handle(_ effect: ProductEffect) -> AsyncStream<ProductEvent> {
        switch effect {
        case .load(let id):
            .single { [loader] in
                do {
                    return .productLoaded(try await loader.loadProduct(id: id))
                } catch is CancellationError {
                    return nil
                } catch {
                    return .productFailed(message: "Карточка товара сейчас недоступна. Попробуйте открыть её позже.")
                }
            }

        case .addToCart(let items):
            .single { [cart] in
                do {
                    try await cart.add(items)
                    return .addedToCart
                } catch {
                    return .addToCartFailed(message: "Не получилось добавить в корзину")
                }
            }

        case .dismissToastLater:
            .single { [toastDuration] in
                try? await Task.sleep(for: toastDuration)
                return .toastDismissed
            }

        case .close:
            .fireAndForget { [router] in await router.close() }

        case .openProduct(let id):
            .fireAndForget { [router] in await router.openProduct(id: id) }
        }
    }
}
