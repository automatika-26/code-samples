import Arch

public struct ProductReducer: Reducer {
    public init() {}

    public func reduce(_ state: inout ProductState, _ event: ProductEvent) -> ProductEffect? {
        switch event {
        case .onAppear:
            guard case .loading = state.phase else { return nil }
            return .load(id: state.productID)

        case .retryTapped:
            state.phase = .loading
            return .load(id: state.productID)

        case .productLoaded(let product):
            state.phase = .loaded(product)
            state.galleryIndex = 0
            return nil

        case .productFailed(let message):
            state.phase = .failed(message: message)
            return nil

        case .galleryPageChanged(let index):
            guard let product = state.product, product.gallery.indices.contains(index) else { return nil }
            state.galleryIndex = index
            return nil

        case .favoriteToggled:
            state.isFavorite.toggle()
            return nil

        case .sizeTapped(let id):
            guard state.product?.size(id)?.isAvailable == true else { return nil }
            state.selectedSize = id
            return nil

        case .sizeGuideTapped:
            state.pendingPurchase = nil
            state.isSizeSheetPresented = true
            return nil

        case .sizeSheetDismissed:
            state.isSizeSheetPresented = false
            state.pendingPurchase = nil
            return nil

        case .restockTapped(let size):
            state.restockRequests.insert(size)
            return nil

        case .sectionToggled(let id):
            if state.expandedSections.remove(id) == nil {
                state.expandedSections.insert(id)
            }
            return nil

        case .addToCartTapped:
            return purchase(.product, in: &state)

        case .addLookToCartTapped:
            return purchase(.wholeLook, in: &state)

        case .sheetConfirmTapped:
            guard state.selectedSize != nil else { return nil }
            let purchase = state.pendingPurchase ?? .product
            state.isSizeSheetPresented = false
            state.pendingPurchase = nil
            return self.purchase(purchase, in: &state)

        case .addedToCart:
            state.cartStatus = .added
            return .dismissToastLater

        case .addToCartFailed(let message):
            state.cartStatus = .failed(message: message)
            return .dismissToastLater

        case .toastDismissed:
            if state.cartStatus != .adding {
                state.cartStatus = .idle
            }
            return nil

        case .recommendationTapped(let id):
            return .openProduct(id: id)

        case .recommendationFavoriteToggled(let id):
            if state.favoriteRecommendations.remove(id) == nil {
                state.favoriteRecommendations.insert(id)
            }
            return nil

        case .closeTapped:
            return .close
        }
    }

    /// Без размера покупку не оформить: сначала открываем шторку выбора.
    private func purchase(_ purchase: ProductState.Purchase, in state: inout ProductState) -> ProductEffect? {
        guard let product = state.product, state.cartStatus != .adding else { return nil }
        guard let size = state.selectedSize else {
            state.pendingPurchase = purchase
            state.isSizeSheetPresented = true
            return nil
        }
        state.cartStatus = .adding
        let main = CartItem(productID: product.id, name: product.name, size: size, price: product.price)
        switch purchase {
        case .product:
            return .addToCart([main])
        case .wholeLook:
            let others = (product.wholeLook?.items ?? [])
                .filter { $0.id != product.id }
                .map { CartItem(productID: $0.id, name: $0.name, size: nil, price: $0.price) }
            return .addToCart([main] + others)
        }
    }
}
