import Arch

public typealias ProductStore = ViewStore<ProductState, ProductEvent>

public enum ProductModule {
    @MainActor
    public static func makeStore(
        productID: String,
        loader: any ProductLoading,
        cart: any CartAdding,
        router: any ProductRouting,
        decorate: (ProductReducer) -> any Reducer<ProductState, ProductEvent, ProductEffect> = { $0 }
    ) -> ProductStore {
        ProductStore(
            initial: ProductState(productID: productID),
            reducer: decorate(ProductReducer()),
            effectHandler: ProductEffectHandler(loader: loader, cart: cart, router: router)
        )
    }
}
